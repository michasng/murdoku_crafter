import 'dart:math';

/// A [Random] that always returns [value], clamped to the requested range.
class RandomStub implements Random {
  RandomStub(this.value);

  final int value;

  @override
  int nextInt(int max) => value.clamp(0, max - 1);

  @override
  bool nextBool() => value.isOdd;

  @override
  double nextDouble() => 0;
}
