import 'package:material_ui/material_ui.dart';

class MenuCardDragHandle extends StatelessWidget {
  const MenuCardDragHandle({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) => ReorderableDragStartListener(
    index: index,
    child: const Tooltip(
      message: 'Verschieben',
      child: Icon(Icons.drag_handle),
    ),
  );
}
