import 'package:murdoku_crafter/src/app/index.dart';

class AppUpdateSourceFake implements AppUpdateSource {
  AppUpdateSourceFake({this.updateAvailable = false});

  @override
  bool updateAvailable;
  final Set<void Function()> _listeners = {};
  int applyUpdateCallCount = 0;

  bool get hasSubscribers => _listeners.isNotEmpty;

  @override
  void Function() subscribe(void Function() onUpdateAvailable) {
    _listeners.add(onUpdateAvailable);
    return () => _listeners.remove(onUpdateAvailable);
  }

  @override
  void applyUpdate() {
    applyUpdateCallCount += 1;
  }

  void notifyUpdateAvailable() {
    updateAvailable = true;
    for (final listener in List<void Function()>.of(_listeners)) {
      listener();
    }
  }
}
