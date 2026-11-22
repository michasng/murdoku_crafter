import 'dart:math';

import 'area_definition.dart';
import 'area_texture.dart';
import 'avatar.dart';
import 'cell.dart';
import 'character.dart';
import 'character_name_generator.dart';
import 'puzzle.dart';
import 'puzzle_status.dart';

/// Creates new puzzles with a default area and a cast of characters.
final class PuzzleFactory {
  /// Creates a factory that names characters with [nameGenerator] and
  /// identifies puzzles with [generatePuzzleId].
  const PuzzleFactory({
    required this.nameGenerator,
    required this.generatePuzzleId,
  });

  /// The smallest number of columns or rows of a canvas.
  static const minimumCanvasSize = 4;

  /// The largest number of columns or rows of a canvas.
  static const maximumCanvasSize = 12;

  static const _suspectInitials = 'ABCDEFGHIJK';
  static const _victimInitial = 'O';
  static const _defaultAreaDefinitionId = 0;

  /// Picks the characters' names.
  final CharacterNameGenerator nameGenerator;

  /// Returns a fresh puzzle ID on every call.
  final String Function() generatePuzzleId;

  /// A new unchecked puzzle whose cells all lie in one default area, with
  /// min([columnCount], [rowCount]) characters; throws an [ArgumentError] if
  /// the canvas size is outside [minimumCanvasSize]..[maximumCanvasSize].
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
        const Cell(areaDefinitionId: _defaultAreaDefinitionId),
      ),
      areaDefinitions: [
        AreaDefinition(
          id: _defaultAreaDefinitionId,
          name: 'Raum',
          texture: AreaTexture.values.first,
        ),
      ],
      characters: [
        for (var index = 0; index < suspectCount; index++)
          _createCharacter(id: index, initial: _suspectInitials[index]),
        _createCharacter(id: suspectCount, initial: _victimInitial),
      ],
      status: PuzzleStatus.unchecked,
    );
  }

  Character _createCharacter({required int id, required String initial}) =>
      Character(
        id: id,
        name: nameGenerator.pickName(initial),
        avatar: Avatar.standard,
        isVictim: initial == _victimInitial,
      );
}
