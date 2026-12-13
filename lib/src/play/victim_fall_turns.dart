import '../domain/index.dart';
import 'murderer_to_victim_turns.dart';

// A push straight up the token's axis cannot tip an upright token any further
// up in the drawing plane, so it topples sideways instead.
const victimFallUprightPushTurns = 0.25;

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
