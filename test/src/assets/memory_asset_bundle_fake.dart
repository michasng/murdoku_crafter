import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

final class MemoryAssetBundleFake extends CachingAssetBundle {
  MemoryAssetBundleFake(this._assets);

  final Map<String, Uint8List> _assets;

  final List<String> requestedKeys = [];

  @override
  Future<ByteData> load(String key) async {
    requestedKeys.add(key);
    final bytes = _assets[key];
    if (bytes == null) {
      throw FlutterError('Asset not found: $key');
    }
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) async {
    requestedKeys.add(key);
    final bytes = _assets[key];
    if (bytes == null) {
      throw FlutterError('Asset not found: $key');
    }
    return ui.ImmutableBuffer.fromUint8List(bytes);
  }
}
