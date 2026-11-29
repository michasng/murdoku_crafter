import 'package:collection/collection.dart';

import '../../domain/index.dart';
import '../tool/index.dart';
import 'decide_candidate_mark_tap.dart';
import 'decide_eraser_tap.dart';
import 'decide_exclusion_mark_tap.dart';
import 'play_tap_effect.dart';

/// The effects a short tap with [tool] on the cell at [position] has:
/// none after submission, on an empty cell or on a blocked cell;
/// otherwise the tool's decision over the marks and placements as they
/// stand.
List<PlayTapEffect> decidePlayTap({
  required PlayTool tool,
  required CellPosition position,
  required Puzzle puzzle,
  required Map<int, CellPosition> positionsByCharacterId,
  required Map<CellPosition, Set<int>> candidateCharacterIdsByPosition,
  required Set<CellPosition> manualExclusionMarks,
  required bool isSubmitted,
}) {
  if (isSubmitted) return const [];
  if (puzzle.cellAt(position).isEmpty) return const [];
  final blockedCells = findBlockedCells(
    puzzle,
    positionsByCharacterId.values.toSet(),
  );
  if (blockedCells.contains(position)) return const [];
  switch (tool) {
    case PlayCharacterTool(:final characterId):
      return decideCandidateMarkTap(
        characterId: characterId,
        cell: puzzle.cellAt(position),
        hasPlacement: positionsByCharacterId.containsValue(position),
        hasCandidateMark:
            candidateCharacterIdsByPosition[position]?.contains(characterId) ??
            false,
      );
    case ExclusionTool():
      return decideExclusionMarkTap(
        hasPlacement: positionsByCharacterId.containsValue(position),
        hasExclusionMark: manualExclusionMarks.contains(position),
      );
    case PlayEraserTool():
      return decideEraserTap(
        placedCharacterId: positionsByCharacterId.entries
            .firstWhereOrNull((entry) => entry.value == position)
            ?.key,
        hasExclusionMark: manualExclusionMarks.contains(position),
      );
  }
}
