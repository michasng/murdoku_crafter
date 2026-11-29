import 'play_tap_effect.dart';

/// The effects of a short tap with the eraser on a cell: removes the
/// placed person and the exclusion mark, if any; never a candidate mark.
List<PlayTapEffect> decideEraserTap({
  required int? placedCharacterId,
  required bool hasExclusionMark,
}) => [
  if (placedCharacterId != null) RemovePlacement(placedCharacterId),
  if (hasExclusionMark) const RemoveExclusionMark(),
];
