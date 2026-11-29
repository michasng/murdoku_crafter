import 'package:material_ui/material_ui.dart';

import '../layout/index.dart';
import '../view/index.dart';
import 'play_session_controller.dart';
import 'play_tool_panel.dart';
import 'submission_board.dart';

const _submitButtonPaddingPixels = 8.0;

/// Plays a puzzle: characters with their clues beside the map in wide
/// windows, or in a draggable bottom sheet below the breakpoint; the map
/// can be panned and zoomed and be submitted once every character is
/// placed.
class PlayScreen extends StatefulWidget {
  /// Creates the screen backed by [controller].
  const PlayScreen({super.key, required this.controller});

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  final _viewTransformController = ViewTransformController();

  @override
  void dispose() {
    _viewTransformController.dispose();
    super.dispose();
  }

  Widget _buildMap(BuildContext context) => SubmissionBoard(
    controller: widget.controller,
    viewTransformController: _viewTransformController,
    onLeave: () => Navigator.of(context).pop(),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.controller.puzzle.name),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: _submitButtonPaddingPixels),
          child: ListenableBuilder(
            listenable: widget.controller,
            builder: (context, _) => FilledButton(
              onPressed: widget.controller.canSubmit
                  ? widget.controller.submit
                  : null,
              child: const Text('Einreichen'),
            ),
          ),
        ),
      ],
    ),
    body: ResponsiveMapLayout(
      map: _buildMap(context),
      menuBuilder: (context, scrollController, header) => PlayToolPanel(
        controller: widget.controller,
        scrollController: scrollController,
        header: header,
      ),
    ),
  );
}
