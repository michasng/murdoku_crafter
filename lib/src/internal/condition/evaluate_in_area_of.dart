import '../../domain/cell_position.dart';
import '../../domain/character.dart';
import '../../domain/character_options.dart';
import '../../domain/condition/truth.dart';
import '../../domain/map_facts.dart';
import 'candidate_cells.dart';
import 'truth_of_cells.dart';

/// Whether [character] ends up in the area of [cell] while another character
/// stands on [cell].
Truth evaluateInAreaOf(
  CellPosition cell,
  Character character,
  MapFacts mapFacts,
  CharacterOptions options,
) => truthOfCells(
  candidateCells(options, character.id, cell),
  (candidate) => mapFacts.areInSameArea(cell, candidate),
);
