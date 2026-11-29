part of 'play_tap_effect.dart';

/// Removes an exclusion mark.
final class RemoveExclusionMark extends PlayTapEffect {
  /// Creates the effect.
  const RemoveExclusionMark();

  @override
  bool operator ==(Object other) => other is RemoveExclusionMark;

  @override
  int get hashCode => (RemoveExclusionMark).hashCode;
}
