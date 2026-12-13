import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/character_grid.dart';
import '../map/index.dart';

const _marginPoints = 42.5;

class PuzzleSheet extends StatelessWidget {
  const PuzzleSheet({super.key, required this.puzzle});

  static const widthPoints = 595.0;

  static const heightPoints = 842.0;

  final Puzzle puzzle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SizedBox(
      width: widthPoints,
      height: heightPoints,
      child: Padding(
        padding: const EdgeInsets.all(_marginPoints),
        child: Column(
          children: [
            Expanded(
              child: Column(
                spacing: 16,
                children: [
                  Text(
                    puzzle.name,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineMedium?.copyWith(
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) => FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.topCenter,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          child: CharacterGrid(puzzle: puzzle),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: MapView(puzzle: puzzle, alignment: Alignment.topCenter),
            ),
          ],
        ),
      ),
    );
  }
}
