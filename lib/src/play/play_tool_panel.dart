import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/clue_text.dart';
import '../internal/tile_leading.dart';
import '../map/index.dart';
import 'play_session_controller.dart';
import 'tool/index.dart';

/// Lists the play tools: each character with avatar, name and clue, the
/// "X" tool and the eraser.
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

  Widget _buildToolTile({
    required Widget leading,
    required String title,
    Widget? subtitle,
    required PlayTool tool,
  }) => ListTile(
    leading: leading,
    title: Text(title),
    subtitle: subtitle,
    selected: controller.selectedTool == tool,
    onTap: () => controller.selectTool(tool),
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: controller,
    builder: (context, _) => ListView(
      controller: scrollController,
      children: [
        ?header,
        for (final character in controller.puzzle.characters)
          _buildToolTile(
            leading: AvatarPicture(
              avatar: character.avatar,
              sizePixels: tileLeadingSizePixels,
            ),
            title: formatCharacterName(character),
            subtitle: ClueText(
              clue: character.clue,
              owner: character,
              characters: controller.puzzle.characters,
            ),
            tool: PlayCharacterTool(character.id),
          ),
        const Divider(),
        _buildToolTile(
          leading: const TileLeading(child: Icon(Icons.close)),
          title: 'Blockieren',
          tool: const ExclusionTool(),
        ),
        _buildToolTile(
          leading: const TileLeading(child: Icon(Icons.auto_fix_normal)),
          title: 'Radierer',
          tool: const PlayEraserTool(),
        ),
      ],
    ),
  );
}
