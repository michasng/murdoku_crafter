import 'package:material_ui/material_ui.dart';

import 'play_cast_tools.dart';
import 'play_icon_tools.dart';
import 'play_session_controller.dart';

/// Lists the play tools: the cast, the exclusion tool and the eraser, one
/// section each.
class PlayToolPanel extends StatelessWidget {
  /// Creates the panel for [controller], scrolled by [scrollController] if
  /// given.
  const PlayToolPanel({
    super.key,
    required this.controller,
    this.scrollController,
    this.header,
  });

  /// Holds the game's progress and the selected tool.
  final PlaySessionController controller;

  /// Scrolls the list, e.g. one of a draggable sheet.
  final ScrollController? scrollController;

  /// Shown above the tools, if given.
  final Widget? header;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      controller: scrollController,
      children: [
        ?header,
        PlayCastTools(controller: controller),
        const Divider(),
        PlayIconTools(controller: controller),
      ],
    ),
  );
}
