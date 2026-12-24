import 'package:material_ui/material_ui.dart';

import '../layout/index.dart';
import '../theme/index.dart';
import '../view/index.dart';
import 'play_session_controller.dart';
import 'play_tool_panel.dart';
import 'submission_board.dart';

class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.controller});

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

  Widget _buildGrid(BuildContext context) => SubmissionBoard(
    controller: widget.controller,
    viewTransformController: _viewTransformController,
    onLeave: () => Navigator.of(context).pop(),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.controller.puzzle.name,
        style: appBarPuzzleTitleTextStyle,
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 8),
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
    body: ResponsiveGridLayout(
      grid: _buildGrid(context),
      menuBuilder: (context, scrollController, header) => PlayToolPanel(
        controller: widget.controller,
        scrollController: scrollController,
        header: header,
      ),
    ),
  );
}
