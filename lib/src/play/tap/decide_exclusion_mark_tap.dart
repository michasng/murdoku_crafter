import 'play_tap_effect.dart';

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
