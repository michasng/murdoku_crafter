import '../../domain/index.dart';
import 'play_tap_effect.dart';

/// The effects of a short tap with a character tool on a cell: toggles the
/// character's candidate mark; refused on a cell that cannot hold a person
/// or already holds a placed person.
List<PlayTapEffect> decideCandidateMarkTap({
  required int characterId,
  required Cell cell,
  required bool hasPlacement,
  required bool hasCandidateMark,
}) {
  if (cell.isEmpty || cell.objectType?.isOccupiable == false) return const [];
  if (hasPlacement) return const [];
  return [
    if (hasCandidateMark)
      RemoveCandidateMark(characterId)
    else
      AddCandidateMark(characterId),
  ];
}
