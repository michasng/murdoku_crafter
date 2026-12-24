import '../../domain/cell_position.dart';
import '../../domain/character.dart';
import '../../domain/character_options.dart';
import '../../domain/condition/truth.dart';
import '../../domain/grid_facts.dart';
import 'candidate_cells.dart';
import 'truth_of_cells.dart';

Truth evaluateInRoomOf(
  CellPosition cell,
  Character character,
  GridFacts mapFacts,
  CharacterOptions options,
) => truthOfCells(
  candidateCells(options, character.id, cell),
  (candidate) => mapFacts.areInSameRoom(cell, candidate),
);
