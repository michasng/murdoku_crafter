import '../domain/index.dart';

final class PersonVerdict {
  const PersonVerdict({required this.person, required this.isCorrect});

  final Person person;

  final bool isCorrect;

  @override
  bool operator ==(Object other) =>
      other is PersonVerdict &&
      other.person == person &&
      other.isCorrect == isCorrect;

  @override
  int get hashCode => Object.hash(person, isCorrect);
}
