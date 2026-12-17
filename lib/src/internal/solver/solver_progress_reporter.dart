import '../../domain/index.dart';
import '../../solver/solver_phase.dart';
import '../../solver/solver_progress.dart';

const _defaultThrottleInterval = Duration(milliseconds: 200);

final class SolverProgressReporter {
  SolverProgressReporter({
    this.onProgress,
    this.throttleInterval = _defaultThrottleInterval,
    Duration Function()? elapsed,
  }) : _elapsed = elapsed ?? _defaultElapsed();

  final void Function(SolverProgress progress)? onProgress;
  final Duration throttleInterval;
  final Duration Function() _elapsed;

  SolverPhase? _lastPhase;
  Duration? _lastReportTime;

  void report({
    required SolverPhase phase,
    required Map<int, CellPosition> Function() positionsByCharacterId,
    int? placedPersonCount,
    int? totalPersonCount,
    Map<int, Set<CellPosition>>? deducedOptionsByCharacterId,
    bool force = false,
  }) {
    final callback = onProgress;
    if (callback == null) return;
    final now = _elapsed();
    final lastReportTime = _lastReportTime;
    final phaseChanged = _lastPhase != phase;
    if (!force &&
        !phaseChanged &&
        lastReportTime != null &&
        now - lastReportTime < throttleInterval) {
      return;
    }
    _lastPhase = phase;
    _lastReportTime = now;
    callback(
      SolverProgress(
        phase: phase,
        positionsByCharacterId: Map.unmodifiable(positionsByCharacterId()),
        placedPersonCount: placedPersonCount,
        totalPersonCount: totalPersonCount,
        deducedOptionsByCharacterId: deducedOptionsByCharacterId,
      ),
    );
  }

  static Duration Function() _defaultElapsed() {
    final stopwatch = Stopwatch()..start();
    return () => stopwatch.elapsed;
  }
}
