import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'editor_area_definition_tools.dart';
import 'editor_cast_tools.dart';
import 'editor_icon_tools.dart';
import 'editor_object_type_tools.dart';
import 'puzzle_editor_controller.dart';

/// Lists the editor's tools: the area definitions, object types, cast and
/// eraser, one section each.
class EditorToolPanel extends StatelessWidget {
  /// Creates the panel for [controller], scrolled by [scrollController] if
  /// given.
  const EditorToolPanel({
    super.key,
    required this.controller,
    this.objectOrientation = ObjectType.defaultOrientation,
    this.scrollController,
    this.header,
  });

  /// Holds the puzzle being edited and the selected tool.
  final PuzzleEditorController controller;

  /// The active orientation applied when selecting a multi-cell object tool.
  final CardinalDirection objectOrientation;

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
        EditorAreaDefinitionTools(controller: controller),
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
