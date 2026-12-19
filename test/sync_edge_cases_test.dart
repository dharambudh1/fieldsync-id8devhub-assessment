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

class _PartialPhotoRemote implements RemoteVisitDataSource {
  bool failAfterFirstPhoto = false;
  Completer<void>? gate;

  @override
  bool get isConfigured => true;

  @override
  Future<RemoteSyncResult> upsertVisit(
    VisitModel visit, {
    void Function(List<String> uploadedUrls)? onPhotoUploaded,
  }) async {
    if (gate != null) await gate!.future;
    if (failAfterFirstPhoto) {
      onPhotoUploaded?.call(const ['https://example.com/photo_0.jpg']);
      throw Exception('Upload failed on photo 2');
    }
    return RemoteSyncResult(
      remotePhotoUrls: visit.localPhotoPaths
          .asMap()
          .entries
          .map((e) => 'https://example.com/photo_${e.key}.jpg')
          .toList(),
    );
  }

  @override
  Future<List<VisitModel>> fetchVisits(String agentId) async => [];

  @override
  Stream<Map<String, bool>> watchPendingWriteFlags(String agentId) =>
      const Stream.empty();
}

void main() {
  test('preserves checkpointed photo URL when a later photo fails', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final outbox = LocalOutboxDataSource(prefs);
    final remote = _PartialPhotoRemote()..failAfterFirstPhoto = true;
    final repo = VisitRepositoryImpl(
      outboxDataSource: outbox,
      remoteDataSource: remote,
      retryPolicy: RetryPolicy(
        maxAttempts: 3,
        baseDelay: const Duration(seconds: 10),
        jitterFactor: 0.0,
      ),
      checkRealConnectivity: () async => true,
      initialNetworkMode: NetworkMode.online,
    );

    final now = DateTime.now();
    await outbox.upsertVisit(
      VisitModel.fromEntity(
        Visit(
          id: 'v-partial',
          agentId: 'agent_1',
          shopName: 'Kiran Traders',
          outcome: VisitOutcome.demoDone,
          note: '2 photos attached',
          visitDate: now,
          createdAt: now,
          updatedAt: now,
          localPhotoPaths: const ['/tmp/1.jpg', '/tmp/2.jpg'],
          photoSyncStatus: PhotoSyncStatus.pending,
        ),
      ),
    );

    final failed = await repo.syncVisit(
      agentId: 'agent_1',
      visitId: 'v-partial',
      force: true,
    );

    expect(failed.syncStatus, SyncStatus.failed);
    expect(failed.remotePhotoUrls, const ['https://example.com/photo_0.jpg']);
    expect(outbox.getVisit('agent_1', 'v-partial')?.remotePhotoUrls, const [
      'https://example.com/photo_0.jpg',
    ]);
    repo.dispose();
  });

  test(
    'stale in-flight sync never overwrites a newer offline delete',
    () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final outbox = LocalOutboxDataSource(prefs);
      final remote = _PartialPhotoRemote()..gate = Completer<void>();
      final repo = VisitRepositoryImpl(
        outboxDataSource: outbox,
        remoteDataSource: remote,
        retryPolicy: RetryPolicy(),
        checkRealConnectivity: () async => true,
        initialNetworkMode: NetworkMode.online,
      );

      final now = DateTime.now();
      await outbox.upsertVisit(
        VisitModel.fromEntity(
          Visit(
            id: 'v-race',
            agentId: 'agent_1',
            shopName: 'Race Shop',
            outcome: VisitOutcome.orderPlaced,
            note: '',
            visitDate: now,
            createdAt: now,
            updatedAt: now,
          ),
        ),
      );

      final syncFuture = repo.syncVisit(
        agentId: 'agent_1',
        visitId: 'v-race',
        force: true,
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));

      // User deletes visit while the earlier upload is still blocked on the network.
      await repo.deleteVisit(agentId: 'agent_1', visitId: 'v-race');
      remote.gate!.complete();
      await syncFuture;

      final finalStored = outbox.getVisit('agent_1', 'v-race')!;
      expect(finalStored.isDeleted, isTrue);
      expect(finalStored.syncStatus, isNot(SyncStatus.synced));
      repo.dispose();
    },
  );
}
