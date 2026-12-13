import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'iron_sword_picture.dart';

class IronSwordSwingPicture extends StatelessWidget {
  const IronSwordSwingPicture({
    super.key,
    required this.sizePixels,
    required this.turns,
  });

  final double sizePixels;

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
