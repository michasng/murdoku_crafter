/// How fast the solver visualization moves from one step to the next.
enum ReplaySpeed {
  /// Two seconds per step.
  slow(stepDuration: Duration(seconds: 2)),

  /// One second per step.
  normal(stepDuration: Duration(seconds: 1)),

  /// A quarter second per step.
  fast(stepDuration: Duration(milliseconds: 250));

  const ReplaySpeed({required this.stepDuration});

  /// How long each step is shown.
  final Duration stepDuration;
}
