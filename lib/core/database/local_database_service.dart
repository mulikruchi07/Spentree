import 'package:isar/isar.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'local_budget.dart';
import 'local_bucket.dart';
import 'local_private_flag.dart';
import 'local_transaction.dart';

class LocalDatabaseService {
  static final Map<String, Isar> _instances = {};
  static Future<void>? _initializing;
  static Isar? _activeIsar;
  static String? _activeUserId;

  static Isar get isar {
    final instance = _activeIsar;
    if (instance == null || !instance.isOpen) {
      throw StateError('The local database has not been initialized.');
    }
    return instance;
  }

  static String? get activeUserId => _activeUserId;

  static const _schemas = [
    LocalTransactionSchema,
    LocalBucketSchema,
    LocalPrivateFlagSchema,
    LocalBudgetSchema,
  ];

  static Future<void> initialize({
    String? userId,
    bool Function()? isCurrent,
  }) async {
    while (true) {
      if (isCurrent != null && !isCurrent()) return;

      final pending = _initializing;
      if (pending != null) {
        await pending;
        continue;
      }

      if (_activeUserId == userId &&
          _activeIsar != null &&
          _activeIsar!.isOpen) {
        return;
      }

      final opening = _switchToUser(userId, isCurrent);
      _initializing = opening;
      try {
        await opening;
      } finally {
        if (identical(_initializing, opening)) {
          _initializing = null;
        }
      }
      return;
    }
  }

  static Future<void> _switchToUser(
    String? userId,
    bool Function()? isCurrent,
  ) async {
    final directory = await getApplicationDocumentsDirectory();
    final name = 'spentree_${userId ?? 'signed_out'}';
    var instance = _instances[name];

    if (instance == null || !instance.isOpen) {
      instance = await Isar.open(
        _schemas,
        directory: directory.path,
        name: name,
        inspector: false,
      );
      _instances[name] = instance;
    }

    if (userId != null) {
      await _migrateLegacyRows(instance, directory.path, userId);
    }

    if (isCurrent == null || isCurrent()) {
      _activeIsar = instance;
      _activeUserId = userId;
    }
  }

  static Future<void> _migrateLegacyRows(
    Isar destination,
    String directory,
    String userId,
  ) async {
    final preferences = await SharedPreferences.getInstance();
    final migrationKey = 'isar_user_database_migrated_v1_$userId';
    if (preferences.getBool(migrationKey) ?? false) return;

    const legacyName = 'default';
    var legacy = _instances[legacyName];
    if (legacy == null || !legacy.isOpen) {
      legacy = await Isar.open(
        _schemas,
        directory: directory,
        name: legacyName,
        inspector: false,
      );
      _instances[legacyName] = legacy;
    }

    final transactions = await legacy.localTransactions
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    final buckets = await legacy.localBuckets
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    final flags = await legacy.localPrivateFlags
        .filter()
        .userIdEqualTo(userId)
        .findAll();
    final budgets = await legacy.localBudgets
        .filter()
        .userIdEqualTo(userId)
        .findAll();

    if (transactions.isEmpty &&
        buckets.isEmpty &&
        flags.isEmpty &&
        budgets.isEmpty) {
      await preferences.setBool(migrationKey, true);
      return;
    }

    final existingTransactions = await destination.localTransactions
        .where()
        .findAll();
    final existingBuckets = await destination.localBuckets.where().findAll();
    final existingFlags = await destination.localPrivateFlags.where().findAll();
    final existingBudgets = await destination.localBudgets.where().findAll();
    final transactionIds = existingTransactions.map((row) => row.id).toSet();
    final bucketIds = existingBuckets.map((row) => row.id).toSet();
    final flagIds = existingFlags.map((row) => row.id).toSet();
    final budgetIds = existingBudgets.map((row) => row.id).toSet();

    await destination.writeTxn(() async {
      await destination.localTransactions.putAll(
        transactions
            .where((row) => !transactionIds.contains(row.id))
            .map(
              (row) => LocalTransaction()
                ..id = row.id
                ..cloudId = row.cloudId
                ..userId = row.userId
                ..amount = row.amount
                ..receiverName = row.receiverName
                ..category = row.category
                ..dateTime = row.dateTime
                ..type = row.type
                ..isPersonal = row.isPersonal
                ..isHidden = row.isHidden
                ..isDeleted = row.isDeleted
                ..isSynced = row.isSynced
                ..smsHash = row.smsHash,
            )
            .toList(),
      );
      await destination.localBuckets.putAll(
        buckets
            .where((row) => !bucketIds.contains(row.id))
            .map(
              (row) => LocalBucket()
                ..id = row.id
                ..cloudId = row.cloudId
                ..userId = row.userId
                ..name = row.name
                ..transactionLocalIds = List<int>.from(row.transactionLocalIds)
                ..isDeleted = row.isDeleted
                ..isSynced = row.isSynced
                ..updatedAt = row.updatedAt,
            )
            .toList(),
      );
      await destination.localPrivateFlags.putAll(
        flags
            .where((row) => !flagIds.contains(row.id))
            .map(
              (row) => LocalPrivateFlag()
                ..id = row.id
                ..localTransactionId = row.localTransactionId
                ..cloudTransactionId = row.cloudTransactionId
                ..userId = row.userId
                ..isMarkedPrivate = row.isMarkedPrivate
                ..isSynced = row.isSynced,
            )
            .toList(),
      );
      await destination.localBudgets.putAll(
        budgets
            .where((row) => !budgetIds.contains(row.id))
            .map(
              (row) => LocalBudget()
                ..id = row.id
                ..cloudId = row.cloudId
                ..userId = row.userId
                ..category = row.category
                ..limit = row.limit
                ..month = row.month
                ..isDeleted = row.isDeleted
                ..isSynced = row.isSynced
                ..updatedAt = row.updatedAt,
            )
            .toList(),
      );
    });

    await preferences.setBool(migrationKey, true);
  }
}
