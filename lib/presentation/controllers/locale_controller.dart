import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../data/datasources/local_session_datasource.dart';

/// Manages the active locale across English, Hindi, and Gujarati.
class LocaleController extends GetxController {
  LocaleController(this._sessionDataSource);

  final LocalSessionDataSource _sessionDataSource;

  static const List<({String code, String label, Locale locale})> supported = [
    (code: 'en_US', label: 'English', locale: Locale('en', 'US')),
    (code: 'hi_IN', label: 'हिन्दी', locale: Locale('hi', 'IN')),
    (code: 'gu_IN', label: 'ગુજરાતી', locale: Locale('gu', 'IN')),
  ];

  final Rx<Locale> locale = const Locale('en', 'US').obs;

  String get currentCode =>
      '${locale.value.languageCode}_${locale.value.countryCode ?? ''}';

  @override
  void onInit() {
    super.onInit();
    final saved = _sessionDataSource.getLocaleCode();
    if (saved != null) {
      final match = supported.where((e) => e.code == saved).firstOrNull;
      if (match != null) locale.value = match.locale;
    }
  }

  Future<void> selectLocale(String code) async {
    final match = supported.where((e) => e.code == code).firstOrNull;
    if (match == null) return;
    locale.value = match.locale;
    await Get.updateLocale(match.locale);
    unawaited(_sessionDataSource.setLocaleCode(match.code));
  }
}
