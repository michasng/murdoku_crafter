import 'character.dart';

String formatCharacterName(Character character) =>
    character.clue.conditions.isEmpty
    ? '${character.name} (${character.gender.pronoun})'
    : character.name;
