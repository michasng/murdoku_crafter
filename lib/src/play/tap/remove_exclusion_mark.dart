part of 'play_tap_effect.dart';

final class RemoveExclusionMark extends PlayTapEffect {
  const RemoveExclusionMark();

  @override
  bool operator ==(Object other) => other is RemoveExclusionMark;

  @override
  int get hashCode => (RemoveExclusionMark).hashCode;
}
