import 'dart:math' as math;

final class ReconnectPolicy {
  const ReconnectPolicy({
    this.baseDelay = const Duration(seconds: 1),
    this.maxDelay = const Duration(seconds: 30),
  });

  final Duration baseDelay;
  final Duration maxDelay;

  Duration delayForAttempt(int attempt) {
    if (attempt < 1 || baseDelay <= Duration.zero || maxDelay <= Duration.zero) {
      return Duration.zero;
    }
    final maximum = maxDelay.inMilliseconds;
    var delay = math.min(baseDelay.inMilliseconds, maximum);
    for (var index = 1; index < attempt && delay < maximum; index++) {
      delay = math.min(delay * 2, maximum);
    }
    return Duration(milliseconds: delay);
  }
}
