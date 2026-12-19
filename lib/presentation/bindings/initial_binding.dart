import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/network/connectivity_service.dart';
import '../../core/network/retry_policy.dart';
import '../../data/datasources/firestore_visit_datasource.dart';
import '../../data/datasources/local_outbox_datasource.dart';
import '../../data/datasources/local_photo_datasource.dart';
import '../../data/datasources/local_session_datasource.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../data/repositories/visit_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';
import '../../domain/usecases/visit_usecases.dart';
import '../controllers/auth_controller.dart';
import '../controllers/locale_controller.dart';
import '../controllers/log_visit_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/visits_controller.dart';

/// Registers permanent repositories, services, and root GetX controllers.
class AppDependencies {
  static Future<void> register({
    required SharedPreferences prefs,
    required bool firebaseReady,
  }) async {
    final sessionDs = LocalSessionDataSource(prefs);
    final outboxDs = LocalOutboxDataSource(prefs);
    final photoDs = LocalPhotoDataSource();
    final connectivity = ConnectivityService();

    FirebaseFirestore? firestore;
    FirebaseStorage? storage;
    if (firebaseReady) {
      firestore = FirebaseFirestore.instance;
      FirestoreVisitDataSource.configureOfflinePersistence(firestore);
      storage = FirebaseStorage.instance;
    }

    final remoteDs = FirestoreVisitDataSource(
      firestore: firestore,
      storage: storage,
    );

    final authRepo = AuthRepositoryImpl(sessionDs);
    final visitRepo = VisitRepositoryImpl(
      outboxDataSource: outboxDs,
      remoteDataSource: remoteDs,
      retryPolicy: RetryPolicy(),
      checkRealConnectivity: connectivity.isOnline,
    );

    Get.put<LocalSessionDataSource>(sessionDs, permanent: true);
    Get.put<LocalPhotoDataSource>(photoDs, permanent: true);
    Get.put<AuthRepository>(authRepo, permanent: true);
    Get.put<VisitRepositoryImpl>(visitRepo, permanent: true);
    Get.put<ConnectivityService>(connectivity, permanent: true);
    Get.put<ThemeController>(ThemeController(sessionDs), permanent: true);
    Get.put<LocaleController>(LocaleController(sessionDs), permanent: true);
    Get.put<AuthController>(
      AuthController(
        getAvailableAgents: GetAvailableAgentsUseCase(authRepo),
        getActiveAgent: GetActiveAgentUseCase(authRepo),
        loginAgent: LoginAgentUseCase(authRepo),
        logoutAgent: LogoutAgentUseCase(authRepo),
        getQueueSummary: GetQueueSummaryUseCase(visitRepo),
      ),
      permanent: true,
    );
  }
}

class VisitsBinding extends Bindings {
  @override
  void dependencies() {
    final visitRepo = Get.find<VisitRepositoryImpl>();
    Get.put<VisitsController>(
      VisitsController(
        watchVisits: WatchVisitsUseCase(visitRepo),
        deleteVisit: DeleteVisitUseCase(visitRepo),
        syncVisit: SyncVisitUseCase(visitRepo),
        syncPendingVisits: SyncPendingVisitsUseCase(visitRepo),
        pullAndMergeRemote: PullAndMergeRemoteUseCase(visitRepo),
        repository: visitRepo,
        sessionDataSource: Get.find<LocalSessionDataSource>(),
        authController: Get.find<AuthController>(),
        connectivityService: Get.find<ConnectivityService>(),
      ),
    );
  }
}

class LogVisitBinding extends Bindings {
  @override
  void dependencies() {
    final visitRepo = Get.find<VisitRepositoryImpl>();
    Get.put<LogVisitController>(
      LogVisitController(
        saveVisit: SaveVisitUseCase(visitRepo),
        deleteVisit: DeleteVisitUseCase(visitRepo),
        syncVisit: SyncVisitUseCase(visitRepo),
        photoDataSource: Get.find<LocalPhotoDataSource>(),
        authController: Get.find<AuthController>(),
      ),
    );
  }
}
