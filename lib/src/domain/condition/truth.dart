/// Whether a statement certainly holds, certainly fails, or is not decided
/// yet by what is known.
enum Truth {
  /// Certainly holds.
  yes,

  /// Certainly fails.
  no,

  /// Not decided yet.
  unknown;

  /// [yes] for `true`, otherwise [no].
  static Truth of(bool value) => value ? yes : no;

  /// [yes] if every one of [truths] is [yes], [no] if any is [no], otherwise
  /// [unknown].
  static Truth all(Iterable<Truth> truths) {
    var result = yes;
    for (final truth in truths) {
      if (truth == no) return no;
      if (truth == unknown) result = unknown;
    }
    return result;
  }

  /// Whether exactly [target] of [truths] hold: [no] when too many are
  /// [yes] or too few can still become [yes].
  static Truth countEquals(Iterable<Truth> truths, {required int target}) {
    final yesCount = truths.where((truth) => truth == yes).length;
    final unknownCount = truths.where((truth) => truth == unknown).length;
    if (yesCount > target || yesCount + unknownCount < target) return no;
    return unknownCount == 0 ? yes : unknown;
  }

  /// [no] for [yes], [yes] for [no], [unknown] stays.
  Truth get negated => switch (this) {
    yes => no,
    no => yes,
    unknown => unknown,
  };
}
