import 'play_tap_effect.dart';

List<PlayTapEffect> decideEraserTap({
  required int? placedCharacterId,
  required bool hasExclusionMark,
}) => [
  if (placedCharacterId != null) RemovePlacement(placedCharacterId),
  if (hasExclusionMark) const RemoveExclusionMark(),
];
