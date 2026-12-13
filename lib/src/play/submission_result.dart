import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'character_verdict.dart';

final class SubmissionResult {
  const SubmissionResult({required this.verdicts, required this.murderer});

  final List<CharacterVerdict> verdicts;

  final Character? murderer;

  bool get isCorrect => verdicts.every((verdict) => verdict.isCorrect);

  @override
  bool operator ==(Object other) =>
      other is SubmissionResult &&
      const ListEquality<CharacterVerdict>().equals(other.verdicts, verdicts) &&
      other.murderer == murderer;

  @override
  int get hashCode => Object.hash(Object.hashAll(verdicts), murderer);
}
