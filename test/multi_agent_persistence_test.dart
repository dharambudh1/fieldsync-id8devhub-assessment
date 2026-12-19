import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/core/network/network_mode.dart';
import 'package:id8devhub_assessment/core/network/retry_policy.dart';
import 'package:id8devhub_assessment/data/datasources/firestore_visit_datasource.dart';
import 'package:id8devhub_assessment/data/datasources/local_outbox_datasource.dart';
import 'package:id8devhub_assessment/data/datasources/local_session_datasource.dart';
import 'package:id8devhub_assessment/data/models/visit_model.dart';
import 'package:id8devhub_assessment/data/repositories/auth_repository_impl.dart';
import 'package:id8devhub_assessment/data/repositories/visit_repository_impl.dart';
import 'package:id8devhub_assessment/domain/entities/visit.dart';
import 'package:id8devhub_assessment/domain/entities/visit_enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _NoOpRemote implements RemoteVisitDataSource {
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
  test('preserves unsynced visits across Agent 1 -> Logout -> Agent 2 -> Logout -> Agent 1 offline', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final sessionDs = LocalSessionDataSource(prefs);
    final authRepo = AuthRepositoryImpl(sessionDs);
    final outboxDs = LocalOutboxDataSource(prefs);
    final visitRepo = VisitRepositoryImpl(
      outboxDataSource: outboxDs,
      remoteDataSource: _NoOpRemote(),
      retryPolicy: RetryPolicy(
        maxAttempts: 3,
        baseDelay: const Duration(seconds: 10),
        jitterFactor: 0.0,
      ),
      checkRealConnectivity: () async => false,
      initialNetworkMode: NetworkMode.offline,
    );

    final agent1 = authRepo.getAvailableAgents()[0];
    final agent2 = authRepo.getAvailableAgents()[1];
    final now = DateTime.now();

    // 1. Agent 1 logs in offline and logs 2 visits.
    await authRepo.login(agent1);
    expect((await authRepo.getActiveAgent())?.id, agent1.id);

    await visitRepo.saveVisit(
      Visit(
        id: 'a1-visit-1',
        agentId: agent1.id,
        shopName: 'Sunrise Bakery',
        outcome: VisitOutcome.orderPlaced,
        note: '20 crates ordered',
        visitDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await visitRepo.saveVisit(
      Visit(
        id: 'a1-visit-2',
        agentId: agent1.id,
        shopName: 'Metro Corner',
        outcome: VisitOutcome.followUp,
        note: 'Owner back at 4pm',
        visitDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));

    // 2. Agent 1 logs out with 2 unsynced visits.
    await authRepo.logout();
    expect(await authRepo.getActiveAgent(), isNull);
    expect(await visitRepo.getPendingCount(agent1.id), 2);

    // 3. Agent 2 logs in offline and logs 1 visit.
    await authRepo.login(agent2);
    await visitRepo.saveVisit(
      Visit(
        id: 'a2-visit-1',
        agentId: agent2.id,
        shopName: 'Royal Electronics',
        outcome: VisitOutcome.demoDone,
        note: 'Interested in annual plan',
        visitDate: now,
        createdAt: now,
        updatedAt: now,
      ),
    );
    await Future<void>.delayed(const Duration(milliseconds: 40));

    // Agent 2 sees ONLY their own visit.
    final agent2Visits = await visitRepo.getAllVisits(agent2.id);
    expect(agent2Visits.map((v) => v.id), ['a2-visit-1']);

    // 4. Agent 2 logs out and simulates full app restart (new repository instance).
    await authRepo.logout();
    visitRepo.dispose();

    final restartedOutbox = LocalOutboxDataSource(prefs);
    final restartedRepo = VisitRepositoryImpl(
      outboxDataSource: restartedOutbox,
      remoteDataSource: _NoOpRemote(),
      retryPolicy: RetryPolicy(),
      checkRealConnectivity: () async => false,
      initialNetworkMode: NetworkMode.offline,
    );

    // 5. Agent 1 logs back in -> BOTH visits are still intact and pending.
    await authRepo.login(agent1);
    final agent1Visits = await restartedRepo.getAllVisits(agent1.id);
    expect(agent1Visits.length, 2);
    expect(agent1Visits.map((v) => v.id).toSet(), {'a1-visit-1', 'a1-visit-2'});
    expect(await restartedRepo.getPendingCount(agent1.id), 2);
    expect(await restartedRepo.getPendingCount(agent2.id), 1);

    // 6. Connectivity returns -> pending visits sync cleanly.
    restartedRepo.setNetworkMode(NetworkMode.online);
    final syncedCount = await restartedRepo.syncPendingVisits(
      agent1.id,
      force: true,
    );
    expect(syncedCount, 2);
    expect(await restartedRepo.getPendingCount(agent1.id), 0);
    // Agent 2's queue remains untouched until Agent 2 syncs.
    expect(await restartedRepo.getPendingCount(agent2.id), 1);

    restartedRepo.dispose();
  });
}
