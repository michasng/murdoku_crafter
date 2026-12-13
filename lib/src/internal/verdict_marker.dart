import 'package:material_ui/material_ui.dart';

const _correctColor = Color(0xFF2E8B57);
const _ringWidthCellFraction = 0.08;
const _crossSizeCellFraction = 0.9;

class VerdictMarker extends StatelessWidget {
  const VerdictMarker({
    super.key,
    required this.isCorrect,
    required this.cellSizePixels,
  });

  final bool isCorrect;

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
