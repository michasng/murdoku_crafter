import 'package:flutter/foundation.dart';

import 'app_update_source.dart';

class AppUpdateController extends ChangeNotifier {
  AppUpdateController({required AppUpdateSource source})
    : _source = source,
      _updateAvailable = source.updateAvailable {
    _unsubscribe = _source.subscribe(_handleUpdateAvailable);
  }

  final AppUpdateSource _source;
  bool _updateAvailable;
  bool _dismissed = false;
  void Function()? _unsubscribe;

  bool get updateAvailable => _updateAvailable;

  bool get dismissed => _dismissed;

  bool get bannerVisible => _updateAvailable && !_dismissed;

  void dismiss() {
    if (_dismissed) {
      return;
    }
    _dismissed = true;
    notifyListeners();
  }

  void applyUpdate() {
    if (!_updateAvailable) {
      return;
    }
    _source.applyUpdate();
  }

  void _handleUpdateAvailable() {
    if (_updateAvailable) {
      return;
    }
    _updateAvailable = true;
    notifyListeners();
  }

  @override
  void dispose() {
    _unsubscribe?.call();
    _unsubscribe = null;
    super.dispose();
  }
}
