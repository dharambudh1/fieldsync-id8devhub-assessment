import 'dart:async';

/// Tracks in-flight sync locks and per-visit exponential backoff timers.
///
/// Keeping scheduling logic separate from [VisitRepositoryImpl] prevents
/// duplicate concurrent uploads and makes cleanup deterministic.
class VisitSyncScheduler {
  final Set<String> _inFlightKeys = {};
  final Map<String, Timer> _retryTimers = {};

  /// Builds a collision-free key scoped by both agent and visit ID.
  String keyFor(String agentId, String visitId) => '$agentId:$visitId';

  /// Attempts to acquire the in-flight lock for `(agentId, visitId)`.
  /// Returns `false` if a sync for this visit is already running.
  bool acquire(String agentId, String visitId) {
    return _inFlightKeys.add(keyFor(agentId, visitId));
  }

  /// Releases the in-flight lock once the sync attempt finishes.
  void release(String agentId, String visitId) {
    _inFlightKeys.remove(keyFor(agentId, visitId));
  }

  /// Cancels any queued backoff timer for `(agentId, visitId)`.
  void cancel(String agentId, String visitId) {
    _retryTimers.remove(keyFor(agentId, visitId))?.cancel();
  }

  /// Schedules [onRetry] to fire after [delay], replacing any prior timer.
  void schedule({
    required String agentId,
    required String visitId,
    required Duration delay,
    required VoidCallback onRetry,
  }) {
    cancel(agentId, visitId);
    final key = keyFor(agentId, visitId);
    _retryTimers[key] = Timer(delay, () {
      _retryTimers.remove(key);
      onRetry();
    });
  }

  /// Cancels all pending retry timers during repository disposal.
  void dispose() {
    for (final timer in _retryTimers.values) {
      timer.cancel();
    }
    _retryTimers.clear();
    _inFlightKeys.clear();
  }
}

typedef VoidCallback = void Function();
