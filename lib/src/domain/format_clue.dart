import 'package:collection/collection.dart';

import 'character.dart';
import 'clue/index.dart';
import 'object_type.dart';

const _unknownCharacterName = '?';

/// The German sentence for [clue], naming referenced characters from
/// [characters], e.g. "Einzige Person neben einer Pflanze".
String formatClue(Clue clue, {required List<Character> characters}) {
  String nameOf(int characterId) =>
      characters
          .firstWhereOrNull((character) => character.id == characterId)
          ?.name ??
      _unknownCharacterName;

  return switch (clue) {
    BesideClue(:final objectType, :final isOnlyPerson) => _withOnlyPerson(
      'neben ${_withArticle(objectType)}',
      isOnlyPerson: isOnlyPerson,
    ),
    OnClue(:final objectType, :final isOnlyPerson) => _withOnlyPerson(
      'auf ${_withArticle(objectType)}',
      isOnlyPerson: isOnlyPerson,
    ),
    DirectionClue(:final direction, :final characterId, :final isOnlyPerson) =>
      _withOnlyPerson(
        '${direction.germanAdverb} von ${nameOf(characterId)}',
        isOnlyPerson: isOnlyPerson,
      ),
    InRowClue(:final row) => 'In Zeile ${row + 1}',
    InColumnClue(:final column) => 'In Spalte ${column + 1}',
    AloneClue() => 'Allein',
    AloneWithClue(:final characterId) => 'Allein mit ${nameOf(characterId)}',
  };
}

String _withArticle(ObjectType objectType) =>
    '${objectType.gender.indefiniteDativeArticle} ${objectType.germanNoun}';

String _withOnlyPerson(String condition, {required bool isOnlyPerson}) {
  if (isOnlyPerson) return 'Einzige Person $condition';
  return '${condition.substring(0, 1).toUpperCase()}${condition.substring(1)}';
}
