import 'package:material_ui/material_ui.dart';

import 'responsive_menu_builder.dart';

const _menuWidthPixels = 400.0;
const _minimumMapWidthPixels = 200.0;
const _sheetInitialSizeFraction = 0.35;
const _sheetMinimumSizeFraction = 0.12;
const _sheetMaximumSizeFraction = 0.85;
const _dragHandleWidthPixels = 32.0;
const _dragHandleHeightPixels = 4.0;
const _dragHandleMarginPixels = 12.0;
const _sheetElevation = 4.0;
const _sheetCornerRadiusPixels = 16.0;
const _menuPadding = EdgeInsets.all(8);
const _sheetMenuPadding = EdgeInsets.symmetric(horizontal: 8);

/// Shows a map with a menu: beside it in a side column on wide windows, or in
/// a draggable bottom sheet below the breakpoint. The menu is clipped to its
/// column or sheet.
class ResponsiveMapLayout extends StatelessWidget {
  /// Creates the layout for [map] and the menu made by [menuBuilder].
  const ResponsiveMapLayout({
    super.key,
    required this.map,
    required this.menuBuilder,
  });

  /// Fills the space not taken by the menu.
  final Widget map;

  /// Builds the menu for the side column or the sheet.
  final ResponsiveMenuBuilder menuBuilder;

  Widget _buildSideColumn(BuildContext context) => SizedBox(
    width: _menuWidthPixels,
    child: Card(
      clipBehavior: Clip.hardEdge,
      child: Padding(
        padding: _menuPadding,
        child: menuBuilder(context, null, null),
      ),
    ),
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
        clipBehavior: Clip.hardEdge,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(_sheetCornerRadiusPixels),
        ),
        child: Padding(
          padding: _sheetMenuPadding,
          child: menuBuilder(
            context,
            scrollController,
            Center(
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
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= _menuWidthPixels + _minimumMapWidthPixels) {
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
