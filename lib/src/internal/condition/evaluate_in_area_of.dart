import '../../domain/cell_position.dart';
import '../../domain/condition/truth.dart';
import '../../domain/grid_facts.dart';
import '../../domain/person.dart';
import '../../domain/person_options.dart';
import 'candidate_cells.dart';
import 'truth_of_cells.dart';

Truth evaluateInAreaOf(
  CellPosition cell,
  Person person,
  GridFacts gridFacts,
  PersonOptions options,
) => truthOfCells(
  candidateCells(options, person.id, cell),
  (candidate) => gridFacts.areInSameArea(cell, candidate),
);
