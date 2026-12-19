import 'dart:async';

import 'package:get/get.dart';

import '../../domain/entities/visit.dart';
import 'app_routes.dart';

/// Centralizes navigation calls from the visits feature to keep controllers
/// focused strictly on state management and use-case orchestration.
class VisitsNavigator {
  VisitsNavigator._();

  static void toCreateVisit(DateTime date) =>
      unawaited(Get.toNamed(AppRoutes.logVisit, arguments: {'date': date}));

  static void toEditVisit(Visit visit) =>
      unawaited(Get.toNamed(AppRoutes.logVisit, arguments: {'visit': visit}));

  static void toImageViewer({
    required List<String> localPaths,
    required List<String> remoteUrls,
    required String title,
    int initialIndex = 0,
  }) {
    if (localPaths.isEmpty && remoteUrls.isEmpty) return;
    unawaited(
      Get.toNamed(
        AppRoutes.imageViewer,
        arguments: {
          'localPaths': localPaths,
          'remoteUrls': remoteUrls,
          'title': title,
          'initialIndex': initialIndex,
        },
      ),
    );
  }
}
