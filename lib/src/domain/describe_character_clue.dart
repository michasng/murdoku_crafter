import 'character.dart';
import 'format_clue.dart';

/// The text shown for [character]'s clue: the victim's fixed rule, "Kein
/// Hinweis" without a clue, otherwise the clue formatted against [characters].
String describeCharacterClue(
  Character character, {
  required List<Character> characters,
}) {
  if (character.isVictim) return 'Allein mit dem Mörder';
  final clue = character.clue;
  if (clue == null) return 'Kein Hinweis';
  return formatClue(clue, characters: characters);
}
