import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:uuid/uuid.dart';

import '../../core/l10n/tr_keys.dart';
import '../../core/utils/date_utils.dart';
import '../../data/datasources/local_photo_datasource.dart';
import '../../domain/entities/visit.dart';
import '../../domain/entities/visit_enums.dart';
import '../../domain/usecases/visit_usecases.dart';
import '../routes/visits_navigator.dart';
import '../widgets/app_alerts.dart';
import 'auth_controller.dart';
import 'log_visit_photo_helper.dart';
import 'visit_form_baseline.dart';

/// Manages Create/Edit form state, multi-photo selection, optimistic save,
/// delete-from-edit, unsaved-change tracking, and manual retry upload.
class LogVisitController extends GetxController {
  LogVisitController({
    required this._saveVisit,
    required this._deleteVisit,
    required this._syncVisit,
    required LocalPhotoDataSource photoDataSource,
    required this._authController,
  }) : _photos = LogVisitPhotoHelper(photoDataSource);

  final SaveVisitUseCase _saveVisit;
  final DeleteVisitUseCase _deleteVisit;
  final SyncVisitUseCase _syncVisit;
  final LogVisitPhotoHelper _photos;
  final AuthController _authController;
  final _baseline = VisitFormBaseline();
  final _uuid = const Uuid();
  final formKey = GlobalKey<FormState>();
  final shopNameController = TextEditingController();
  final noteController = TextEditingController();

  final Rx<VisitOutcome> outcome = VisitOutcome.orderPlaced.obs;
  final Rx<DateTime> visitDate = AppDateUtils.dateOnly(DateTime.now()).obs;
  final RxList<String> localPhotoPaths = <String>[].obs;
  final RxList<String> remotePhotoUrls = <String>[].obs;
  final RxBool isSaving = false.obs;
  final RxBool isRetrying = false.obs;
  final Rxn<Visit> editingVisit = Rxn<Visit>();

  bool get isEditing => editingVisit.value != null;
  late final String _draftId;
  String get currentId => editingVisit.value?.id ?? _draftId;
  int get photoCount => localPhotoPaths.length > remotePhotoUrls.length
      ? localPhotoPaths.length
      : remotePhotoUrls.length;

  bool get hasUnsavedChanges => _baseline.isDirty(
    currentShop: shopNameController.text,
    currentNote: noteController.text,
    currentPhotoCount: photoCount,
    currentOutcomeName: outcome.value.name,
  );

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments as Map<String, dynamic>?;
    final existing = args?['visit'] as Visit?;
    if (existing != null) {
      editingVisit.value = existing;
      _draftId = existing.id;
      shopNameController.text = existing.shopName;
      noteController.text = existing.note;
      outcome.value = existing.outcome;
      visitDate.value = AppDateUtils.dateOnly(existing.visitDate);
      localPhotoPaths.assignAll(existing.localPhotoPaths);
      remotePhotoUrls.assignAll(existing.remotePhotoUrls);
      _baseline.capture(existing);
    } else {
      _draftId = _uuid.v4();
      _baseline.outcomeName = outcome.value.name;
      visitDate.value = AppDateUtils.dateOnly(
        (args?['date'] as DateTime?) ?? DateTime.now(),
      );
    }
  }

  Future<void> captureFromCamera() async {
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    try {
      final path = await _photos.captureAndPersist(
        agentId: agent.id,
        visitId: currentId,
      );
      if (path != null) localPhotoPaths.add(path);
    } catch (_) {
      AppAlerts.warning(TrKeys.cameraUnavailableBody.tr);
    }
  }

  Future<void> pickMultipleFromGallery() async {
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    try {
      localPhotoPaths.addAll(
        await _photos.pickMultipleAndPersist(
          agentId: agent.id,
          visitId: currentId,
        ),
      );
    } catch (_) {
      AppAlerts.warning(TrKeys.galleryUnavailableBody.tr);
    }
  }

  void removePhotoAt(int i) {
    if (i >= 0 && i < localPhotoPaths.length) localPhotoPaths.removeAt(i);
    if (i >= 0 && i < remotePhotoUrls.length) remotePhotoUrls.removeAt(i);
  }

  void openImageViewer({int initialIndex = 0}) {
    final name = shopNameController.text.trim();
    VisitsNavigator.toImageViewer(
      localPaths: localPhotoPaths.toList(),
      remoteUrls: remotePhotoUrls.toList(),
      title: name.isEmpty ? TrKeys.defaultPhotoTitle.tr : name,
      initialIndex: initialIndex,
    );
  }

  Future<void> submit() async {
    if (!formKey.currentState!.validate()) return;
    final agent = _authController.activeAgent.value;
    if (agent == null) return;
    isSaving.value = true;
    try {
      final visit = _photos.buildDraft(
        id: currentId,
        agentId: agent.id,
        shopName: shopNameController.text,
        outcome: outcome.value,
        note: noteController.text,
        visitDate: visitDate.value,
        localPhotoPaths: localPhotoPaths,
        remotePhotoUrls: remotePhotoUrls,
        createdAt: editingVisit.value?.createdAt,
      );
      await _saveVisit(visit);
      await _authController.refreshPendingCounts();
      Get.back<void>();
      AppAlerts.success(
        isEditing ? TrKeys.visitUpdatedTitle.tr : TrKeys.visitSavedTitle.tr,
      );
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> deleteCurrentVisit() async {
    final e = editingVisit.value;
    final agent = _authController.activeAgent.value;
    if (e == null || agent == null) return;
    await _deleteVisit(agentId: agent.id, visitId: e.id);
    await _authController.refreshPendingCounts();
    Get.back<void>();
    AppAlerts.info(TrKeys.visitRemovedTitle.tr);
  }

  Future<void> retryUpload() async {
    final e = editingVisit.value;
    final agent = _authController.activeAgent.value;
    if (e == null || agent == null || isRetrying.value) return;
    isRetrying.value = true;
    try {
      final res = await _syncVisit(
        agentId: agent.id,
        visitId: e.id,
        force: true,
      );
      editingVisit.value = res;
      remotePhotoUrls.assignAll(res.remotePhotoUrls);
      await _authController.refreshPendingCounts();
      if (res.syncStatus == SyncStatus.synced) {
        AppAlerts.success(TrKeys.syncedTitle.tr);
      } else {
        AppAlerts.warning(res.lastError ?? TrKeys.retryScheduledTitle.tr);
      }
    } finally {
      isRetrying.value = false;
    }
  }

  @override
  void onClose() {
    shopNameController.dispose();
    noteController.dispose();
    super.onClose();
  }
}
