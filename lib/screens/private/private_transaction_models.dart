// lib/screens/private/private_transaction_models.dart
//
// Private Transactions is a Pro feature. This service does NOT enforce
// that gate itself — the mark-private Edge Function is the actual
// enforcement point (see its header comment), and this class simply
// reflects whatever the server allowed. UI-level Pro checks elsewhere
// (showing the vault entry point, offering the "move to private" action)
// are convenience only, matching the pattern used for Buckets and Budgets
// throughout this app.
//
// Architecture: private status is a REFERENCE (transaction id -> "this is
// private"), not a duplicate transaction row. TransactionService's
// `_transactions` list is untouched and still holds every transaction,
// private ones included — this service is purely an overlay that
// TransactionService's getters (getTransactionsForDay, visibleTransactions,
// etc.) consult to decide what to exclude. Editing a private transaction's
// content still goes through the completely unmodified
// encrypt-transaction/decrypt-transaction path; this file never touches
// transaction content, only the fact of whether an id is currently
// private.
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:isar/isar.dart';
import 'package:spentree/core/transaction_service.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:spentree/core/database/local_database_service.dart';
import 'package:spentree/core/database/local_private_flag.dart';
import 'package:spentree/core/database/local_transaction.dart';

class PrivateTransactionService extends ChangeNotifier {
  static final PrivateTransactionService _instance =
      PrivateTransactionService._internal();
  factory PrivateTransactionService() => _instance;
  PrivateTransactionService._internal();

  final _supabase = Supabase.instance.client;
  Isar get _isar => LocalDatabaseService.isar;

  // In-memory set of LOCAL transaction ids currently private — this is
  // what every `isPrivate(id)` call actually checks, so it's a cheap
  // synchronous lookup usable directly inside list-building getters.
  Set<int> _privateLocalIds = {};

  bool isPrivate(int localTransactionId) =>
      _privateLocalIds.contains(localTransactionId);

  List<LocalTransaction> privateTransactionsForDay(DateTime date) {
    return TransactionService()
        .getAllTransactionsForDay(date)
        .where((tx) => isPrivate(tx.id))
        .toList();
  }

  // ── Lifecycle ────────────────────────────────────────────────────────────

  Future<void> initService() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null) {
      _privateLocalIds = {};
      notifyListeners();
      return;
    }
    await _loadFromLocal();
    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    await _pullFromSupabase();
    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    await _pushPendingChanges();
  }

  /// Call on sign-in AND sign-out, same as BucketService/BudgetService —
  /// wipes in-memory state immediately so a different account on this
  /// device can never see a stale private-list from a previous session.
  Future<void> resetForNewSession() async {
    _privateLocalIds = {};
    notifyListeners();

    if (_supabase.auth.currentUser != null) {
      await initService();
    }
  }

  Future<void> _loadFromLocal() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null || LocalDatabaseService.activeUserId != uid) return;
    final isar = _isar;
    final rows = await isar.localPrivateFlags
        .filter()
        .userIdEqualTo(uid)
        .isMarkedPrivateEqualTo(true)
        .findAll();
    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    _privateLocalIds = rows.map((r) => r.localTransactionId!).toSet();
    notifyListeners();
  }

  // ── Server sync ──────────────────────────────────────────────────────────

  Future<void> _pullFromSupabase() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null || LocalDatabaseService.activeUserId != uid) return;
    final isar = _isar;

    try {
      final response = await _supabase.functions
          .invoke('decrypt-private-list', body: {})
          .timeout(const Duration(seconds: 15));

      if (response.status != 200) {
        debugPrint("decrypt-private-list returned status ${response.status}");
        return;
      }
      if (_supabase.auth.currentUser?.id != uid ||
          LocalDatabaseService.activeUserId != uid) {
        return;
      }

      final cloudPrivateIds = (response.data as List).cast<String>().toSet();

      // Reconcile: for every local transaction whose cloudId is in the
      // server's private list, ensure a local flag exists; for every
      // local flag whose cloudId is NOT in the server's list anymore
      // (removed from another device), clear it.
      await isar.writeTxn(() async {
        final allLocalTx = await isar.localTransactions
            .filter()
            .userIdEqualTo(uid)
            .findAll();

        for (final tx in allLocalTx) {
          if (_supabase.auth.currentUser?.id != uid ||
              LocalDatabaseService.activeUserId != uid) {
            return;
          }
          final shouldBePrivate =
              tx.cloudId != null && cloudPrivateIds.contains(tx.cloudId);

          final existingFlag = await isar.localPrivateFlags
              .filter()
              .localTransactionIdEqualTo(tx.id)
              .userIdEqualTo(uid)
              .findFirst();

          if (shouldBePrivate && existingFlag == null) {
            final flag = LocalPrivateFlag()
              ..localTransactionId = tx.id
              ..cloudTransactionId = tx.cloudId
              ..userId = uid
              ..isMarkedPrivate = true
              ..isSynced = true;
            await isar.localPrivateFlags.put(flag);
          } else if (!shouldBePrivate &&
              existingFlag != null &&
              existingFlag.isSynced) {
            // Only clear flags the server has already confirmed are
            // synced — an unsynced local mark/unmark is a pending LOCAL
            // change and must not be discarded just because the server
            // pull ran first.
            await isar.localPrivateFlags.delete(existingFlag.id);
          }
        }
      });

      await _loadFromLocal();
    } catch (e) {
      debugPrint("Private-list pull failed (offline?): $e");
      // Offline-first: keep whatever's already cached locally.
    }
  }

  Future<void> _pushPendingChanges() async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null || LocalDatabaseService.activeUserId != uid) return;

    final isar = _isar;
    final pending = await isar.localPrivateFlags
        .filter()
        .userIdEqualTo(uid)
        .isSyncedEqualTo(false)
        .findAll();

    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    for (final flag in pending) {
      if (_supabase.auth.currentUser?.id != uid ||
          LocalDatabaseService.activeUserId != uid) {
        return;
      }
      await _syncOne(flag);
    }
  }

  Future<void> _syncOne(LocalPrivateFlag flag) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null ||
        flag.userId != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    final isar = _isar;
    // The underlying transaction must have a cloudId before its private
    // status can be pushed — if it doesn't yet (brand new Cash expense
    // still mid-sync), this flag just stays pending and gets retried on
    // the next initService()/reconnect, same as LocalBucket's
    // transactionLocalIds-before-sync handling.
    if (flag.cloudTransactionId == null) {
      final tx = await isar.localTransactions.get(flag.localTransactionId!);
      if (_supabase.auth.currentUser?.id != uid ||
          LocalDatabaseService.activeUserId != uid) {
        return;
      }
      if (tx == null || tx.cloudId == null) return;
      if (tx.userId != uid) return;
      flag.cloudTransactionId = tx.cloudId;
    }

    try {
      final functionName = flag.isMarkedPrivate
          ? 'mark-private'
          : 'unmark-private';
      final response = await _supabase.functions
          .invoke(
            functionName,
            body: {'transaction_id': flag.cloudTransactionId},
          )
          .timeout(const Duration(seconds: 15));

      if (response.status == 200) {
        if (_supabase.auth.currentUser?.id != uid ||
            LocalDatabaseService.activeUserId != uid) {
          return;
        }
        if (flag.isMarkedPrivate) {
          flag.isSynced = true;
          await isar.writeTxn(() async {
            await isar.localPrivateFlags.put(flag);
          });
        } else {
          // Un-mark confirmed — the flag's job is done, delete it.
          await isar.writeTxn(() async {
            await isar.localPrivateFlags.delete(flag.id);
          });
        }
        await _loadFromLocal();
      } else {
        debugPrint("$functionName failed: status ${response.status}");
      }
    } catch (e) {
      debugPrint("Private-flag sync deferred (offline?): $e");
      // isSynced stays false — retried on next initService() call.
    }
  }

  // ── Public API used by the UI ───────────────────────────────────────────

  Future<void> markPrivate(LocalTransaction tx) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null ||
        tx.userId != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    if (tx.isHidden) return; // hidden and private are non-overlapping states

    final flag = LocalPrivateFlag()
      ..localTransactionId = tx.id
      ..cloudTransactionId = tx.cloudId
      ..userId = uid
      ..isMarkedPrivate = true
      ..isSynced = false;

    final isar = _isar;
    await isar.writeTxn(() async {
      await isar.localPrivateFlags.put(flag);
    });

    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    await _loadFromLocal();
    unawaited(_syncOne(flag));
  }

  Future<void> unmarkPrivate(LocalTransaction tx) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null ||
        tx.userId != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }

    final isar = _isar;
    final existing = await isar.localPrivateFlags
        .filter()
        .localTransactionIdEqualTo(tx.id)
        .userIdEqualTo(uid)
        .findFirst();
    if (existing == null ||
        _supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }

    existing
      ..isMarkedPrivate = false
      ..isSynced = false;

    await isar.writeTxn(() async {
      await isar.localPrivateFlags.put(existing);
    });

    if (_supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }
    await _loadFromLocal();
    unawaited(_syncOne(existing));
  }

  /// Called by TransactionService.deleteTransaction() right after a
  /// transaction is deleted. The server-side row (private_transactions)
  /// cleans itself up via ON DELETE CASCADE the moment the transactions
  /// row is gone — this is purely the local-Isar-side equivalent, since
  /// Isar has no foreign-key cascade of its own. If a flag was still
  /// pending push (never confirmed on the server), it's simply dropped —
  /// there is nothing to push a removal FOR once the transaction itself
  /// is gone.
  Future<void> onTransactionDeleted(int localTransactionId) async {
    final uid = _supabase.auth.currentUser?.id;
    if (uid == null || LocalDatabaseService.activeUserId != uid) return;
    final isar = _isar;
    final flag = await isar.localPrivateFlags
        .filter()
        .localTransactionIdEqualTo(localTransactionId)
        .userIdEqualTo(uid)
        .findFirst();
    if (flag == null ||
        _supabase.auth.currentUser?.id != uid ||
        LocalDatabaseService.activeUserId != uid) {
      return;
    }

    await isar.writeTxn(() async {
      await isar.localPrivateFlags.delete(flag.id);
    });
    await _loadFromLocal();
  }
}
