import 'package:collection/collection.dart';

import '../../domain/character.dart';

const _unknownCharacterName = '?';

/// The name of the character with [characterId] among [characters], or "?"
/// if there is none.
String findCharacterName(List<Character> characters, int characterId) =>
    characters
        .firstWhereOrNull((character) => character.id == characterId)
        ?.name ??
    _unknownCharacterName;
