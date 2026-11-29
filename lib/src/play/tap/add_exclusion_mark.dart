part of 'play_tap_effect.dart';

/// Adds an exclusion mark.
final class AddExclusionMark extends PlayTapEffect {
  /// Creates the effect.
  const AddExclusionMark();

  @override
  bool operator ==(Object other) => other is AddExclusionMark;

  @override
  int get hashCode => (AddExclusionMark).hashCode;
}
