import '../../domain/index.dart';

final class SolverContext {
  SolverContext(this.puzzle) : mapFacts = GridFacts(puzzle);

  final Puzzle puzzle;

  final GridFacts mapFacts;

  List<Person> get persons => puzzle.persons;

  String nameOf(int personId) =>
      persons.firstWhere((person) => person.id == personId).name;
}
