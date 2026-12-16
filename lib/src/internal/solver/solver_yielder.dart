import '../../solver/cancellation_token.dart';

const _defaultYieldInterval = Duration(milliseconds: 16);

final class SolverYielder {
  SolverYielder({
    this.cancellationToken,
    this.yieldInterval = _defaultYieldInterval,
    Future<void> Function()? yieldToEventLoop,
  }) : _yieldToEventLoop = yieldToEventLoop ?? _defaultYield;

  final CancellationToken? cancellationToken;
  final Duration yieldInterval;
  final Future<void> Function() _yieldToEventLoop;
  final Stopwatch _stopwatch = Stopwatch()..start();

  bool get cancelled => cancellationToken?.cancelled ?? false;

  Future<bool> yieldIfNeeded() async {
    if (cancelled) return false;
    if (_stopwatch.elapsed < yieldInterval) return true;
    await _yieldToEventLoop();
    _stopwatch
      ..reset()
      ..start();
    return !cancelled;
  }

  static Future<void> _defaultYield() => Future<void>.delayed(Duration.zero);
}
