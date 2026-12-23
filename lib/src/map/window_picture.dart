import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/window_asset_path.dart';

class WindowPicture extends StatelessWidget {
  const WindowPicture({
    super.key,
    required this.orientation,
    required this.cellSizePixels,
  });

  final BorderEdgeOrientation orientation;

  final double cellSizePixels;

  double get widthPixels => switch (orientation) {
    BorderEdgeOrientation.horizontal => cellSizePixels,
    BorderEdgeOrientation.vertical => _thicknessPixels,
  };

  double get heightPixels => switch (orientation) {
    BorderEdgeOrientation.horizontal => _thicknessPixels,
    BorderEdgeOrientation.vertical => cellSizePixels,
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
