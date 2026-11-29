import 'play_tap_effect.dart';

/// The effects of a short tap with the exclusion tool on a cell: toggles
/// the exclusion mark; refused on a cell with a placed person.
List<PlayTapEffect> decideExclusionMarkTap({
  required bool hasPlacement,
  required bool hasExclusionMark,
}) {
  if (hasPlacement) return const [];
  return [
    if (hasExclusionMark)
      const RemoveExclusionMark()
    else
      const AddExclusionMark(),
  ];
}
