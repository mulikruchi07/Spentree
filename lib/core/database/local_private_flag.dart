import 'package:isar/isar.dart';

part 'local_private_flag.g.dart';

/// One row per transaction currently marked (or pending un-marking as)
/// private. Keyed by the LOCAL transaction id (LocalTransaction.id) rather
/// than the cloud id, specifically so a transaction can be marked private
/// the instant it's created — including a brand-new Cash expense that
/// hasn't synced to Supabase yet and has no cloudId. `cloudTransactionId`
/// gets filled in once BOTH the underlying transaction and this flag have
/// synced.
@collection
class LocalPrivateFlag {
  Id id = Isar.autoIncrement;

  @Index(unique: true)
  int? localTransactionId;

  String? cloudTransactionId;

  @Index()
  String? userId;

  // true = currently marked private (or pending push of that mark).
  // false = pending push of an UN-mark (removal) — the row is deleted
  // locally once that push succeeds, same pattern LocalBudget uses for
  // isDeleted.
  bool isMarkedPrivate = true;

  bool isSynced = false;
}
