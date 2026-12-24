import '../domain/index.dart';

part 'room_texture_visual.dart';
part 'candidate_initial_visual.dart';
part 'exclusion_icon_visual.dart';
part 'object_picture_visual.dart';
part 'person_token_visual.dart';

// Plain data rather than widgets, so previews stay comparable and free of Flutter.
sealed class CursorPreviewVisual {
  const CursorPreviewVisual();
}
