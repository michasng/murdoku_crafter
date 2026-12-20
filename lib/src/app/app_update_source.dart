abstract interface class AppUpdateSource {
  bool get updateAvailable;

  void Function() subscribe(void Function() onUpdateAvailable);

  void applyUpdate();
}
