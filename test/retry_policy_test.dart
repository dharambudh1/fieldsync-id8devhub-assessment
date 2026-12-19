import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:id8devhub_assessment/core/network/retry_policy.dart';

void main() {
  group('RetryPolicy', () {
    test('doubles delay exponentially and respects maxDelay cap', () {
      final policy = RetryPolicy(
        maxDelay: const Duration(seconds: 8),
        jitterFactor: 0.0,
      );

      expect(policy.delayForAttempt(0), const Duration(seconds: 1));
      expect(policy.delayForAttempt(1), const Duration(seconds: 2));
      expect(policy.delayForAttempt(2), const Duration(seconds: 4));
      expect(policy.delayForAttempt(3), const Duration(seconds: 8));
      expect(policy.delayForAttempt(4), const Duration(seconds: 8));
      expect(policy.delayForAttempt(10), const Duration(seconds: 8));
    });

    test('applies bounded jitter when jitterFactor > 0', () {
      final policy = RetryPolicy(
        maxAttempts: 4,
        baseDelay: const Duration(seconds: 2),
        random: Random(42),
      );

      final delay = policy.delayForAttempt(1); // base 4s + [0..1s]
      expect(delay.inMilliseconds, greaterThanOrEqualTo(4000));
      expect(delay.inMilliseconds, lessThanOrEqualTo(5000));
    });

    test('stops retrying once maxAttempts is reached', () {
      final policy = RetryPolicy(maxAttempts: 3);

      expect(policy.shouldRetry(0), isTrue);
      expect(policy.shouldRetry(1), isTrue);
      expect(policy.shouldRetry(2), isTrue);
      expect(policy.shouldRetry(3), isFalse);
      expect(policy.shouldRetry(5), isFalse);
    });
  });
}
