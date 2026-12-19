import 'dart:async';

import 'package:flutter/widgets.dart';

/// Coordinates automatic offline queue flushes whenever the app returns
/// to the foreground (`AppLifecycleState.resumed`).
///
/// For OS-terminated background execution in production, wire the same
/// [onResumeFlush] callback into `workmanager` (Android) or
/// `BGTaskScheduler` (iOS).
class BackgroundSyncCoordinator with WidgetsBindingObserver {
  BackgroundSyncCoordinator({
    required this.onResumeFlush,
    this.minInterval = const Duration(seconds: 15),
  });

  final Future<void> Function() onResumeFlush;
  final Duration minInterval;

  bool _attached = false;
  DateTime? _lastFlushAt;

  void attach() {
    if (_attached) return;
    WidgetsBinding.instance.addObserver(this);
    _attached = true;
  }

  void detach() {
    if (!_attached) return;
    WidgetsBinding.instance.removeObserver(this);
    _attached = false;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final now = DateTime.now();
    if (_lastFlushAt != null && now.difference(_lastFlushAt!) < minInterval) {
      return;
    }
    _lastFlushAt = now;
    unawaited(onResumeFlush());
  }
}
