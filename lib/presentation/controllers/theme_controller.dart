import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/constants/app_strings.dart';
import '../../data/datasources/local_session_datasource.dart';

/// Persists and toggles Light/Dark theme modes across app restarts.
class ThemeController extends GetxController {
  ThemeController(this._sessionDataSource);

  final LocalSessionDataSource _sessionDataSource;
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  bool get isDark => themeMode.value == ThemeMode.dark;

  @override
  void onInit() {
    super.onInit();
    final saved = _sessionDataSource.getThemeMode();
    themeMode.value = saved == AppStrings.themeDark
        ? ThemeMode.dark
        : ThemeMode.light;
  }

  Future<void> toggleTheme() async {
    final next = isDark ? ThemeMode.light : ThemeMode.dark;
    themeMode.value = next;
    Get.changeThemeMode(next);
    await _sessionDataSource.setThemeMode(
      next == ThemeMode.dark ? AppStrings.themeDark : AppStrings.themeLight,
    );
  }
}
