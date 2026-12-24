import '../../domain/index.dart';

final class SolverContext {
  SolverContext(this.puzzle) : gridFacts = GridFacts(puzzle);

  final Puzzle puzzle;

  final GridFacts gridFacts;

  List<Person> get persons => puzzle.persons;

  String nameOf(int personId) =>
      persons.firstWhere((person) => person.id == personId).name;
}
