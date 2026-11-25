import 'package:material_ui/material_ui.dart';

import 'map_sheet_drag_handle.dart';
import 'responsive_menu_builder.dart';

const _menuWidthPixels = 400.0;
const _minimumMapWidthPixels = 200.0;
const _sheetInitialSizeFraction = 0.35;
const _sheetMinimumSizeFraction = 0.12;
const _sheetMaximumSizeFraction = 0.85;
const _sheetElevation = 4.0;
const _sheetCornerRadiusPixels = 16.0;
const _paddingPixels = 8.0;
const _menuPadding = EdgeInsets.all(_paddingPixels);
const _sheetMenuPadding = EdgeInsets.symmetric(horizontal: _paddingPixels);
const _sideMenuBreakpointPixels = _menuWidthPixels + _minimumMapWidthPixels;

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
      return Material(
        color: Theme.of(context).colorScheme.surfaceContainerLow,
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
            const MapSheetDragHandle(),
          ),
        ),
      );
    },
  );

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      if (constraints.maxWidth >= _sideMenuBreakpointPixels) {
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
