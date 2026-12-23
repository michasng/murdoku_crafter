import 'package:material_ui/material_ui.dart';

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
                  color: const Color(0xFF2E8B57),
                  width: cellSizePixels * 0.08,
                ),
              ),
            )
          : Icon(
              Icons.close,
              size: cellSizePixels * 0.9,
              color: Theme.of(context).colorScheme.error,
            ),
    ),
  );
}
