import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/window_asset_path.dart';

const _windowThicknessCellFraction = 1 / 8;

/// The window on a wall of [orientation] in a map of cells [cellSizePixels]
/// wide: as long as a cell and an eighth of a cell thick.
class WindowPicture extends StatelessWidget {
  /// Creates the picture of a window along a wall of [orientation].
  const WindowPicture({
    super.key,
    required this.orientation,
    required this.cellSizePixels,
  });

  /// Whether the wall runs horizontally or vertically.
  final BorderEdgeOrientation orientation;

  /// The width and height of a cell.
  final double cellSizePixels;

  /// The width of the picture.
  double get widthPixels => switch (orientation) {
    BorderEdgeOrientation.horizontal => cellSizePixels,
    BorderEdgeOrientation.vertical => _thicknessPixels,
  };

  /// The height of the picture.
  double get heightPixels => switch (orientation) {
    BorderEdgeOrientation.horizontal => _thicknessPixels,
    BorderEdgeOrientation.vertical => cellSizePixels,
  };

  /// The extent of the picture across the wall.
  double get _thicknessPixels => cellSizePixels * _windowThicknessCellFraction;

  @override
  Widget build(BuildContext context) => Image.asset(
    windowAssetPath(orientation),
    width: widthPixels,
    height: heightPixels,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
    semanticLabel: ObjectType.window.germanNoun,
  );
}
