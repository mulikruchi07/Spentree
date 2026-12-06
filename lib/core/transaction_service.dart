import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:home_widget/home_widget.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:phosphoricons_flutter/phosphoricons_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:flutter/material.dart' show DateUtils;
import 'package:spentree/core/notification_service.dart';
import 'package:spentree/core/user_profile.dart';
import 'package:spentree/screens/private/private_transaction_models.dart';
import 'package:spentree/core/sms_parser/bank_parser_factory.dart';
import 'package:spentree/core/sms_parser/parsed_sms_transaction.dart';
import 'package:spentree/core/sms_parser/sms_category_rules.dart';
import 'package:spentree/core/sms_parser/transaction_hasher.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:isar/isar.dart';

// Database Imports
import 'package:spentree/core/database/local_database_service.dart';
import 'package:spentree/core/database/local_transaction.dart';
import 'package:spentree/core/user_data.dart';

class TransactionService extends ChangeNotifier {
  static final TransactionService _instance = TransactionService._internal();
  factory TransactionService() => _instance;
  TransactionService._internal();

  final _supabase = Supabase.instance.client;
  static const MethodChannel _channel = MethodChannel('sms_channel');

  List<LocalTransaction> _transactions = [];
  List<LocalTransaction> get allTransactions => _transactions;

  bool isLoading = true;
  bool _isInitialized = false;
  String? _initializedUserId;
  int _sessionGeneration = 0;
  Future<void>? _initialization;
  String? _smsHashAliasesUserId;
  final Map<String, String> _smsHashAliases = {};

  /// 1. INITIALIZE SERVICE
  Future<void> initService() async {
    if (kIsWeb) {
      isLoading = false;
      notifyListeners();
      return;
    }

    final userId = _supabase.auth.currentUser?.id;
    await LocalDatabaseService.initialize(
      userId: userId,
      isCurrent: () => _supabase.auth.currentUser?.id == userId,
    );
    if (_supabase.auth.currentUser?.id != userId) return;
    if (_isInitialized && _initializedUserId == userId) return;

    final activeInitialization = _initialization;
    if (activeInitialization != null) {
      await activeInitialization;
      if (_isInitialized && _initializedUserId == userId) return;
      if (_supabase.auth.currentUser?.id != userId) return;
      return initService();
    }

    final generation = _sessionGeneration;
    final initialization = _initializeService(userId, generation);
    _initialization = initialization;
    try {
      await initialization;
    } finally {
      if (identical(_initialization, initialization)) {
        _initialization = null;
      }
    }
  }

  Future<void> _initializeService(String? userId, int generation) async {
    if (userId == null) {
      _transactions = [];
      isLoading = false;
      _isInitialized = true;
      _initializedUserId = null;
      notifyListeners();
      syncWidget();
      return;
    }

    await _loadFromLocal(expectedUserId: userId);
    if (!_isSessionCurrent(userId, generation)) return;

    _isInitialized = true;
    _initializedUserId = userId;
    unawaited(_finishOfflineFirstInitialization(userId, generation));
  }

  bool _isSessionCurrent(String userId, int generation) =>
      _sessionGeneration == generation &&
      _supabase.auth.currentUser?.id == userId &&
      LocalDatabaseService.activeUserId == userId;

  Future<void> _finishOfflineFirstInitialization(
    String userId,
    int generation,
  ) async {
    unawaited(
      userProfileNotifier.retryPendingSync().catchError((Object error) {
        debugPrint("Profile sync deferred (offline?): $error");
      }),
    );
    unawaited(
      userProfileNotifier.retryPendingImageSync().catchError((Object error) {
        debugPrint("Profile image sync deferred (offline?): $error");
      }),
    );

    try {
      await _fetchAndParseSms(notifyCashWithdrawals: true);
      if (!_isSessionCurrent(userId, generation)) return;
      await _loadFromLocal(expectedUserId: userId);
      if (!_isSessionCurrent(userId, generation)) return;
      unawaited(_checkAndNotifyOverspend());
      await _backgroundCloudSync(userId, generation);
    } catch (error) {
      debugPrint("Offline-first initialization failed: $error");
    }
  }

  Future<void> _backgroundCloudSync(String userId, int generation) async {
    try {
      await _pullFromSupabase(
        expectedUserId: userId,
      ).timeout(const Duration(seconds: 15));
      if (!_isSessionCurrent(userId, generation)) return;
      await _loadFromLocal(expectedUserId: userId);
    } catch (e) {
      debugPrint("Background pull skipped (offline): $e");
    }
    if (_isSessionCurrent(userId, generation)) {
      await _syncOfflineTransactions(expectedUserId: userId);
    }
  }

  /// Public hook for live incoming SMS (e.g., from MainActivity / SmsReceiver)
  Future<void> importNewSmsNow() async {
    if (kIsWeb) return;
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null) return;
    await _fetchAndParseSms(notifyCashWithdrawals: true);
    if (_supabase.auth.currentUser?.id == userId) {
      _syncOfflineTransactions(expectedUserId: userId);
    }
  }

  /// 2. LOAD FROM LOCAL ISAR DB
  Future<void> _loadFromLocal({String? expectedUserId}) async {
    final userId = expectedUserId ?? _supabase.auth.currentUser?.id;
    if (userId == null) {
      if (_supabase.auth.currentUser == null) {
        _transactions = [];
        isLoading = false;
        notifyListeners();
        syncWidget();
      }
      return;
    }

    await LocalDatabaseService.initialize(
      userId: userId,
      isCurrent: () => _supabase.auth.currentUser?.id == userId,
    );
    if (_supabase.auth.currentUser?.id != userId ||
        LocalDatabaseService.activeUserId != userId) {
      return;
    }
    final isar = LocalDatabaseService.isar;
    final storedTransactions = await isar.localTransactions
        .filter()
        .isDeletedEqualTo(false)
        .userIdEqualTo(userId)
        .sortByDateTimeDesc()
        .findAll();
    if (_supabase.auth.currentUser?.id != userId) return;
    final transactions = <LocalTransaction>[];
    final seenSmsHashes = <String>{};
    final normalizedRows = <LocalTransaction>[];
    for (final tx in storedTransactions) {
      if (tx.smsHash != null && !seenSmsHashes.add(tx.smsHash!)) continue;
      if (tx.type == 'Bank') {
        final normalizedName = _normalizeBankReceiverName(tx.receiverName);
        if (normalizedName != tx.receiverName) {
          tx.receiverName = normalizedName;
          tx.isSynced = false;
          normalizedRows.add(tx);
        }
      }
      transactions.add(tx);
    }
    if (normalizedRows.isNotEmpty) {
      await isar.writeTxn(() async {
        await isar.localTransactions.putAll(normalizedRows);
      });
      if (_supabase.auth.currentUser?.id != userId) return;
    }
    _transactions = transactions;

    isLoading = false;
    notifyListeners();
    syncWidget();
  }

  /// 3. THE ULTIMATE SMS PARSER
  Future<void> _fetchAndParseSms({bool notifyCashWithdrawals = false}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    await LocalDatabaseService.initialize(
      userId: user.id,
      isCurrent: () => _supabase.auth.currentUser?.id == user.id,
    );
    if (_supabase.auth.currentUser?.id != user.id ||
        LocalDatabaseService.activeUserId != user.id) {
      return;
    }
    final isar = LocalDatabaseService.isar;

    final prefs = await SharedPreferences.getInstance();
    if (_supabase.auth.currentUser?.id != user.id) return;
    final consent = prefs.getString('sms_permission_decision_${user.id}');
    if (consent != 'granted') return;

    final status = await Permission.sms.status;
    if (_supabase.auth.currentUser?.id != user.id) return;
    if (!status.isGranted) return;

    try {
      final result = await _channel.invokeMethod<List<dynamic>>('getAllSms');
      if (result == null ||
          _supabase.auth.currentUser?.id != user.id ||
          LocalDatabaseService.activeUserId != user.id) {
        return;
      }
      final currentUserId = user.id;
      if (_smsHashAliasesUserId != currentUserId) {
        _smsHashAliases..clear();
        _smsHashAliasesUserId = currentUserId;
      }

      // Single fast Isar query instead of 2 queries per SMS in the loop
      final existingHashes =
          (await isar.localTransactions
                  .filter()
                  .userIdEqualTo(currentUserId)
                  .smsHashIsNotNull()
                  .smsHashProperty()
                  .findAll())
              .whereType<String>()
              .toSet();
      if (_supabase.auth.currentUser?.id != user.id) return;

      final newTransactionsToSave = <LocalTransaction>[];

      for (final sms in result) {
        try {
          if (sms is! Map) continue;
          final originalBody = sms['body'] as String? ?? '';
          final sender = sms['address'] as String? ?? 'Unknown';
          final timestampValue = sms['date'];
          if (timestampValue is! num) continue;

          final rule = SmsCategoryRules.classify(originalBody);
          if (rule == SmsCategoryRule.ignore) continue;
          if (rule == SmsCategoryRule.atmWithdrawal) {
            final age = DateTime.now().difference(
              DateTime.fromMillisecondsSinceEpoch(timestampValue.toInt()),
            );
            if (notifyCashWithdrawals &&
                !age.isNegative &&
                age <= const Duration(minutes: 10)) {
              await NotificationService.showCashWithdrawalReminder(
                userId: user.id,
                smsHash: TransactionHasher.generateMessageHash(
                  sender: sender,
                  body: originalBody,
                  timestamp: timestampValue.toInt(),
                ),
              );
            }
            continue;
          }

          final date = DateTime.fromMillisecondsSinceEpoch(
            timestampValue.toInt(),
          );
          final parsed = BankParserFactory.parse(
            sender: sender,
            body: originalBody,
            timestamp: date,
          );
          if (parsed == null || parsed.type != SmsTransactionType.debit) {
            continue;
          }

          final transactionHash = parsed.transactionHash;
          final legacyHash =
              '${timestampValue.toInt()}_${parsed.amount.toStringAsFixed(2)}_${originalBody.hashCode}';
          final previousParserHash =
              TransactionHasher.generatePreviousFallbackHash(
                bankName: parsed.bankName,
                type: parsed.type,
                amount: parsed.amount,
                timestamp: parsed.timestamp,
                accountNumber: parsed.accountNumber,
                referenceNo: parsed.referenceNo,
              );
          _smsHashAliases[legacyHash] = transactionHash;
          _smsHashAliases[previousParserHash] = transactionHash;

          if (existingHashes.contains(transactionHash) ||
              existingHashes.contains(legacyHash) ||
              existingHashes.contains(previousParserHash)) {
            continue;
          }
          existingHashes.add(transactionHash);

          var title = _normalizeBankReceiverName(
            (parsed.merchant ?? '').trim(),
          );
          if (title.isEmpty || _isBankOrAccountPlaceholder(title)) {
            title = 'Unknown user';
          }
          if (title.length > 25) {
            title = '${title.substring(0, 25)}...';
          }

          newTransactionsToSave.add(
            LocalTransaction()
              ..amount = parsed.amount
              ..receiverName = title
              ..category = _categoryForSms(rule, originalBody, title)
              ..dateTime = parsed.timestamp
              ..type = 'Bank'
              ..isHidden = false
              ..isDeleted = false
              ..isSynced = false
              ..userId = currentUserId
              ..smsHash = transactionHash,
          );
        } catch (e) {
          debugPrint("Failed to parse individual SMS: $e");
        }
      }

      if (newTransactionsToSave.isNotEmpty) {
        if (_supabase.auth.currentUser?.id != user.id ||
            LocalDatabaseService.activeUserId != user.id) {
          return;
        }
        await isar.writeTxn(() async {
          for (final tx in newTransactionsToSave) {
            try {
              await isar.localTransactions.put(tx);
            } catch (e) {
              debugPrint("Skipped a duplicate/conflicting SMS: $e");
            }
          }
        });
        await _loadFromLocal();
        await _checkAndNotifyOverspend();
      }
    } catch (e) {
      debugPrint("Fatal error processing SMS batch: $e");
    }
  }

  /// 4. ADD MANUAL EXPENSE (CASH)
  Future<void> addExpense(
    String title,
    double amount,
    String category,
    DateTime date,
    TimeOfDay time,
  ) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || LocalDatabaseService.activeUserId != userId) return;
    final isar = LocalDatabaseService.isar;

    final newTx = LocalTransaction()
      ..amount = amount
      ..receiverName = title
      ..category = category
      ..type = 'Cash'
      ..dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      )
      ..isHidden = false
      ..isDeleted = false
      ..isSynced = false
      ..userId = userId;

    await isar.writeTxn(() async {
      await isar.localTransactions.put(newTx);
    });

    await _loadFromLocal();
    _pushToSupabase(newTx);
    await _checkAndNotifyOverspend();
  }

  /// 5. UPDATE EXISTING EXPENSE
  Future<void> updateExpense(
    int localId,
    String title,
    double amount,
    String category,
    TimeOfDay time,
  ) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || LocalDatabaseService.activeUserId != userId) return;
    final isar = LocalDatabaseService.isar;
    final tx = await isar.localTransactions.get(localId);
    if (tx == null ||
        tx.userId != userId ||
        _supabase.auth.currentUser?.id != userId) {
      return;
    }

    tx.receiverName = title;
    tx.category = category;

    if (tx.type == 'Cash') {
      tx.amount = amount;
      tx.dateTime = DateTime(
        tx.dateTime.year,
        tx.dateTime.month,
        tx.dateTime.day,
        time.hour,
        time.minute,
      );
    }

    tx.isSynced = false;

    await isar.writeTxn(() async {
      await isar.localTransactions.put(tx);
    });

    await _loadFromLocal();
    _pushToSupabase(tx);
  }

  /// 6. SOFT DELETE TRANSACTION
  Future<void> deleteTransaction(int localId) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || LocalDatabaseService.activeUserId != userId) return;
    final isar = LocalDatabaseService.isar;
    final tx = await isar.localTransactions.get(localId);
    if (tx == null ||
        tx.userId != userId ||
        _supabase.auth.currentUser?.id != userId) {
      return;
    }

    tx.isDeleted = true;
    tx.isSynced = false;

    await isar.writeTxn(() async {
      await isar.localTransactions.put(tx);
    });

    await _loadFromLocal();

    if (tx.cloudId != null) {
      _deleteFromSupabase(tx);
    }

    // Local-side equivalent of the server's ON DELETE CASCADE on
    // private_transactions.transaction_id — Isar has no cascade of its
    // own, so any LocalPrivateFlag pointing at this (now-deleted)
    // transaction has to be cleaned up explicitly, or it would linger as
    // an orphan and could get pushed for a transaction id that no longer
    // exists.
    if (_supabase.auth.currentUser?.id == userId &&
        LocalDatabaseService.activeUserId == userId) {
      await PrivateTransactionService().onTransactionDeleted(localId);
    }
  }

  /// 7. HIDE / UNHIDE TRANSACTION
  Future<void> toggleTransactionVisibility(int localId, bool hide) async {
    final userId = _supabase.auth.currentUser?.id;
    if (userId == null || LocalDatabaseService.activeUserId != userId) return;
    final isar = LocalDatabaseService.isar;
    final tx = await isar.localTransactions.get(localId);
    if (tx == null ||
        tx.userId != userId ||
        _supabase.auth.currentUser?.id != userId) {
      return;
    }

    tx.isHidden = hide;
    tx.isSynced = false;

    await isar.writeTxn(() async {
      await isar.localTransactions.put(tx);
    });

    await _loadFromLocal();
    _pushToSupabase(tx);
  }

  // NOTE: moving a transaction into/out of Private Transactions is handled
  // entirely by PrivateTransactionService (screens/private/
  // private_transaction_models.dart) — it's a reference-table overlay, not
  // a field on LocalTransaction, so there is deliberately no method here.
  // The UI calls PrivateTransactionService().markPrivate(tx) /
  // .unmarkPrivate(tx) directly.

  // ==========================================
  // CLOUD SYNC LOGIC (SUPABASE)
  // ==========================================

  Future<void> _syncOfflineTransactions({String? expectedUserId}) async {
    final userId = expectedUserId ?? _supabase.auth.currentUser?.id;
    if (userId == null ||
        _supabase.auth.currentUser?.id != userId ||
        LocalDatabaseService.activeUserId != userId) {
      return;
    }
    final isar = LocalDatabaseService.isar;

    final pendingUpdates = await isar.localTransactions
        .filter()
        .userIdEqualTo(userId)
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(false)
        .findAll();

    // FIX: Process sequentially instead of using Future.wait concurrency
    for (var tx in pendingUpdates) {
      if (_supabase.auth.currentUser?.id != userId) return;
      await _pushToSupabase(tx);
      // Add a 150ms delay to prevent Postgres connection exhaustion
      await Future.delayed(const Duration(milliseconds: 150));
    }

    final pendingDeletes = await isar.localTransactions
        .filter()
        .userIdEqualTo(userId)
        .isSyncedEqualTo(false)
        .isDeletedEqualTo(true)
        .findAll();

    for (var tx in pendingDeletes) {
      if (_supabase.auth.currentUser?.id != userId) return;
      await _deleteFromSupabase(tx);
      await Future.delayed(const Duration(milliseconds: 150));
    }
  }

  Future<void> _pullFromSupabase({String? expectedUserId}) async {
    final user = _supabase.auth.currentUser;
    if (user == null ||
        (expectedUserId != null && user.id != expectedUserId) ||
        LocalDatabaseService.activeUserId != user.id) {
      return;
    }
    final isar = LocalDatabaseService.isar;
    try {
      final response = await _supabase.functions
          .invoke('decrypt-transaction', body: {})
          .timeout(const Duration(seconds: 20));

      if (_supabase.auth.currentUser?.id != user.id ||
          LocalDatabaseService.activeUserId != user.id) {
        return;
      }

      if (response.status != 200) {
        debugPrint("Pull from Supabase failed: status ${response.status}");
        return;
      }

      final rows = response.data as List;

      for (final row in rows) {
        if (_supabase.auth.currentUser?.id != user.id) return;
        final cloudId = row['id'].toString();
        final existing = await isar.localTransactions
            .filter()
            .cloudIdEqualTo(cloudId)
            .userIdEqualTo(user.id)
            .findFirst();
        if (existing != null) continue;

        final smsHash = row['sms_hash'] as String?;
        final rawReceiverName = row['receiver_name'] as String;
        final receiverName = row['type'] == 'Bank'
            ? _normalizeBankReceiverName(rawReceiverName)
            : rawReceiverName;
        if (smsHash != null) {
          var byHash = await isar.localTransactions
              .filter()
              .smsHashEqualTo(smsHash)
              .userIdEqualTo(user.id)
              .findFirst();
          final aliasedHash = _smsHashAliasesUserId == user.id
              ? _smsHashAliases[smsHash]
              : null;
          if (byHash == null && aliasedHash != null) {
            byHash = await isar.localTransactions
                .filter()
                .smsHashEqualTo(aliasedHash)
                .userIdEqualTo(user.id)
                .findFirst();
          }
          if (byHash != null) {
            final matchedLocal = byHash;
            // Recover local rows from older installs that tried inserting
            // an SMS transaction already present in the cloud. Attach the
            // existing cloud id instead of retrying the conflicting insert.
            matchedLocal
              ..cloudId = cloudId
              ..userId = user.id;

            if (matchedLocal.isDeleted) {
              matchedLocal.isSynced = false;
            } else {
              final cloudDateTime = DateTime.parse(
                row['date_time'] as String,
              ).toLocal();
              final matchesCloud =
                  matchedLocal.amount ==
                      double.parse(row['amount'] as String) &&
                  matchedLocal.receiverName == receiverName &&
                  matchedLocal.category == row['category'] &&
                  matchedLocal.dateTime == cloudDateTime &&
                  matchedLocal.type == row['type'] &&
                  matchedLocal.isHidden ==
                      (row['is_hidden'] as bool? ?? false) &&
                  receiverName == rawReceiverName;
              matchedLocal
                ..receiverName = receiverName
                ..isSynced = matchesCloud;
            }

            await isar.writeTxn(
              () async => await isar.localTransactions.put(matchedLocal),
            );
            continue;
          }
        }

        final pulled = LocalTransaction()
          ..cloudId = cloudId
          ..userId = user.id
          ..amount = double.parse(row['amount'] as String)
          ..receiverName = receiverName
          ..category = row['category'] as String
          ..dateTime = DateTime.parse(row['date_time'] as String).toLocal()
          ..type = row['type'] as String
          ..isHidden = row['is_hidden'] as bool? ?? false
          ..isDeleted = false
          ..isSynced = receiverName == rawReceiverName
          ..smsHash = smsHash;

        await isar.writeTxn(
          () async => await isar.localTransactions.put(pulled),
        );
      }
    } catch (e) {
      debugPrint("Pull from Supabase failed: $e");
    }
  }

  String _normalizeBankReceiverName(String value) {
    final normalized = value
        .trim()
        .replaceFirst(
          RegExp(
            r'^(?:(?:upi|imps|neft|rtgs)\s+)?(?:payment|paid|sent|transfer(?:red)?|trf)\s+to\b\s*[:\-]?\s*',
            caseSensitive: false,
          ),
          '',
        )
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    return normalized.isEmpty ? value.trim() : normalized;
  }

  Future<void> _pushToSupabase(LocalTransaction tx) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null ||
          tx.userId != user.id ||
          LocalDatabaseService.activeUserId != user.id) {
        return;
      }

      final isar = LocalDatabaseService.isar;

      final payload = {
        'action': tx.cloudId == null ? 'insert' : 'update',
        'cloud_id': tx.cloudId,
        'user_id': user.id,
        'amount': tx.amount,
        'receiver_name': tx.receiverName,
        'category': tx.category,
        'type': tx.type,
        'date_time': tx.dateTime.toIso8601String(),
        'is_hidden': tx.isHidden,
        'sms_hash': tx.smsHash,
      };

      final response = await _supabase.functions
          .invoke('encrypt-transaction', body: payload)
          .timeout(const Duration(seconds: 10));

      if (response.status != 200) throw Exception('Encrypt sync failed');
      final data = response.data as Map;
      if (_supabase.auth.currentUser?.id != user.id) return;
      if (tx.cloudId == null) tx.cloudId = data['id'];

      tx.isSynced = true;
      await isar.writeTxn(() async => await isar.localTransactions.put(tx));
    } catch (e) {
      debugPrint("Supabase sync failed: $e");
    }
  }

  Future<void> resetForNewUser() async {
    final userId = _supabase.auth.currentUser?.id;
    await resetForSessionChange(userId);
    if (userId != null && _supabase.auth.currentUser?.id == userId) {
      await initService();
    }
  }

  Future<void> resetForSessionChange(String? userId) async {
    final generation = ++_sessionGeneration;
    _isInitialized = false;
    _initializedUserId = null;
    _smsHashAliasesUserId = null;
    _smsHashAliases.clear();
    _transactions = [];
    isLoading = userId != null;
    notifyListeners();
    syncWidget();

    await LocalDatabaseService.initialize(
      userId: userId,
      isCurrent: () =>
          _sessionGeneration == generation &&
          _supabase.auth.currentUser?.id == userId,
    );
    if (_sessionGeneration != generation ||
        _supabase.auth.currentUser?.id != userId) {
      return;
    }

    if (userId == null) {
      isLoading = false;
      notifyListeners();
      syncWidget();
      return;
    }

    await _loadFromLocal(expectedUserId: userId);
  }

  Future<void> _checkAndNotifyOverspend() async {
    final status = await Permission.notification.status;
    if (!status.isGranted) return;

    if (!await UserData.getSpendingAlertsEnabled()) return;

    final limit = await UserData.getDailyExpenseLimit();
    final todayTotal = getExpenseTransactionsForDay(
      DateTime.now(),
    ).fold(0.0, (sum, tx) => sum + tx.amount);

    if (todayTotal > limit) {
      const androidDetails = AndroidNotificationDetails(
        'spend_alerts',
        'Spending Alerts',
        importance: Importance.high,
        priority: Priority.high,
      );
      await FlutterLocalNotificationsPlugin().show(
        0,
        "You've exceeded your daily limit",
        "Today's spending is Rs. ${todayTotal.toStringAsFixed(0)}, over your Rs. $limit limit.",
        const NotificationDetails(android: androidDetails),
      );
    }
  }

  Future<void> _deleteFromSupabase(LocalTransaction tx) async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null ||
          tx.userId != user.id ||
          LocalDatabaseService.activeUserId != user.id) {
        return;
      }
      final isar = LocalDatabaseService.isar;

      if (tx.cloudId != null) {
        await _supabase
            .from('transactions')
            .delete()
            .eq('id', tx.cloudId!)
            .eq('user_id', user.id);
      }

      if (tx.type == 'Cash') {
        await isar.writeTxn(() async {
          await isar.localTransactions.delete(tx.id);
        });
      } else {
        if (_supabase.auth.currentUser?.id != user.id) return;
        tx.isSynced = true;
        await isar.writeTxn(() async {
          await isar.localTransactions.put(tx);
        });
      }
    } catch (e) {
      debugPrint("Supabase delete failed: $e");
    }
  }

  // ==========================================
  // HELPERS & GETTERS FOR UI
  // ==========================================

  // getTransactionsForDay (below) is the SINGLE choke point that
  // MonthlyInsightsService (Forest, SpentWrap, Smart Budgets' category
  // spend), AnalyticsScreen's daily list/chart, the overspend notification
  // check, and the home-screen widget all read through — fixing exclusion
  // here is what makes a private transaction invisible everywhere except
  // Delete Transactions in one place, rather than needing every consumer
  // to remember to filter it themselves.
  List<LocalTransaction> getTransactionsForDay(DateTime date) {
    return _transactions
        .where(
          (tx) =>
              !tx.isHidden &&
              !PrivateTransactionService().isPrivate(tx.id) &&
              tx.dateTime.year == date.year &&
              tx.dateTime.month == date.month &&
              tx.dateTime.day == date.day,
        )
        .toList();
  }

  List<LocalTransaction> getExpenseTransactionsForDay(DateTime date) {
    return getTransactionsForDay(
      date,
    ).where((tx) => tx.category != 'Investments').toList();
  }

  // Deliberately UNFILTERED — this is the one intentional exception: Delete
  // Transactions is the only screen allowed to see hidden AND private
  // transactions, because the person needs a way to permanently remove
  // them. Do not add hidden/private filtering here.
  List<LocalTransaction> getAllTransactionsForDay(DateTime date) {
    return _transactions
        .where(
          (tx) =>
              tx.dateTime.year == date.year &&
              tx.dateTime.month == date.month &&
              tx.dateTime.day == date.day,
        )
        .toList();
  }

  List<LocalTransaction> get visibleTransactions => _transactions
      .where(
        (tx) =>
            !tx.isHidden &&
            !tx.isDeleted &&
            !PrivateTransactionService().isPrivate(tx.id),
      )
      .toList();

  String _determineCategory(String body, String merchant) {
    String lowerBody = body.toLowerCase();
    String lowerMerchant = merchant.toLowerCase();

    if (lowerBody.contains('zomato') ||
        lowerBody.contains('swiggy') ||
        lowerBody.contains('mcdonald') ||
        lowerBody.contains('domino') ||
        lowerMerchant.contains('restaurant') ||
        lowerBody.contains('starbucks') ||
        lowerBody.contains('zepto')) {
      return "Food & Beverages";
    }
    if (lowerBody.contains('amazon') ||
        lowerBody.contains('flipkart') ||
        lowerBody.contains('myntra') ||
        lowerMerchant.contains('mart') ||
        lowerBody.contains('shopping')) {
      return "Shopping";
    }
    if (lowerBody.contains('petrol') ||
        lowerBody.contains('fuel') ||
        lowerBody.contains('indian oil') ||
        lowerBody.contains('bpcl')) {
      return "Fuel";
    }
    if (lowerBody.contains('jio') ||
        lowerBody.contains('airtel') ||
        lowerBody.contains('recharge') ||
        lowerBody.contains('bill') ||
        lowerBody.contains('netflix') ||
        lowerBody.contains('spotify')) {
      return "Bills & Subscriptions";
    }
    if (lowerBody.contains('upi') ||
        lowerBody.contains('vpa') ||
        lowerBody.contains('sent to') ||
        lowerBody.contains('transfer to')) {
      return "To People";
    }
    return "Other";
  }

  String _categoryForSms(SmsCategoryRule? rule, String body, String merchant) {
    switch (rule) {
      case SmsCategoryRule.investments:
        return 'Investments';
      case SmsCategoryRule.insurance:
        return 'Insurance';
      case SmsCategoryRule.bills:
        return 'Bills & Subscriptions';
      case SmsCategoryRule.other:
        return 'Other';
      case SmsCategoryRule.people:
        return 'To People';
      case SmsCategoryRule.ignore:
      case SmsCategoryRule.atmWithdrawal:
      case null:
        return _determineCategory(body.toLowerCase(), merchant);
    }
  }

  bool _isBankOrAccountPlaceholder(String value) => RegExp(
    r'^(?:a/c|acct|account|acc|card)\b|^(?:state bank of india|sbi|hdfc|hdfcbk|icici|axis|kotak|bank)(?:bank)?(?:\b|[-\d])|^[a-z]{2}[- ]?[x*]{2,}\d*|^(?:pos transaction|term deposit pay-in)$',
    caseSensitive: false,
  ).hasMatch(value.trim());

  IconData getIconForCategory(String cat) {
    switch (cat) {
      case "Food & Beverages":
        return PhosphorIconsRegular.bowlSteam;
      case "Shopping":
        return PhosphorIconsRegular.tShirt;
      case "Fuel":
        return PhosphorIconsRegular.gasCan;
      case "Bills & Subscriptions":
        return PhosphorIconsRegular.simCard;
      case "To People":
        return PhosphorIconsRegular.user;
      case "Insurance":
        return PhosphorIconsRegular.shieldCheck;
      case "Investments":
        return PhosphorIconsRegular.piggyBank;
      default:
        return PhosphorIconsRegular.currencyInr;
    }
  }

  Future<void> syncWidget() async {
    if (kIsWeb) return;

    try {
      final limit = await UserData.getDailyExpenseLimit();
      await HomeWidget.saveWidgetData<int>('daily_expense_limit', limit);

      final now = DateTime.now();
      final todaysTx = getExpenseTransactionsForDay(now);
      double todayTotal = todaysTx.fold(0, (sum, item) => sum + item.amount);

      await HomeWidget.saveWidgetData<String>(
        'widget_expense_str',
        todayTotal.toString(),
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_limit_str',
        limit.toString(),
      );
      await HomeWidget.saveWidgetData<String>(
        'widget_user_name',
        _supabase.auth.currentUser == null ? 'User' : UserData.userName,
      );

      final recentList = todaysTx.take(4).map((tx) {
        final hour = tx.dateTime.hour == 0
            ? 12
            : (tx.dateTime.hour > 12
                  ? tx.dateTime.hour - 12
                  : tx.dateTime.hour);
        final minute = tx.dateTime.minute.toString().padLeft(2, '0');
        final period = tx.dateTime.hour >= 12 ? "PM" : "AM";
        return {
          "title": tx.receiverName,
          "category": tx.category,
          "amount": tx.amount,
          "time": "$hour:$minute $period",
          "isManual": tx.type == 'Cash',
        };
      }).toList();

      await HomeWidget.saveWidgetData<String>(
        'today_transactions_json',
        jsonEncode(recentList),
      );

      final daysInMonth = DateUtils.getDaysInMonth(now.year, now.month);
      Map<String, Map<String, dynamic>> monthMap = {};

      for (int i = 1; i <= daysInMonth; i++) {
        final date = DateTime(now.year, now.month, i);
        if (date.isBefore(now) ||
            (date.year == now.year &&
                date.month == now.month &&
                date.day == now.day)) {
          final dailyTx = getExpenseTransactionsForDay(date);
          double total = dailyTx.fold(0, (sum, item) => sum + item.amount);
          monthMap[i.toString()] = {"amount": total};
        }
      }

      await HomeWidget.saveWidgetData<String>(
        'transactions_json',
        jsonEncode(monthMap),
      );

      await HomeWidget.updateWidget(
        name: 'CalendarWidgetProvider',
        androidName: 'CalendarWidgetProvider',
      );
      await HomeWidget.updateWidget(
        name: 'MiniTreeWidgetProvider',
        androidName: 'MiniTreeWidgetProvider',
      );
      await HomeWidget.updateWidget(
        name: 'GreetingWidgetProvider',
        androidName: 'GreetingWidgetProvider',
      );
      await HomeWidget.updateWidget(
        name: 'TreeWidgetProvider',
        androidName: 'TreeWidgetProvider',
      );
      await HomeWidget.updateWidget(
        name: 'ExpensesWidgetProvider',
        androidName: 'ExpensesWidgetProvider',
      );
    } catch (e) {
      debugPrint("Failed to sync widget: $e");
    }
  }
}
