import 'package:material_ui/material_ui.dart';

import 'view_transform.dart';

/// Holds the current view transform of a [TransformableView] and notifies
/// listeners when it changes.
final class ViewTransformController extends ChangeNotifier {
  /// Creates a controller starting at the [defaultViewTransform].
  ViewTransformController();

  ViewTransform _value = defaultViewTransform;

  /// The current view transform.
  ViewTransform get value => _value;

  set value(ViewTransform value) {
    if (value == _value) return;
    _value = value;
    notifyListeners();
  }
}
