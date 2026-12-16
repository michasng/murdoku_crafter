import 'play_tap_effect.dart';

List<PlayTapEffect> decideEraserTap({
  required int? placedCharacterId,
  required bool hasExclusionMark,
  required Set<int> candidateCharacterIds,
}) {
  if (placedCharacterId != null) {
    return [
      RemovePlacement(placedCharacterId),
      if (hasExclusionMark) const RemoveExclusionMark(),
    ];
  }
  if (hasExclusionMark) return const [RemoveExclusionMark()];
  return [
    for (final characterId in candidateCharacterIds)
      RemoveCandidateMark(characterId),
  ];
}
