import 'package:material_ui/material_ui.dart';

const _widthPixels = 32.0;
const _heightPixels = 4.0;
const _verticalMarginPixels = 12.0;

/// The small bar at the top of a bottom sheet that hints it can be dragged.
class MapSheetDragHandle extends StatelessWidget {
  /// Creates the drag handle.
  const MapSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) => Center(
    child: Container(
      width: _widthPixels,
      height: _heightPixels,
      margin: const EdgeInsets.symmetric(vertical: _verticalMarginPixels),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.onSurfaceVariant,
        borderRadius: BorderRadius.circular(_heightPixels),
      ),
    ),
  );
}
