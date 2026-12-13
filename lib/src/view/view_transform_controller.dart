import 'package:material_ui/material_ui.dart';

import 'view_transform.dart';

final class ViewTransformController extends ChangeNotifier {
  ViewTransformController();

  ViewTransform _value = defaultViewTransform;

  ViewTransform get value => _value;

  set value(ViewTransform value) {
    if (value == _value) return;
    _value = value;
    notifyListeners();
  }
}
