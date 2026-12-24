import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../grid/index.dart';
import '../theme/index.dart';
import 'assemble_batch_print_pages.dart';

class PrintPageView extends StatelessWidget {
  const PrintPageView({
    super.key,
    required this.page,
    required this.activeTheme,
    required this.roomTextures,
    this.elevation = 0,
  });

  final PrintPage page;

  final ThemeData activeTheme;

  final Map<RoomTexture, ui.Image> roomTextures;

  final double elevation;

  @override
  Widget build(BuildContext context) {
    final colorScheme = page.colorScheme;
    final theme = colorScheme == null ? activeTheme : buildTheme(colorScheme);
    return Theme(
      data: theme,
      child: RoomTextureScope(
        images: roomTextures,
        child: Material(
          elevation: elevation,
          color: theme.scaffoldBackgroundColor,
          child: page.sheet,
        ),
      ),
    );
  }
}
