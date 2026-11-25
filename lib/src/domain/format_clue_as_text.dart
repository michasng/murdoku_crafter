import 'character.dart';
import 'clue/clue.dart';
import 'format_clue.dart';

/// The text of [clue] without styling, e.g. "War neben einer Pflanze.".
String formatClueAsText(Clue clue, {required List<Character> characters}) =>
    formatClue(
      clue,
      characters: characters,
    ).map((segment) => segment.text).join();
