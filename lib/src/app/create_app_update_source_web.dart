import 'dart:js_interop';

import 'app_update_source.dart';

@JS('__murdokuUpdate')
external _JsUpdateBridge? get _jsUpdateBridge;

extension type _JsUpdateBridge(JSObject _) implements JSObject {
  external bool get updateAvailable;
  external JSFunction subscribe(JSFunction callback);
  external void applyUpdate();
}

AppUpdateSource createPlatformAppUpdateSource() => const _WebAppUpdateSource();

class _WebAppUpdateSource implements AppUpdateSource {
  const _WebAppUpdateSource();

  @override
  bool get updateAvailable => _jsUpdateBridge?.updateAvailable ?? false;

  @override
  void Function() subscribe(void Function() onUpdateAvailable) {
    final bridge = _jsUpdateBridge;
    if (bridge == null) {
      return _noOp;
    }
    final jsUnsubscribe = bridge.subscribe(onUpdateAvailable.toJS);
    return () {
      jsUnsubscribe.callAsFunction();
    };
  }

  @override
  void applyUpdate() {
    _jsUpdateBridge?.applyUpdate();
  }
}

void _noOp() {}
