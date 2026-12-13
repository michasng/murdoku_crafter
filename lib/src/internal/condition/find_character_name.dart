import 'package:collection/collection.dart';

import '../../domain/character.dart';

const _unknownCharacterName = '?';

String findCharacterName(List<Character> characters, int characterId) =>
    characters
        .firstWhereOrNull((character) => character.id == characterId)
        ?.name ??
    _unknownCharacterName;
