import '../domain/index.dart';

part 'area_texture_visual.dart';
part 'candidate_initial_visual.dart';
part 'exclusion_icon_visual.dart';
part 'object_picture_visual.dart';
part 'person_token_visual.dart';

/// A rendering of placed content the map already draws, referenced by the
/// cursor preview to draw at half opacity; kinds are pure domain data.
sealed class CursorPreviewVisual {
  /// Creates a visual.
  const CursorPreviewVisual();
}
