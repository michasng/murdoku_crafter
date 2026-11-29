import '../domain/index.dart';
import 'murderer_to_victim_turns.dart';

/// Returns the victim's fall direction as fractional turns clockwise from
/// upright: the victim topples away from the murderer, along the
/// murderer-to-victim axis.
double victimFallTurns({
  required CellPosition murdererCell,
  required CellPosition victimCell,
}) => murdererToVictimTurns(murdererCell: murdererCell, victimCell: victimCell);
