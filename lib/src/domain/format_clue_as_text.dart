import 'character.dart';
import 'clue/clue.dart';
import 'format_clue.dart';

/// The text of [clue] without styling, e.g. "Er war neben einer Pflanze.".
String formatClueAsText(
  Clue clue, {
  required Character owner,
  required List<Character> characters,
}) => formatClue(
  clue,
  owner: owner,
  characters: characters,
).map((segment) => segment.text).join();
