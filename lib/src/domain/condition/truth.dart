enum Truth {
  yes,

  no,

  unknown;

  static Truth of(bool value) => value ? yes : no;

  static Truth all(Iterable<Truth> truths) {
    var result = yes;
    for (final truth in truths) {
      if (truth == no) return no;
      if (truth == unknown) result = unknown;
    }
    return result;
  }

  static Truth countEquals(Iterable<Truth> truths, {required int target}) {
    final yesCount = truths.where((truth) => truth == yes).length;
    final unknownCount = truths.where((truth) => truth == unknown).length;
    if (yesCount > target || yesCount + unknownCount < target) return no;
    return unknownCount == 0 ? yes : unknown;
  }

  Truth get negated => switch (this) {
    yes => no,
    no => yes,
    unknown => unknown,
  };
}
