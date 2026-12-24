import 'clue/clue.dart';
import 'format_clue.dart';
import 'person.dart';

String formatClueAsText(
  Clue clue, {
  required Person owner,
  required List<Person> persons,
}) => formatClue(
  clue,
  owner: owner,
  persons: persons,
).map((segment) => segment.text).join();
