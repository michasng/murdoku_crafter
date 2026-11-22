import 'package:material_ui/material_ui.dart';

import 'play_session_controller.dart';
import 'play_tool_panel.dart';
import 'submission_board.dart';

const _wideLayoutMinimumWidthPixels = 600.0;
const _sidePanelWidthPixels = 320.0;
const _submitButtonPaddingPixels = 8.0;
const _sheetInitialSizeFraction = 0.35;
const _sheetMinimumSizeFraction = 0.12;
const _sheetMaximumSizeFraction = 0.85;
const _dragHandleWidthPixels = 32.0;
const _dragHandleHeightPixels = 4.0;
const _dragHandleMarginPixels = 12.0;
const _sheetElevation = 4.0;
const _sheetCornerRadiusPixels = 16.0;
const _toolPanelPadding = EdgeInsets.all(8);
const _sheetToolPanelPadding = EdgeInsets.symmetric(horizontal: 8);

/// Plays a puzzle: characters with their clues beside the map in wide
/// windows, or in a draggable bottom sheet below the breakpoint; the map
/// can be submitted once every character is placed.
class PlayScreen extends StatelessWidget {
  /// Creates the screen backed by [controller].
  const PlayScreen({super.key, required this.controller});

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  Widget _buildMap(BuildContext context) => SubmissionBoard(
    controller: controller,
    onLeave: () => Navigator.of(context).pop(),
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
        child: Padding(
          padding: _sheetToolPanelPadding,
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
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(controller.puzzle.name),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: _submitButtonPaddingPixels),
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => FilledButton(
              onPressed: controller.canSubmit ? controller.submit : null,
              child: const Text('Einreichen'),
            ),
          ),
        ),
      ],
    ),
    body: LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _wideLayoutMinimumWidthPixels) {
          return Row(
            crossAxisAlignment: .stretch,
            children: [
              SizedBox(
                width: _sidePanelWidthPixels,
                child: Card(
                  child: Padding(
                    padding: _toolPanelPadding,
                    child: PlayToolPanel(controller: controller),
                  ),
                ),
              ),
              Expanded(child: _buildMap(context)),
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
              child: _buildMap(context),
            ),
            _buildBottomSheet(),
          ],
        );
      },
    ),
  );
}
