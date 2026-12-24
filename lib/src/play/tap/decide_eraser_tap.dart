import 'play_tap_effect.dart';

List<PlayTapEffect> decideEraserTap({
  required int? placedPersonId,
  required bool hasExclusionMark,
  required Set<int> candidatePersonIds,
}) {
  if (placedPersonId != null) {
    return [
      RemovePlacement(placedPersonId),
      if (hasExclusionMark) const RemoveExclusionMark(),
    ];
  }
  if (hasExclusionMark) return const [RemoveExclusionMark()];
  return [
    for (final personId in candidatePersonIds) RemoveCandidateMark(personId),
  ];
}
