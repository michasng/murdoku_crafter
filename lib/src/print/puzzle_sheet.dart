import 'package:material_ui/material_ui.dart';

import '../connected_textures/index.dart';
import '../domain/index.dart';
import '../internal/character_grid.dart';
import '../map/index.dart';

const _marginPoints = 42.5;

/// Shows one puzzle as an A4 portrait page: its name and characters in the
/// top half and its empty map in the bottom half.
class PuzzleSheet extends StatelessWidget {
  /// Creates the page of [puzzle].
  const PuzzleSheet({super.key, required this.puzzle});

  /// The width of an A4 page in PDF points.
  static const widthPoints = 595.0;

  /// The height of an A4 page in PDF points.
  static const heightPoints = 842.0;

  /// The puzzle shown.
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
              child: MapView(
                puzzle: puzzle,
                objectTexture: const ConnectedObjectTexture(),
                alignment: Alignment.topCenter,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
