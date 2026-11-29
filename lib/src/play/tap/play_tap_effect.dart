part 'add_candidate_mark.dart';
part 'add_exclusion_mark.dart';
part 'remove_candidate_mark.dart';
part 'remove_exclusion_mark.dart';
part 'remove_placement.dart';

/// One change a short tap makes to the play state.
sealed class PlayTapEffect {
  /// Creates an effect.
  const PlayTapEffect();
}
