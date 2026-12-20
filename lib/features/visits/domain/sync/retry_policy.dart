import 'dart:math';

import 'package:clock/clock.dart';

class RetryPolicy {
  RetryPolicy({Random? random}) : _random = random ?? Random();

  final Random _random;

  static const Duration baseDelay = Duration(seconds: 2);
  static const Duration maxDelay = Duration(minutes: 5);
  static const double jitterFraction = 0.2;

  Duration delayForAttempt(int attemptsAfterFailure) {
    final exponent = attemptsAfterFailure.clamp(0, 20);
    final multiplied = baseDelay.inMilliseconds * pow(2, exponent);
    final capped = min(multiplied, maxDelay.inMilliseconds.toDouble());
    final jitterRange = capped * jitterFraction;
    final jitter = _random.nextDouble() * jitterRange * 2 - jitterRange;
    final ms = (capped + jitter).round().clamp(500, maxDelay.inMilliseconds);
    return Duration(milliseconds: ms);
  }

  DateTime scheduleNext(int attemptsAfterFailure) {
    return clock.now().add(delayForAttempt(attemptsAfterFailure));
  }
}
