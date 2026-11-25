import 'package:material_ui/material_ui.dart';

/// Builds a menu for `ResponsiveMapLayout`; [scrollController] and [header]
/// are only given in the bottom sheet and must be used by the menu's
/// scrollable and shown at its top, so the sheet can be dragged.
typedef ResponsiveMenuBuilder = Widget Function(
  BuildContext context,
  ScrollController? scrollController,
  Widget? header,
);
