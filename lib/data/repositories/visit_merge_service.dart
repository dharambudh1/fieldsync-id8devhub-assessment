import '../../domain/entities/visit_enums.dart';
import '../../domain/services/visit_conflict_resolver.dart';
import '../datasources/local_outbox_datasource.dart';
import '../models/visit_model.dart';

/// Reconciles remote Firestore snapshots into the local per-agent outbox using
/// [VisitConflictResolver] (Last-Write-Wins + tombstone preservation).
class VisitMergeService {
  const VisitMergeService({this.resolver = const VisitConflictResolver()});

  final VisitConflictResolver resolver;

  /// Merges [remoteVisits] into [outbox] for [agentId].
  /// Returns the number of local records inserted or updated.
  Future<int> mergeRemote({
    required String agentId,
    required List<VisitModel> remoteVisits,
    required LocalOutboxDataSource outbox,
  }) async {
    var changed = 0;
    for (final remote in remoteVisits) {
      final local = outbox.getVisit(agentId, remote.id);
      if (local == null) {
        final accepted = VisitModel.fromEntity(
          remote.copyWith(
            syncStatus: SyncStatus.synced,
            clearLastError: true,
            clearNextRetryAt: true,
          ),
        );
        await outbox.upsertVisit(accepted);
        changed++;
        continue;
      }

      final decision = resolver.resolve(local: local, remote: remote);
      if (decision == MergeDecision.acceptRemote) {
        final merged = VisitModel.fromEntity(
          resolver
              .merge(local: local, remote: remote)
              .copyWith(
                syncStatus: SyncStatus.synced,
                clearLastError: true,
                clearNextRetryAt: true,
              ),
        );
        await outbox.upsertVisit(merged);
        changed++;
      }
    }
    return changed;
  }
}
