import '../domain/index.dart';
import 'murderer_to_victim_turns.dart';

/// The clockwise quarter turn the victim buckles into when the murderer's
/// push runs straight up the token's upright axis: the upright token
/// cannot tip any further up in the drawing plane, so it topples sideways
/// in the reveal's established fall direction instead.
const victimFallUprightPushTurns = 0.25;

/// Returns the victim's fall direction as fractional turns clockwise from
/// upright: the victim topples away from the murderer, tipping toward the
/// murderer-to-victim bearing.
double victimFallTurns({
  required CellPosition murdererCell,
  required CellPosition victimCell,
}) {
  final pushesStraightUpright =
      murdererCell.column == victimCell.column &&
      murdererCell.row > victimCell.row;
  return pushesStraightUpright
      ? victimFallUprightPushTurns
      : murdererToVictimTurns(
          murdererCell: murdererCell,
          victimCell: victimCell,
        );
}
