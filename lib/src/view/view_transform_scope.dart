import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Exposes whether a view transform gesture is currently moving or scaling
/// the content above [child], so content below it can cancel and pause its
/// own pointer reactions while the gesture lasts.
class ViewTransformScope extends InheritedWidget {
  /// Creates the scope above transformed content.
  const ViewTransformScope({
    super.key,
    required this.isTransforming,
    required super.child,
  });

  /// Whether a view transform gesture is currently running.
  final ValueListenable<bool> isTransforming;

  /// The scope above [context], if any.
  static ViewTransformScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ViewTransformScope>();

  @override
  bool updateShouldNotify(ViewTransformScope oldWidget) =>
      isTransforming != oldWidget.isTransforming;
}
