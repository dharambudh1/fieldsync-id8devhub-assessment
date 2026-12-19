import 'dart:math';

/// Pure-Dart exponential backoff policy with bounded jitter.
///
/// Formula:
/// `delay = min(maxDelay, baseDelay * 2^attempt) + random(0..jitterFactor * base)`
class RetryPolicy {
  RetryPolicy({
    this.maxAttempts = 5,
    this.baseDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
    this.jitterFactor = 0.25,
    Random? random,
  }) : assert(maxAttempts > 0, 'maxAttempts must be positive'),
       assert(jitterFactor >= 0 && jitterFactor <= 1, 'jitterFactor in [0, 1]'),
       _random = random ?? Random();

  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;
  final double jitterFactor;
  final Random _random;

  /// Returns whether another retry is allowed after [failedAttempts].
  bool shouldRetry(int failedAttempts) => failedAttempts < maxAttempts;

  /// Calculates backoff delay for a zero-based [attemptIndex].
  ///
  /// For example, with `baseDelay = 1s`:
  /// - attempt 0 -> ~1s
  /// - attempt 1 -> ~2s
  /// - attempt 2 -> ~4s
  /// - attempt 3 -> ~8s
  /// - attempt 4 -> ~16s (capped by [maxDelay])
  Duration delayForAttempt(int attemptIndex) {
    final safeAttempt = attemptIndex < 0 ? 0 : attemptIndex;
    final exponentialMs = baseDelay.inMilliseconds * pow(2, safeAttempt);
    final cappedMs = min(
      exponentialMs.toDouble(),
      maxDelay.inMilliseconds.toDouble(),
    );
    final jitterMs = cappedMs * jitterFactor * _random.nextDouble();
    return Duration(milliseconds: (cappedMs + jitterMs).round());
  }

  /// Calculates the wall-clock timestamp when the next attempt is allowed.
  DateTime nextRetryAt({required int attemptIndex, DateTime? now}) {
    final baseTime = now ?? DateTime.now();
    return baseTime.add(delayForAttempt(attemptIndex));
  }
}
