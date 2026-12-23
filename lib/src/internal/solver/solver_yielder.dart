import '../../solver/cancellation_token.dart';

final class SolverYielder {
  SolverYielder({
    this.cancellationToken,
    this.yieldInterval = const Duration(milliseconds: 16),
    Future<void> Function()? yieldToEventLoop,
    Duration Function()? elapsed,
  }) : _yieldToEventLoop = yieldToEventLoop ?? _defaultYield,
       _elapsed = elapsed ?? _defaultElapsed() {
    _lastYieldTime = _elapsed();
  }

  final CancellationToken? cancellationToken;
  final Duration yieldInterval;
  final Future<void> Function() _yieldToEventLoop;
  final Duration Function() _elapsed;
  late Duration _lastYieldTime;

  bool get cancelled => cancellationToken?.cancelled ?? false;

  Future<void> yieldIfNeeded() async {
    if (cancelled) return;
    if (_elapsed() - _lastYieldTime < yieldInterval) return;
    await _yieldToEventLoop();
    _lastYieldTime = _elapsed();
  }

  static Future<void> _defaultYield() => Future<void>.delayed(Duration.zero);

  static Duration Function() _defaultElapsed() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }
}
