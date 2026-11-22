import 'package:material_ui/material_ui.dart';

/// The edge length of every list tile's leading picture.
const tileLeadingSizePixels = 48.0;

/// Centers [child] in a square of [tileLeadingSizePixels], so that list tiles
/// with icons align with those with pictures.
class TileLeading extends StatelessWidget {
  /// Creates the leading square around [child].
  const TileLeading({super.key, required this.child});

  /// The icon or picture to center.
  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tileLeadingSizePixels,
    child: Center(child: child),
  );
}
