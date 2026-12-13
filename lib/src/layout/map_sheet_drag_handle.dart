import 'package:material_ui/material_ui.dart';

const _widthPixels = 32.0;
const _heightPixels = 4.0;
const _verticalMarginPixels = 12.0;

class MapSheetDragHandle extends StatelessWidget {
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
