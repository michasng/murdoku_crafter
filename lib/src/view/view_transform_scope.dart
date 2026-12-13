import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

// Lets content below cancel and pause its own pointer reactions during a transform gesture.
class ViewTransformScope extends InheritedWidget {
  const ViewTransformScope({
    super.key,
    required this.isTransforming,
    required super.child,
  });

  final ValueListenable<bool> isTransforming;

  static ViewTransformScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ViewTransformScope>();

  @override
  bool updateShouldNotify(ViewTransformScope oldWidget) =>
      isTransforming != oldWidget.isTransforming;
}
