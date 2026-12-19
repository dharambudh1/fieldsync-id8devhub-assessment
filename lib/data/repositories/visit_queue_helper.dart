import '../../domain/entities/visit_enums.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/firestore_visit_datasource.dart';
import '../datasources/local_outbox_datasource.dart';
import 'visit_merge_service.dart';

/// Encapsulates queue summary queries and remote pull-merge operations.
class VisitQueueHelper {
  const VisitQueueHelper({this.mergeService = const VisitMergeService()});

  final VisitMergeService mergeService;

  int pendingCount(LocalOutboxDataSource outbox, String agentId) =>
      outbox.loadAgentVisits(agentId).where((v) => v.needsSync).length;

  AgentQueueSummary summary(LocalOutboxDataSource outbox, String agentId) {
    final all = outbox.loadAgentVisits(agentId);
    final failed = all.where((v) => v.syncStatus == SyncStatus.failed).length;
    final pending = all
        .where((v) => v.needsSync && v.syncStatus != SyncStatus.failed)
        .length;
    return (pending: pending, failed: failed);
  }

  Future<int> pullAndMerge({
    required String agentId,
    required RemoteVisitDataSource remote,
    required LocalOutboxDataSource outbox,
  }) async {
    final remoteDocs = await remote.fetchVisits(agentId);
    return mergeService.mergeRemote(
      agentId: agentId,
      remoteVisits: remoteDocs,
      outbox: outbox,
    );
  }

  Future<int> flushPending({
    required LocalOutboxDataSource outbox,
    required String agentId,
    required bool force,
    required Future<SyncStatus> Function(String visitId, bool force) syncOne,
  }) async {
    final pending = outbox
        .loadAgentVisits(agentId)
        .where((v) => v.needsSync)
        .toList();
    var synced = 0;
    for (final v in pending) {
      if (await syncOne(v.id, force) == SyncStatus.synced) synced++;
    }
    return synced;
  }
}
