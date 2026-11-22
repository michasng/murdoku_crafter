import 'package:material_ui/material_ui.dart';

const _correctColor = Color(0xFF2E8B57);
const _ringWidthCellFraction = 0.08;
const _crossSizeCellFraction = 0.9;

/// Highlights a submitted character as correct (green circle) or incorrect
/// (red cross) over a cell of [cellSizePixels].
class VerdictMarker extends StatelessWidget {
  /// Creates the marker of a correct or incorrect placement.
  const VerdictMarker({
    super.key,
    required this.isCorrect,
    required this.cellSizePixels,
  });

  /// Whether the character stands on its cell in the solution.
  final bool isCorrect;

  /// The width and height of the cell.
  final double cellSizePixels;

  @override
  Widget build(BuildContext context) => Semantics(
    label: isCorrect ? 'Richtig' : 'Falsch',
    child: SizedBox.square(
      dimension: cellSizePixels,
      child: isCorrect
          ? DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _correctColor,
                  width: cellSizePixels * _ringWidthCellFraction,
                ),
              ),
            )
          : Icon(
              Icons.close,
              size: cellSizePixels * _crossSizeCellFraction,
              color: Theme.of(context).colorScheme.error,
            ),
    ),
  );
}
