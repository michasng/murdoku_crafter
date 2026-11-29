import 'package:collection/collection.dart';

import 'cursor_preview_visual.dart';

part 'erase_cursor_preview.dart';

part 'no_cursor_preview.dart';
part 'place_cursor_preview.dart';

/// What a click at the hovered cell would add or remove, as the cursor
/// preview shows it; kinds are pure domain data for the map to draw.
sealed class CursorPreview {
  /// Creates a preview.
  const CursorPreview();
}
