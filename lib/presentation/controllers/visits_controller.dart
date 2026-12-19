import 'dart:async';

import 'package:get/get.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/network/connectivity_service.dart';
import '../../core/network/network_mode.dart';
import '../../core/sync/background_sync_coordinator.dart';
import '../../core/utils/date_utils.dart';
import '../../data/datasources/local_session_datasource.dart';
import '../../data/repositories/visit_repository_impl.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';
import '../../domain/usecases/visit_usecases.dart';
import '../routes/visits_navigator.dart';
import '../widgets/app_alerts.dart';
import 'auth_controller.dart';
import 'visits_query_helper.dart';

/// Manages the selected date, search/filter state, live visit stream,
/// network simulator mode, sync progress bar, and CRUD/retry actions.
class VisitsController extends GetxController {
  VisitsController({
    required this._watchVisits,
    required this._deleteVisit,
    required this._syncVisit,
    required this._syncPendingVisits,
    required this._pullAndMergeRemote,
    required this._repository,
    required this._sessionDataSource,
    required this._authController,
    ConnectivityService? connectivityService,
  }) : _connectivity = connectivityService ?? ConnectivityService();

  final WatchVisitsUseCase _watchVisits;
  final DeleteVisitUseCase _deleteVisit;
  final SyncVisitUseCase _syncVisit;
  final SyncPendingVisitsUseCase _syncPendingVisits;
  final PullAndMergeRemoteUseCase _pullAndMergeRemote;
  final VisitRepositoryImpl _repository;
  final LocalSessionDataSource _sessionDataSource;
  final AuthController _authController;
  final ConnectivityService _connectivity;
  late final BackgroundSyncCoordinator _bgSync;

  final Rx<DateTime> selectedDate = AppDateUtils.dateOnly(DateTime.now()).obs;
  final RxList<Visit> allVisits = <Visit>[].obs;
  final Rx<NetworkMode> networkMode = NetworkMode.auto.obs;
  final RxBool isDeviceOnline = true.obs;
  final RxBool isSyncingBatch = false.obs;
  final RxString searchQuery = ''.obs;
  final Rxn<VisitOutcome> outcomeFilter = Rxn<VisitOutcome>();
  StreamSubscription<List<Visit>>? _visitsSub;
  StreamSubscription<bool>? _connectivitySub;

  bool get isRemoteConfigured => _repository.isRemoteConfigured;
  List<Visit> get visitsForSelectedDate => VisitsQueryHelper.filter(
    all: allVisits,
    selectedDate: selectedDate.value,
    query: searchQuery.value,
    outcomeFilter: outcomeFilter.value,
  );
  int get totalForSelectedDate => visitsForSelectedDate.length;
  int get syncedForSelectedDate => visitsForSelectedDate
      .where((v) => v.syncStatus == SyncStatus.synced)
      .length;
  int get pendingCountAll => allVisits.where((v) => v.needsSync).length;
  int get failedCountAll =>
      allVisits.where((v) => v.syncStatus == SyncStatus.failed).length;
  bool get hasActiveSyncing =>
      isSyncingBatch.value ||
      allVisits.any((v) => v.syncStatus == SyncStatus.syncing);
  double? get syncProgressValue => hasActiveSyncing
      ? null
      : (totalForSelectedDate == 0
            ? 1.0
            : syncedForSelectedDate / totalForSelectedDate);
  bool get effectiveOnline => switch (networkMode.value) {
    NetworkMode.online => true,
    NetworkMode.offline => false,
    NetworkMode.flaky || NetworkMode.auto => isDeviceOnline.value,
  };

  @override
  void onInit() {
    super.onInit();
    final saved = _sessionDataSource.getNetworkMode();
    final mode = NetworkMode.values.firstWhere(
      (m) => m.name == saved,
      orElse: () => NetworkMode.auto,
    );
    networkMode.value = mode;
    _repository.setNetworkMode(mode);
    unawaited(_connectivity.isOnline().then((v) => isDeviceOnline.value = v));
    _connectivitySub = _connectivity.onStatusChanged.listen((online) {
      final recovered = online && !isDeviceOnline.value;
      isDeviceOnline.value = online;
      if (recovered && networkMode.value == NetworkMode.auto) {
        unawaited(syncAllPending(force: true));
      }
    });
    _subscribeToAgent();
    _bgSync = BackgroundSyncCoordinator(
      onResumeFlush: () => syncAllPending(force: true),
    )..attach();
  }

  void _subscribeToAgent() {
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    unawaited(_visitsSub?.cancel());
    _visitsSub = _watchVisits(agent.id).listen((items) {
      allVisits.assignAll(items);
      unawaited(_authController.refreshPendingCounts());
    });
  }

  void changeDate(DateTime d) => selectedDate.value = AppDateUtils.dateOnly(d);
  void setSearchQuery(String q) => searchQuery.value = q;
  void setOutcomeFilter(VisitOutcome? o) => outcomeFilter.value = o;
  void previousDay() =>
      selectedDate.value = selectedDate.value.subtract(const Duration(days: 1));
  void nextDay() =>
      selectedDate.value = selectedDate.value.add(const Duration(days: 1));
  void goToToday() =>
      selectedDate.value = AppDateUtils.dateOnly(DateTime.now());

  Future<void> setNetworkMode(NetworkMode mode) async {
    networkMode.value = mode;
    _repository.setNetworkMode(mode);
    await _sessionDataSource.setNetworkMode(mode.name);
    if (mode == NetworkMode.online ||
        (mode == NetworkMode.auto && isDeviceOnline.value)) {
      await syncAllPending(force: true);
    }
  }

  Future<void> syncAllPending({bool force = false}) async {
    final agent = _authController.activeAgent.value;
    if (agent == null || isSyncingBatch.value) return;
    isSyncingBatch.value = true;
    try {
      final synced = await _syncPendingVisits(agent.id, force: force);
      await _pullAndMergeRemote(agent.id);
      await _authController.refreshPendingCounts();
      if (synced > 0) {
        AppAlerts.success('${TrKeys.syncCompleteTitle.tr} ($synced)');
      }
    } finally {
      isSyncingBatch.value = false;
    }
  }

  Future<void> retryVisit(String visitId) async {
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    final res = await _syncVisit(
      agentId: agent.id,
      visitId: visitId,
      force: true,
    );
    await _authController.refreshPendingCounts();
    if (res.syncStatus == SyncStatus.synced) {
      AppAlerts.success(TrKeys.uploadedTitle.tr);
    } else if (res.syncStatus == SyncStatus.failed) {
      AppAlerts.warning(res.lastError ?? TrKeys.queuedRetryTitle.tr);
    }
  }

  Future<void> deleteVisit(Visit visit) async {
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    await _deleteVisit(agentId: agent.id, visitId: visit.id);
    await _authController.refreshPendingCounts();
    AppAlerts.info(TrKeys.visitRemovedTitle.tr);
  }

  void openCreateVisit() => VisitsNavigator.toCreateVisit(selectedDate.value);
  void openEditVisit(Visit v) => VisitsNavigator.toEditVisit(v);
  void openImageViewer(Visit v) => VisitsNavigator.toImageViewer(
    localPaths: v.localPhotoPaths,
    remoteUrls: v.remotePhotoUrls,
    title: v.shopName,
  );

  @override
  void onClose() {
    _bgSync.detach();
    unawaited(_visitsSub?.cancel());
    unawaited(_connectivitySub?.cancel());
    super.onClose();
  }
}
