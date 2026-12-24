import 'package:material_ui/material_ui.dart';

class GridSheetDragHandle extends StatelessWidget {
  const GridSheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    const heightPixels = 4.0;
    return Center(
      child: Container(
        width: 32,
        height: heightPixels,
        margin: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          borderRadius: BorderRadius.circular(heightPixels),
        ),
      ),
    );
  }
}
