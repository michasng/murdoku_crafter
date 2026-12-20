import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'iron_sword_picture.dart';

const ironSwordHandHorizontalInsetCellFraction = 1 / 8;
const ironSwordHandVerticalLiftCellFraction = 1 / 16;

enum IronSwordHand {
  left(
    cellXFraction: ironSwordHandHorizontalInsetCellFraction,
    cellYFraction: -ironSwordHandVerticalLiftCellFraction,
  ),
  right(
    cellXFraction: 1 - ironSwordHandHorizontalInsetCellFraction,
    cellYFraction: -ironSwordHandVerticalLiftCellFraction,
  );

  const IronSwordHand({
    required this.cellXFraction,
    required this.cellYFraction,
  });

  final double cellXFraction;

  final double cellYFraction;
}

const _cellCenterFraction = 0.5;

class IronSwordSwingPicture extends StatelessWidget {
  const IronSwordSwingPicture({
    super.key,
    required this.sizePixels,
    required this.turns,
    required this.hand,
  });

  final double sizePixels;

  final double turns;

  final IronSwordHand hand;

  @override
  Widget build(BuildContext context) {
    final pivotOffset = Offset(
      (hand.cellXFraction - _cellCenterFraction) * sizePixels,
      (hand.cellYFraction - _cellCenterFraction) * sizePixels,
    );
    // The container is twice the sword's size so its center — the pivot
    // the blade swings around — sits at the pommel in the sword's
    // bottom-left corner. Allowing it to overflow the murderer's cell and
    // shifting the pivot from cell center to the hand keeps the blade
    // unclipped as it swings.
    Widget uprightSword = SizedBox(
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
    );
    if (hand == IronSwordHand.left) {
      uprightSword = Transform.flip(flipX: true, child: uprightSword);
    }
    return Transform.translate(
      offset: pivotOffset,
      child: OverflowBox(
        maxWidth: double.infinity,
        maxHeight: double.infinity,
        child: RotationTransition(
          turns: AlwaysStoppedAnimation(turns),
          child: uprightSword,
        ),
      ),
    );
  }
}
