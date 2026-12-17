import 'package:material_ui/material_ui.dart';

import '../solver/index.dart';
import 'solution_preview_colors.dart';
import 'solution_preview_controller.dart';

const _headerHeightPixels = 64.0;
const _indicatorSizePixels = 20.0;
const _spinnerStrokeWidthPixels = 2.0;
const _horizontalPaddingPixels = 16.0;
const _contentSpacingPixels = 12.0;
const _lineSpacingPixels = 2.0;

class SolutionPreviewStatusHeader extends StatelessWidget {
  const SolutionPreviewStatusHeader({super.key, required this.preview});

  final SolutionPreviewController preview;

  String _uniqueSubtitle(SolverResult result) {
    final assumptions = result.assumptionsRequired
        ? 'Erfordert Annahmen'
        : 'Ohne Annahmen';
    final difficulty = result.difficulty;
    if (difficulty == null) return assumptions;
    return '$assumptions · Schwierigkeit $difficulty';
  }

  (Widget, String, String) _resolveContent(ColorScheme colorScheme) {
    final result = preview.result;
    if (preview.computing) {
      return (
        CircularProgressIndicator(
          strokeWidth: _spinnerStrokeWidthPixels,
          color: colorScheme.primary,
        ),
        'Wird geprüft …',
        'Suche nach Lösungen',
      );
    }
    if (result == null) {
      return (
        Icon(
          Icons.pending_outlined,
          size: _indicatorSizePixels,
          color: colorScheme.onSurfaceVariant,
        ),
        'Wird geprüft …',
        'Suche nach Lösungen',
      );
    }
    return switch (result.status) {
      SolverStatus.unique => (
        const Icon(
          Icons.check_circle_outline_rounded,
          size: _indicatorSizePixels,
          color: SolutionPreviewColors.positive,
        ),
        formatSolverStatus(SolverStatus.unique),
        _uniqueSubtitle(result),
      ),
      SolverStatus.multiple => (
        Icon(
          Icons.alt_route_rounded,
          size: _indicatorSizePixels,
          color: colorScheme.onSurfaceVariant,
        ),
        formatSolverStatus(SolverStatus.multiple),
        'Noch nicht eindeutig',
      ),
      SolverStatus.none => (
        Icon(
          Icons.error_outline_rounded,
          size: _indicatorSizePixels,
          color: colorScheme.error,
        ),
        formatSolverStatus(SolverStatus.none),
        'Widerspruch in den Hinweisen',
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final (indicator, title, subtitle) = _resolveContent(colorScheme);
    return SizedBox(
      height: _headerHeightPixels,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: _horizontalPaddingPixels,
        ),
        child: Row(
          spacing: _contentSpacingPixels,
          children: [
            SizedBox.square(
              dimension: _indicatorSizePixels,
              child: Center(child: indicator),
            ),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: _lineSpacingPixels,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
