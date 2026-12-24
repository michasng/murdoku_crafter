import 'package:collection/collection.dart';

import '../domain/index.dart';
import 'person_verdict.dart';

final class SubmissionResult {
  const SubmissionResult({required this.verdicts, required this.murderer});

  final List<PersonVerdict> verdicts;

  final Person? murderer;

  bool get isCorrect => verdicts.every((verdict) => verdict.isCorrect);

  @override
  bool operator ==(Object other) =>
      other is SubmissionResult &&
      const ListEquality<PersonVerdict>().equals(other.verdicts, verdicts) &&
      other.murderer == murderer;

  @override
  int get hashCode => Object.hash(Object.hashAll(verdicts), murderer);
}
