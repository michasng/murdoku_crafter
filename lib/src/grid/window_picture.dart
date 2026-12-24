import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/window_asset_path.dart';

class WindowPicture extends StatelessWidget {
  const WindowPicture({
    super.key,
    required this.orientation,
    required this.cellSizePixels,
  });

  final CellEdgeOrientation orientation;

  final double cellSizePixels;

  double get widthPixels => switch (orientation) {
    CellEdgeOrientation.horizontal => cellSizePixels,
    CellEdgeOrientation.vertical => _thicknessPixels,
  };

  double get heightPixels => switch (orientation) {
    CellEdgeOrientation.horizontal => _thicknessPixels,
    CellEdgeOrientation.vertical => cellSizePixels,
  };

  double get _thicknessPixels => cellSizePixels / 8;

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
