import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'character_verdict.dart';

/// The checked submission: a verdict per character in reveal order, and the
/// murderer once every character is correct.
final class SubmissionResult {
  /// Creates the result from [verdicts] and the revealed [murderer].
  const SubmissionResult({required this.verdicts, required this.murderer});

  /// The verdict on each character, in reveal order.
  final List<CharacterVerdict> verdicts;

  /// The murderer; `null` unless the submission is correct.
  final Character? murderer;

  /// Whether every character is placed as in the solution.
  bool get isCorrect => verdicts.every((verdict) => verdict.isCorrect);

  @override
  bool operator ==(Object other) =>
      other is SubmissionResult &&
      const ListEquality<CharacterVerdict>().equals(other.verdicts, verdicts) &&
      other.murderer == murderer;

  @override
  int get hashCode => Object.hash(Object.hashAll(verdicts), murderer);
}
