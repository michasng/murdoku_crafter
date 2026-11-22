import 'package:material_ui/material_ui.dart';

import '../map/index.dart';
import 'play_session_controller.dart';
import 'play_tool_panel.dart';

const _wideLayoutMinimumWidthPixels = 600.0;
const _sidePanelWidthPixels = 320.0;
const _mapPaddingPixels = 16.0;
const _sheetInitialSizeFraction = 0.35;
const _sheetMinimumSizeFraction = 0.12;
const _sheetMaximumSizeFraction = 0.85;
const _dragHandleWidthPixels = 32.0;
const _dragHandleHeightPixels = 4.0;
const _dragHandleMarginPixels = 12.0;
const _sheetElevation = 4.0;
const _sheetCornerRadiusPixels = 16.0;

/// Plays a puzzle: characters with their clues beside the map in wide
/// windows, or in a draggable bottom sheet below the breakpoint.
class PlayScreen extends StatelessWidget {
  /// Creates the screen backed by [controller].
  const PlayScreen({super.key, required this.controller});

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  Widget _buildMap() => Padding(
    padding: const EdgeInsets.all(_mapPaddingPixels),
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MapView(
        puzzle: controller.puzzle,
        placements: controller.placements,
        candidateMarks: controller.candidateMarks,
        blockedCells: controller.blockedCells,
        exclusionMarks: controller.exclusionMarks,
        onCellTapped: controller.tapCell,
        onCellHeld: controller.holdCell,
      ),
    ),
  );

  Widget _buildBottomSheet() => DraggableScrollableSheet(
    initialChildSize: _sheetInitialSizeFraction,
    minChildSize: _sheetMinimumSizeFraction,
    maxChildSize: _sheetMaximumSizeFraction,
    builder: (context, scrollController) {
      final colorScheme = Theme.of(context).colorScheme;
      return Material(
        color: colorScheme.surfaceContainerLow,
        elevation: _sheetElevation,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(_sheetCornerRadiusPixels),
        ),
        child: PlayToolPanel(
          controller: controller,
          scrollController: scrollController,
          header: Center(
            child: Container(
              width: _dragHandleWidthPixels,
              height: _dragHandleHeightPixels,
              margin: const EdgeInsets.symmetric(
                vertical: _dragHandleMarginPixels,
              ),
              decoration: BoxDecoration(
                color: colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(_dragHandleHeightPixels),
              ),
            ),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(controller.puzzle.name)),
    body: LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _wideLayoutMinimumWidthPixels) {
          return Row(
            crossAxisAlignment: .stretch,
            children: [
              SizedBox(
                width: _sidePanelWidthPixels,
                child: PlayToolPanel(controller: controller),
              ),
              Expanded(child: _buildMap()),
            ],
          );
        }
        return Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              right: 0,
              height: constraints.maxHeight * (1 - _sheetInitialSizeFraction),
              child: _buildMap(),
            ),
            _buildBottomSheet(),
          ],
        );
      },
    ),
  );
}
