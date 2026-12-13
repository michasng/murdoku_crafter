part of 'play_tap_effect.dart';

final class AddExclusionMark extends PlayTapEffect {
  const AddExclusionMark();

  @override
  bool operator ==(Object other) => other is AddExclusionMark;

  @override
  int get hashCode => (AddExclusionMark).hashCode;
}
