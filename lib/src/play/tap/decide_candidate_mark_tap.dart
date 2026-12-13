import '../../domain/index.dart';
import 'play_tap_effect.dart';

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
