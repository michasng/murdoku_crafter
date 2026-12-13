import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'editor_cast_tools.dart';
import 'editor_icon_tools.dart';
import 'editor_object_type_tools.dart';
import 'editor_room_definition_tools.dart';
import 'puzzle_editor_controller.dart';

class EditorToolPanel extends StatelessWidget {
  const EditorToolPanel({
    super.key,
    required this.controller,
    this.objectOrientation = ObjectType.defaultOrientation,
    this.scrollController,
    this.header,
  });

  final PuzzleEditorController controller;

  final CardinalDirection objectOrientation;

  final ScrollController? scrollController;

  final Widget? header;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      controller: scrollController,
      children: [
        ?header,
        EditorRoomDefinitionTools(controller: controller),
        const Divider(),
        EditorObjectTypeTools(
          controller: controller,
          objectOrientation: objectOrientation,
        ),
        const Divider(),
        EditorCastTools(controller: controller),
        const Divider(),
        EditorIconTools(controller: controller),
      ],
    ),
  );
}
