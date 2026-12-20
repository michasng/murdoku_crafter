import 'app_update_source.dart';

class NoOpAppUpdateSource implements AppUpdateSource {
  const NoOpAppUpdateSource();

  @override
  bool get updateAvailable => false;

  @override
  void Function() subscribe(void Function() onUpdateAvailable) => _noOp;

  @override
  void applyUpdate() {}
}

void _noOp() {}
