import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/core/network/network_mode.dart';
import 'package:id8devhub_assessment/core/network/retry_policy.dart';
import 'package:id8devhub_assessment/data/datasources/firestore_visit_datasource.dart';
import 'package:id8devhub_assessment/data/datasources/local_outbox_datasource.dart';
import 'package:id8devhub_assessment/data/models/visit_model.dart';
import 'package:id8devhub_assessment/data/repositories/visit_merge_service.dart';
import 'package:id8devhub_assessment/data/repositories/visit_repository_impl.dart';
import 'package:id8devhub_assessment/domain/entities/visit.dart';
import 'package:id8devhub_assessment/domain/entities/visit_enums.dart';
import 'package:id8devhub_assessment/domain/services/visit_conflict_resolver.dart';
import 'package:shared_preferences/shared_preferences.dart';

Visit _visit({
  required String id,
  required DateTime updatedAt,
  String shopName = 'Shop A',
  SyncStatus syncStatus = SyncStatus.synced,
  bool isDeleted = false,
  List<String> localPhotos = const [],
  List<String> remotePhotos = const [],
}) => Visit(
  id: id,
  agentId: 'agent_1',
  shopName: shopName,
  outcome: VisitOutcome.orderPlaced,
  note: '',
  visitDate: updatedAt,
  createdAt: updatedAt.subtract(const Duration(minutes: 10)),
  updatedAt: updatedAt,
  syncStatus: syncStatus,
  isDeleted: isDeleted,
  localPhotoPaths: localPhotos,
  remotePhotoUrls: remotePhotos,
);

class _FakeRemote implements RemoteVisitDataSource {
  @override
  bool get isConfigured => true;

  @override
  Future<List<VisitModel>> fetchVisits(String agentId) async => [];

  @override
  Future<RemoteSyncResult> upsertVisit(
    VisitModel visit, {
    void Function(List<String> uploadedUrls)? onPhotoUploaded,
  }) async => const RemoteSyncResult();

  @override
  Stream<Map<String, bool>> watchPendingWriteFlags(String agentId) =>
      const Stream.empty();
}

void main() {
  const resolver = VisitConflictResolver();
  final t0 = DateTime.utc(2026, 12, 19, 10);
  final t1 = DateTime.utc(2026, 12, 19, 10, 5);

  group('VisitConflictResolver', () {
    test('accepts newer remote update over local', () {
      final decision = resolver.resolve(
        local: _visit(id: '1', updatedAt: t0, syncStatus: SyncStatus.pending),
        remote: _visit(id: '1', updatedAt: t1, shopName: 'Remote Newer'),
      );
      expect(decision, MergeDecision.acceptRemote);
    });

    test('keeps newer unsynced local edit over older remote', () {
      final decision = resolver.resolve(
        local: _visit(id: '1', updatedAt: t1, syncStatus: SyncStatus.pending),
        remote: _visit(id: '1', updatedAt: t0),
      );
      expect(decision, MergeDecision.keepLocal);
    });

    test('prefers delete tombstone on exact timestamp tie', () {
      final decision = resolver.resolve(
        local: _visit(id: '1', updatedAt: t0, syncStatus: SyncStatus.pending),
        remote: _visit(id: '1', updatedAt: t0, isDeleted: true),
      );
      expect(decision, MergeDecision.acceptRemote);
    });
  });

  test(
    'VisitMergeService preserves local photo paths on remote merge',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final outbox = LocalOutboxDataSource(prefs);
      const service = VisitMergeService();

      await outbox.upsertVisit(
        VisitModel.fromEntity(
          _visit(
            id: 'v-merge',
            updatedAt: t0,
            localPhotos: const ['/local/a.jpg'],
          ),
        ),
      );

      final changed = await service.mergeRemote(
        agentId: 'agent_1',
        outbox: outbox,
        remoteVisits: [
          VisitModel.fromEntity(
            _visit(
              id: 'v-merge',
              updatedAt: t1,
              shopName: 'Updated Name',
              remotePhotos: const ['https://example.com/a.jpg'],
            ),
          ),
        ],
      );

      expect(changed, 1);
      final merged = outbox.getVisit('agent_1', 'v-merge')!;
      expect(merged.shopName, 'Updated Name');
      expect(merged.localPhotoPaths, const ['/local/a.jpg']);
      expect(merged.remotePhotoUrls, const ['https://example.com/a.jpg']);
      expect(merged.syncStatus, SyncStatus.synced);
    },
  );

  test('getQueueSummary separates pending and failed counts', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final outbox = LocalOutboxDataSource(prefs);
    final repo = VisitRepositoryImpl(
      outboxDataSource: outbox,
      remoteDataSource: _FakeRemote(),
      retryPolicy: RetryPolicy(),
      checkRealConnectivity: () async => true,
      initialNetworkMode: NetworkMode.offline,
    );

    await outbox.upsertVisit(
      VisitModel.fromEntity(
        _visit(id: 'p1', updatedAt: t0, syncStatus: SyncStatus.pending),
      ),
    );
    await outbox.upsertVisit(
      VisitModel.fromEntity(
        _visit(id: 'f1', updatedAt: t0, syncStatus: SyncStatus.failed),
      ),
    );
    await outbox.upsertVisit(
      VisitModel.fromEntity(
        _visit(id: 'f2', updatedAt: t0, syncStatus: SyncStatus.failed),
      ),
    );
    await outbox.upsertVisit(
      VisitModel.fromEntity(_visit(id: 's1', updatedAt: t0)),
    );

    final summary = await repo.getQueueSummary('agent_1');
    expect(summary.pending, 1);
    expect(summary.failed, 2);
    repo.dispose();
  });
}
