import 'package:material_ui/material_ui.dart';

// Only the bottom sheet passes a scroll controller and header; the menu must use them so the sheet stays draggable.
typedef ResponsiveMenuBuilder = Widget Function(
  BuildContext context,
  ScrollController? scrollController,
  Widget? header,
);
