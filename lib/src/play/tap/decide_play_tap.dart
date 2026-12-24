import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../tool/index.dart';
import 'decide_candidate_mark_tap.dart';
import 'decide_eraser_tap.dart';
import 'decide_exclusion_mark_tap.dart';
import 'play_tap_effect.dart';

List<PlayTapEffect> decidePlayTap({
  required PlayTool tool,
  required CellPosition position,
  required Puzzle puzzle,
  required Map<int, CellPosition> positionsByPersonId,
  required Map<CellPosition, Set<int>> candidatePersonIdsByPosition,
  required Set<CellPosition> manualExclusionMarks,
  required bool isSubmitted,
}) {
  if (isSubmitted) return const [];
  if (puzzle.cellAt(position).isEmpty) return const [];
  final blockedCells = findBlockedCells(
    puzzle,
    positionsByPersonId.values.toSet(),
  );
  if (blockedCells.contains(position)) return const [];
  switch (tool) {
    case PlayPersonTool(:final personId):
      return decideCandidateMarkTap(
        personId: personId,
        cell: puzzle.cellAt(position),
        hasPlacement: positionsByPersonId.containsValue(position),
        hasCandidateMark:
            candidatePersonIdsByPosition[position]?.contains(personId) ?? false,
      );
    case ExclusionTool():
      return decideExclusionMarkTap(
        hasPlacement: positionsByPersonId.containsValue(position),
        hasExclusionMark: manualExclusionMarks.contains(position),
      );
    case PlayEraserTool():
      return decideEraserTap(
        placedPersonId: positionsByPersonId.entries
            .firstWhereOrNull((entry) => entry.value == position)
            ?.key,
        hasExclusionMark: manualExclusionMarks.contains(position),
        candidatePersonIds: candidatePersonIdsByPosition[position] ?? const {},
      );
  }
}
