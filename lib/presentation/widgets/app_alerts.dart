import 'package:alert_info/alert_info.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Centralized animated toast/banner helper powered by `alert_info`.
///
/// Uses [Get.context] (a descendant of the root [Overlay]) rather than
/// `Get.overlayContext` (the [Overlay] itself) so `Overlay.of(context)`
/// resolves reliably on both Android and iOS.
class AppAlerts {
  AppAlerts._();

  static void success(String message) => _show(message, type: TypeInfo.success);

  static void info(String message) => _show(message, type: TypeInfo.info);

  static void warning(String message) => _show(message, type: TypeInfo.warning);

  static void error(String message) => _show(message, type: TypeInfo.error);

  static void _show(String message, {required TypeInfo type}) {
    final context = Get.context;
    if (context == null || Overlay.maybeOf(context) == null) return;
    AlertInfo.show(
      context: context,
      text: message,
      typeInfo: type,
      duration: 2,
      backgroundColor: Theme.of(context).colorScheme.surface,
      textColor: Theme.of(context).colorScheme.onSurface,
    );
  }
}
