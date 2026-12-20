import 'dart:ui' as ui;

import 'package:flutter/services.dart';

final class PackedAssetBundle extends CachingAssetBundle {
  PackedAssetBundle({
    required Map<String, Uint8List> entries,
    required this._fallback,
  }) : _entries = Map.unmodifiable(entries);

  final Map<String, Uint8List> _entries;

  final AssetBundle _fallback;

  @override
  Future<ByteData> load(String key) {
    final bytes = _entries[key];
    if (bytes == null) {
      return _fallback.load(key);
    }
    final exactBytes =
        bytes.offsetInBytes == 0 &&
            bytes.lengthInBytes == bytes.buffer.lengthInBytes
        ? bytes
        : Uint8List.fromList(bytes);
    return Future.value(ByteData.sublistView(exactBytes));
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) {
    final bytes = _entries[key];
    if (bytes == null) {
      return _fallback.loadBuffer(key);
    }
    return ui.ImmutableBuffer.fromUint8List(bytes);
  }

  @override
  void evict(String key) {
    super.evict(key);
    _fallback.evict(key);
  }

  @override
  void clear() {
    super.clear();
    _fallback.clear();
  }
}
