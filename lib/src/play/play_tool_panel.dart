import 'package:material_ui/material_ui.dart';

import 'play_cast_tools.dart';
import 'play_icon_tools.dart';
import 'play_session_controller.dart';

const _descriptionPadding = EdgeInsets.all(16);

class PlayToolPanel extends StatelessWidget {
  const PlayToolPanel({
    super.key,
    required this.controller,
    this.scrollController,
    this.header,
  });

  final PlaySessionController controller;

  final ScrollController? scrollController;

  final Widget? header;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      controller: scrollController,
      children: [
        ?header,
        if (controller.puzzle.description.trim().isNotEmpty) ...[
          Padding(
            padding: _descriptionPadding,
            child: Text(controller.puzzle.description),
          ),
          const Divider(),
        ],
        PlayCastTools(controller: controller),
        const Divider(),
        PlayIconTools(controller: controller),
      ],
    ),
  );
}
