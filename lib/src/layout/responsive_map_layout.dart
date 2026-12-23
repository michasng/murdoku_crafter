import 'package:material_ui/material_ui.dart';

import 'map_sheet_drag_handle.dart';
import 'responsive_menu_builder.dart';

class ResponsiveMapLayout extends StatelessWidget {
  const ResponsiveMapLayout({
    super.key,
    required this.map,
    required this.menuBuilder,
  });

  static const _menuWidthPixels = 400.0;

  static const _sheetInitialSizeFraction = 0.35;

  final Widget map;

  final ResponsiveMenuBuilder menuBuilder;

  Widget _buildSideColumn(BuildContext context) => SizedBox(
    width: _menuWidthPixels,
    child: Card(
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: menuBuilder(context, null, null),
      ),
    ),
  );

  Widget _buildBottomSheet() => DraggableScrollableSheet(
    initialChildSize: _sheetInitialSizeFraction,
    minChildSize: 0.12,
    maxChildSize: 0.85,
    builder: (context, scrollController) {
      return Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        elevation: 4,
        clipBehavior: Clip.hardEdge,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: menuBuilder(
            context,
            scrollController,
            const MapSheetDragHandle(),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) {
    const minimumMapWidthPixels = 200.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= _menuWidthPixels + minimumMapWidthPixels) {
          return Row(
            crossAxisAlignment: .stretch,
            children: [
              _buildSideColumn(context),
              Expanded(child: map),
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
              child: map,
            ),
            _buildBottomSheet(),
          ],
        );
      },
    );
  }
}
