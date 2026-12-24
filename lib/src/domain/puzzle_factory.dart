import 'dart:math';

import 'cell.dart';
import 'grammatical_gender.dart';
import 'person.dart';
import 'person_name_generator.dart';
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

  final PersonNameGenerator nameGenerator;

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
    const defaultRoomDefinitionId = 0;
    final suspectCount = min(columnCount, rowCount) - 1;
    return Puzzle(
      id: generatePuzzleId(),
      name: name,
      columnCount: columnCount,
      rowCount: rowCount,
      cells: List.filled(
        columnCount * rowCount,
        const Cell(roomDefinitionId: defaultRoomDefinitionId, roomId: 0),
      ),
      roomDefinitions: [
        RoomDefinition(
          id: defaultRoomDefinitionId,
          name: 'Wald',
          texture: RoomTexture.defaultTexture,
          gender: GrammaticalGender.masculine,
        ),
      ],
      persons: _createPersons(suspectCount),
      status: PuzzleStatus.unchecked,
    );
  }

  List<Person> _createPersons(int suspectCount) {
    final persons = <Person>[];
    for (var id = 0; id <= suspectCount; id++) {
      final isVictim = id == suspectCount;
      final initial = isVictim ? victimInitial : suspectInitials[id];
      final identity = nameGenerator.pickPerson(initial);
      persons.add(
        Person(
          id: id,
          name: identity.name,
          gender: identity.gender,
          skin: skinPicker.pick(
            unavailable: persons.map((person) => person.skin),
          ),
          isVictim: isVictim,
        ),
      );
    }
    return persons;
  }
}
