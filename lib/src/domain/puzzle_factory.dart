import 'dart:math';

import 'cell.dart';
import 'character.dart';
import 'character_name_generator.dart';
import 'grammatical_gender.dart';
import 'puzzle.dart';
import 'puzzle_status.dart';
import 'room_definition.dart';
import 'room_texture.dart';
import 'skin_picker.dart';
import 'suspect_initials.dart';
import 'victim_initial.dart';

final class PuzzleFactory {
  const PuzzleFactory({
    required this.nameGenerator,
    required this.skinPicker,
    required this.generatePuzzleId,
  });

  static const minimumCanvasSize = 4;

  static const maximumCanvasSize = 12;

  static const _defaultRoomDefinitionId = 0;
  static const _defaultRoomId = 0;

  final CharacterNameGenerator nameGenerator;

  final SkinPicker skinPicker;

  final String Function() generatePuzzleId;

  Puzzle createPuzzle({
    required String name,
    required int columnCount,
    required int rowCount,
  }) {
    RangeError.checkValueInInterval(
      columnCount,
      minimumCanvasSize,
      maximumCanvasSize,
      'columnCount',
    );
    RangeError.checkValueInInterval(
      rowCount,
      minimumCanvasSize,
      maximumCanvasSize,
      'rowCount',
    );
    final suspectCount = min(columnCount, rowCount) - 1;
    return Puzzle(
      id: generatePuzzleId(),
      name: name,
      columnCount: columnCount,
      rowCount: rowCount,
      cells: List.filled(
        columnCount * rowCount,
        const Cell(
          roomDefinitionId: _defaultRoomDefinitionId,
          roomId: _defaultRoomId,
        ),
      ),
      roomDefinitions: [
        RoomDefinition(
          id: _defaultRoomDefinitionId,
          name: 'Wald',
          texture: RoomTexture.defaultTexture,
          gender: GrammaticalGender.masculine,
        ),
      ],
      characters: _createCharacters(suspectCount),
      status: PuzzleStatus.unchecked,
    );
  }

  List<Character> _createCharacters(int suspectCount) {
    final characters = <Character>[];
    for (var id = 0; id <= suspectCount; id++) {
      final isVictim = id == suspectCount;
      final initial = isVictim ? victimInitial : suspectInitials[id];
      final person = nameGenerator.pickPerson(initial);
      characters.add(
        Character(
          id: id,
          name: person.name,
          gender: person.gender,
          skin: skinPicker.pick(
            unavailable: characters.map((character) => character.skin),
          ),
          isVictim: isVictim,
        ),
      );
    }
    return characters;
  }
}
