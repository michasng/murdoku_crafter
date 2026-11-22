import 'dart:async';

/// A wait that only ends when told to, remembering the durations asked for.
final class WaitFake {
  /// The durations passed to [wait], in order.
  final List<Duration> requestedDurations = [];

  Completer<void>? _pendingWait;
  Completer<void>? _nextWaitRequest;

  /// Waits until [elapse] or [elapseUntilNextWait] is called.
  Future<void> wait(Duration duration) {
    requestedDurations.add(duration);
    final pendingWait = Completer<void>();
    _pendingWait = pendingWait;
    _nextWaitRequest?.complete();
    _nextWaitRequest = null;
    return pendingWait.future;
  }

  /// Ends the pending wait.
  void elapse() => _pendingWait?.complete();

  /// Ends the pending wait and completes once the next wait is requested.
  Future<void> elapseUntilNextWait() {
    final nextWaitRequest = Completer<void>();
    _nextWaitRequest = nextWaitRequest;
    elapse();
    return nextWaitRequest.future;
  }
}
