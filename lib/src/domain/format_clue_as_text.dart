import 'character.dart';
import 'clue/clue.dart';
import 'format_clue.dart';

String formatClueAsText(
  Clue clue, {
  required Character owner,
  required List<Character> characters,
}) => formatClue(
  clue,
  owner: owner,
  characters: characters,
).map((segment) => segment.text).join();
