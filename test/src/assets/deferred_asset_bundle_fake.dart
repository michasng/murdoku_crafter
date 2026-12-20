import 'dart:async';

import 'package:flutter/services.dart';

final class DeferredAssetBundleFake extends CachingAssetBundle {
  final Map<String, Completer<ByteData>> _pendingByKey = {};

  List<String> get requestedKeys => _pendingByKey.keys.toList();

  @override
  Future<ByteData> load(String key) {
    final completer = Completer<ByteData>();
    _pendingByKey[key] = completer;
    return completer.future;
  }

  void completeAll(Map<String, Uint8List> bytesByKey) {
    for (final entry in _pendingByKey.entries) {
      final bytes = bytesByKey[entry.key];
      entry.value.complete(
        bytes == null ? ByteData(0) : ByteData.sublistView(bytes),
      );
    }
  }
}
