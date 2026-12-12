import 'package:material_ui/material_ui.dart';

/// The rotation in fractional clockwise turns that points the iron
/// sword, drawn from its bottom-left handle toward the top-right
/// corner, straight up.
const ironSwordUprightTurns = -0.125;

/// The murderer's iron sword, [sizePixels] wide and high, drawn with its
/// handle's pommel in the bottom-left corner and its tip in the
/// top-right corner.
class IronSwordPicture extends StatelessWidget {
  /// Creates the iron sword picture.
  const IronSwordPicture({super.key, required this.sizePixels});

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/reveal/iron_sword.png',
    width: sizePixels,
    height: sizePixels,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
    semanticLabel: 'Eisenschwert',
  );
}
