import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'iron_sword_picture.dart';

/// The murderer's iron sword swinging around its handle's pommel: the
/// pommel stays planted on the murderer while the blade sweeps through
/// [turns] fractional clockwise turns, measured from pointing up.
class IronSwordSwingPicture extends StatelessWidget {
  /// Creates the iron sword pivoting on its pommel.
  const IronSwordSwingPicture({
    super.key,
    required this.sizePixels,
    required this.turns,
  });

  /// The width and height of the iron sword.
  final double sizePixels;

  /// The iron sword's rotation in fractional clockwise turns.
  final double turns;

  @override
  Widget build(BuildContext context) {
    // The box is twice the sword's size, so that its center — the pivot
    // the blade swings around — is the pommel in the sword's bottom-left
    // corner. An OverflowBox lets the box exceed the murderer's cell
    // while the cell's stack keeps it centered on the murderer.
    return OverflowBox(
      maxWidth: double.infinity,
      maxHeight: double.infinity,
      child: RotationTransition(
        turns: AlwaysStoppedAnimation(turns),
        child: SizedBox(
          width: sizePixels * 2,
          height: sizePixels * 2,
          child: Align(
            alignment: Alignment.topRight,
            child: Transform.rotate(
              angle: ironSwordUprightTurns * 2 * math.pi,
              alignment: Alignment.bottomLeft,
              child: IronSwordPicture(sizePixels: sizePixels),
            ),
          ),
        ),
      ),
    );
  }
}
