import 'package:material_ui/material_ui.dart';

import 'knife_picture.dart';

/// The murderer's knife swinging around the tip of its handle: the
/// pommel stays planted on the murderer while the blade sweeps through
/// [turns] fractional clockwise turns.
class KnifeSwingPicture extends StatelessWidget {
  /// Creates the knife pivoting on its pommel.
  const KnifeSwingPicture({
    super.key,
    required this.sizePixels,
    required this.turns,
  });

  /// The width and height of the knife.
  final double sizePixels;

  /// The knife's rotation in fractional clockwise turns.
  final double turns;

  @override
  Widget build(BuildContext context) {
    // The box is twice the pommel's height tall, so that its center —
    // the pivot the blade swings around — is the pommel itself. An
    // OverflowBox lets the box exceed the murderer's cell while the
    // cell's stack keeps it centered on the murderer.
    final pivotBoxHeightPixels = sizePixels * 2 * knifePommelHeightFraction;
    return OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: RotationTransition(
        turns: AlwaysStoppedAnimation(turns),
        child: SizedBox(
          width: sizePixels,
          height: pivotBoxHeightPixels,
          child: Align(
            alignment: Alignment.topCenter,
            child: KnifePicture(sizePixels: sizePixels),
          ),
        ),
      ),
    );
  }
}
