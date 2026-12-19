import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/core/network/network_mode.dart';
import 'package:id8devhub_assessment/core/network/retry_policy.dart';
import 'package:id8devhub_assessment/data/datasources/firestore_visit_datasource.dart';
import 'package:id8devhub_assessment/data/datasources/local_outbox_datasource.dart';
import 'package:id8devhub_assessment/data/models/visit_model.dart';
import 'package:id8devhub_assessment/data/repositories/visit_repository_impl.dart';
import 'package:id8devhub_assessment/domain/entities/visit.dart';
import 'package:id8devhub_assessment/domain/entities/visit_enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeRemoteDataSource implements RemoteVisitDataSource {
  int upsertCalls = 0;
  bool shouldFail = false;
  Duration delay = Duration.zero;
  final Map<String, VisitModel> serverDocs = {};

  @override
  bool get isConfigured => true;

  @override
  Future<RemoteSyncResult> upsertVisit(
    VisitModel visit, {
    void Function(List<String> uploadedUrls)? onPhotoUploaded,
  }) async {
    upsertCalls++;
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (shouldFail) {
      throw Exception('Simulated network drop');
    }
    serverDocs[visit.id] = visit;
    return RemoteSyncResult(
      remotePhotoUrls: visit.localPhotoPaths
          .asMap()
          .entries
          .map((e) => 'https://example.com/${visit.id}_${e.key}.jpg')
          .toList(),
    );
  }

  @override
  Future<List<VisitModel>> fetchVisits(String agentId) async =>
      serverDocs.values.where((v) => v.agentId == agentId).toList();

  @override
  Stream<Map<String, bool>> watchPendingWriteFlags(String agentId) =>
      const Stream.empty();
}

Visit _sampleVisit({
  required String id,
  required String agentId,
  String shopName = 'Gupta Mart',
  List<String> localPhotoPaths = const [],
}) {
  final now = DateTime.now();
  return Visit(
    id: id,
    agentId: agentId,
    shopName: shopName,
    outcome: VisitOutcome.orderPlaced,
    note: 'Restock order logged',
    visitDate: DateTime(now.year, now.month, now.day),
    createdAt: now,
    updatedAt: now,
    localPhotoPaths: localPhotoPaths,
    photoSyncStatus: localPhotoPaths.isNotEmpty
        ? PhotoSyncStatus.pending
        : PhotoSyncStatus.none,
  );
}

void main() {
  late SharedPreferences prefs;
  late LocalOutboxDataSource outbox;
  late _FakeRemoteDataSource remote;
  late VisitRepositoryImpl repo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    outbox = LocalOutboxDataSource(prefs);
    remote = _FakeRemoteDataSource();
    repo = VisitRepositoryImpl(
      outboxDataSource: outbox,
      remoteDataSource: remote,
      retryPolicy: RetryPolicy(
        maxAttempts: 3,
        baseDelay: const Duration(seconds: 5),
        jitterFactor: 0.0,
      ),
      checkRealConnectivity: () async => true,
      initialNetworkMode: NetworkMode.online,
    );
  });

  tearDown(() => repo.dispose());

  test(
    'fails gracefully, tracks retryCount & backoff, then syncs on retry',
    () async {
      remote.shouldFail = true;
      final visit = _sampleVisit(
        id: 'v-1',
        agentId: 'agent_1',
        localPhotoPaths: const ['/tmp/shop_1.jpg', '/tmp/shop_2.jpg'],
      );

      await repo.saveVisit(visit);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final stored = outbox.getVisit('agent_1', 'v-1')!;
      expect(stored.syncStatus, SyncStatus.failed);
      expect(stored.photoSyncStatus, PhotoSyncStatus.failed);
      expect(stored.retryCount, 1);
      expect(stored.nextRetryAt, isNotNull);
      expect(stored.lastError, contains('Simulated network drop'));

      // Non-forced call inside backoff window is skipped.
      final callsBeforeSkip = remote.upsertCalls;
      await repo.syncVisit(agentId: 'agent_1', visitId: 'v-1');
      expect(remote.upsertCalls, callsBeforeSkip);

      // Network recovers -> forced retry succeeds and clears error metadata.
      remote.shouldFail = false;
      final synced = await repo.syncVisit(
        agentId: 'agent_1',
        visitId: 'v-1',
        force: true,
      );

      expect(synced.syncStatus, SyncStatus.synced);
      expect(synced.photoSyncStatus, PhotoSyncStatus.synced);
      expect(synced.remotePhotoUrls, const [
        'https://example.com/v-1_0.jpg',
        'https://example.com/v-1_1.jpg',
      ]);
      expect(synced.photoCount, 2);
      expect(synced.retryCount, 0);
      expect(synced.lastError, isNull);
      expect(synced.nextRetryAt, isNull);
    },
  );

  test('deduplicates concurrent sync attempts for the same visit', () async {
    remote.delay = const Duration(milliseconds: 120);
    final visit = _sampleVisit(id: 'v-dup', agentId: 'agent_1');

    // Write directly to outbox first so we control concurrent calls precisely.
    await outbox.upsertVisit(VisitModel.fromEntity(visit));

    await Future.wait([
      repo.syncVisit(agentId: 'agent_1', visitId: 'v-dup', force: true),
      repo.syncVisit(agentId: 'agent_1', visitId: 'v-dup', force: true),
    ]);

    expect(remote.upsertCalls, 1);
    expect(outbox.getVisit('agent_1', 'v-dup')!.syncStatus, SyncStatus.synced);
  });

  test(
    'offline delete creates soft-delete tombstone and syncs when online',
    () async {
      repo.setNetworkMode(NetworkMode.offline);
      final visit = _sampleVisit(id: 'v-del', agentId: 'agent_1');
      await outbox.upsertVisit(VisitModel.fromEntity(visit));

      await repo.deleteVisit(agentId: 'agent_1', visitId: 'v-del');
      await Future<void>.delayed(const Duration(milliseconds: 40));

      // Hidden from visible list immediately.
      final visible = await repo.getAllVisits('agent_1');
      expect(visible, isEmpty);

      // Tombstone preserved in outbox for sync.
      final raw = await repo.getAllVisits('agent_1', includeDeleted: true);
      expect(raw.length, 1);
      expect(raw.first.isDeleted, isTrue);
      expect(raw.first.syncStatus, SyncStatus.failed);

      // When online again, tombstone syncs to Firestore.
      repo.setNetworkMode(NetworkMode.online);
      await repo.syncPendingVisits('agent_1', force: true);
      expect(remote.serverDocs['v-del']?.isDeleted, isTrue);
    },
  );
}
