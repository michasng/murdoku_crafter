import 'character.dart';

/// The name to display for [character] on screens and in print: with the
/// pronoun in parentheses while their clue has no conditions, e.g. "Anton
/// (Er)"; a person with conditions and the victim, whose clue is fixed, are
/// shown by name alone.
String formatCharacterName(Character character) =>
    character.clue.conditions.isEmpty
    ? '${character.name} (${character.gender.pronoun})'
    : character.name;
