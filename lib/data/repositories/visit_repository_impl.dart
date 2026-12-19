import 'dart:async';
import 'dart:math';

import '../../core/constants/visit_strings.dart';
import '../../core/network/network_mode.dart';
import '../../core/network/retry_policy.dart';
import '../../domain/entities/visit.dart';
import '../../domain/repositories/visit_repository.dart';
import '../datasources/firestore_visit_datasource.dart';
import '../datasources/local_outbox_datasource.dart';
import '../models/visit_model.dart';
import 'visit_queue_helper.dart';
import 'visit_stream_hub.dart';
import 'visit_sync_scheduler.dart';
import 'visit_sync_state_helper.dart';

typedef ConnectivityCheck = Future<bool> Function();

/// Offline-first visit repository backed by a per-agent local outbox,
/// exponential-backoff sync, LWW conflict resolution, and Firestore/Storage.
class VisitRepositoryImpl implements VisitRepository {
  VisitRepositoryImpl({
    required LocalOutboxDataSource outboxDataSource,
    required RemoteVisitDataSource remoteDataSource,
    required RetryPolicy retryPolicy,
    required this._checkRealConnectivity,
    NetworkMode initialNetworkMode = NetworkMode.auto,
    Random? random,
  }) : _outbox = outboxDataSource,
       _remote = remoteDataSource,
       _networkMode = initialNetworkMode,
       _streams = VisitStreamHub(outboxDataSource),
       _helper = VisitSyncStateHelper(retryPolicy: retryPolicy, random: random);

  final LocalOutboxDataSource _outbox;
  final RemoteVisitDataSource _remote;
  final ConnectivityCheck _checkRealConnectivity;
  final VisitStreamHub _streams;
  final VisitSyncStateHelper _helper;
  final VisitQueueHelper _queue = const VisitQueueHelper();
  final VisitSyncScheduler _scheduler = VisitSyncScheduler();
  NetworkMode _networkMode;

  NetworkMode get networkMode => _networkMode;
  void setNetworkMode(NetworkMode mode) => _networkMode = mode;

  @override
  bool get isRemoteConfigured => _remote.isConfigured;

  @override
  Stream<List<Visit>> watchVisits(String agentId) => _streams.watch(agentId);

  @override
  Future<List<Visit>> getAllVisits(
    String agentId, {
    bool includeDeleted = false,
  }) async => includeDeleted
      ? _outbox.loadAgentVisits(agentId)
      : _streams.visibleVisits(agentId);

  @override
  Future<int> getPendingCount(String agentId) async =>
      _queue.pendingCount(_outbox, agentId);

  @override
  Future<AgentQueueSummary> getQueueSummary(String agentId) async =>
      _queue.summary(_outbox, agentId);

  @override
  Future<int> pullAndMergeRemote(String agentId) async {
    if (!isRemoteConfigured) return 0;
    final online = await _helper.canTransmit(
      mode: _networkMode,
      checkReal: _checkRealConnectivity,
    );
    if (!online) return 0;
    final changed = await _queue.pullAndMerge(
      agentId: agentId,
      remote: _remote,
      outbox: _outbox,
    );
    if (changed > 0) _streams.emit(agentId);
    return changed;
  }

  @override
  Future<Visit> saveVisit(Visit visit) async {
    final model = _helper.toPendingSave(visit);
    await _outbox.upsertVisit(model);
    _streams.emit(model.agentId);
    unawaited(
      syncVisit(agentId: model.agentId, visitId: model.id, force: true),
    );
    return model;
  }

  @override
  Future<void> deleteVisit({
    required String agentId,
    required String visitId,
  }) async {
    final existing = _outbox.getVisit(agentId, visitId);
    if (existing == null) return;
    await _outbox.upsertVisit(_helper.toTombstone(existing));
    _streams.emit(agentId);
    unawaited(syncVisit(agentId: agentId, visitId: visitId, force: true));
  }

  bool _hasNewerMutation(VisitModel snapshot) {
    final latest = _outbox.getVisit(snapshot.agentId, snapshot.id);
    return latest == null ||
        latest.updatedAt != snapshot.updatedAt ||
        latest.isDeleted != snapshot.isDeleted;
  }

  @override
  Future<Visit> syncVisit({
    required String agentId,
    required String visitId,
    bool force = false,
  }) async {
    final existing = _outbox.getVisit(agentId, visitId);
    if (existing == null) {
      throw StateError('Visit $visitId not found for agent $agentId');
    }
    if (!force &&
        existing.nextRetryAt != null &&
        DateTime.now().isBefore(existing.nextRetryAt!)) {
      return existing;
    }
    if (!_scheduler.acquire(agentId, visitId)) return existing;
    _scheduler.cancel(agentId, visitId);
    var checkpointUrls = List<String>.from(existing.remotePhotoUrls);
    final syncing = _helper.toSyncing(existing);
    await _outbox.upsertVisit(syncing);
    _streams.emit(agentId);
    try {
      final online = await _helper.canTransmit(
        mode: _networkMode,
        checkReal: _checkRealConnectivity,
      );
      if (!online) {
        throw Exception(
          _networkMode == NetworkMode.flaky
              ? VisitStrings.flakyError
              : VisitStrings.offlineError,
        );
      }
      final result = await _remote.upsertVisit(
        syncing,
        onPhotoUploaded: (urls) {
          checkpointUrls = List<String>.from(urls);
          if (!_hasNewerMutation(existing)) {
            unawaited(_outbox.upsertVisit(syncing.copyWithUrls(urls)));
          }
        },
      );
      if (_hasNewerMutation(existing)) {
        return _outbox.getVisit(agentId, visitId) ?? existing;
      }
      final synced = _helper.toSynced(syncing, result.remotePhotoUrls);
      await _outbox.upsertVisit(synced);
      _streams.emit(agentId);
      return synced;
    } catch (error) {
      if (_hasNewerMutation(existing)) {
        return _outbox.getVisit(agentId, visitId) ?? existing;
      }
      return _helper.recordFailure(
        outbox: _outbox,
        scheduler: _scheduler,
        existing: existing.copyWithUrls(checkpointUrls),
        error: error,
        emit: _streams.emit,
        retryCall: (a, v) => syncVisit(agentId: a, visitId: v),
      );
    } finally {
      _scheduler.release(agentId, visitId);
    }
  }

  @override
  Future<int> syncPendingVisits(String agentId, {bool force = false}) =>
      _queue.flushPending(
        outbox: _outbox,
        agentId: agentId,
        force: force,
        syncOne: (id, f) async => (await syncVisit(
          agentId: agentId,
          visitId: id,
          force: f,
        )).syncStatus,
      );

  void dispose() {
    _scheduler.dispose();
    _streams.dispose();
  }
}
