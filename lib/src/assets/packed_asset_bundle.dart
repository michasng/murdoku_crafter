import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'packed_asset_directories.dart';

final class PackedAssetBundle extends CachingAssetBundle {
  PackedAssetBundle({
    required Map<String, Uint8List> entries,
    required this._fallback,
  }) : _entries = Map.unmodifiable(entries);

  final Map<String, Uint8List> _entries;

  final AssetBundle _fallback;

  @override
  Future<ByteData> load(String key) async {
    final bytes = _findPackedBytes(key);
    if (bytes == null) {
      return await _fallback.load(key);
    }
    final exactBytes =
        bytes.offsetInBytes == 0 &&
            bytes.lengthInBytes == bytes.buffer.lengthInBytes
        ? bytes
        : Uint8List.fromList(bytes);
    return ByteData.sublistView(exactBytes);
  }

  @override
  Future<ui.ImmutableBuffer> loadBuffer(String key) async {
    final bytes = _findPackedBytes(key);
    if (bytes == null) {
      return await _fallback.loadBuffer(key);
    }
    return await ui.ImmutableBuffer.fromUint8List(bytes);
  }

  // The asset manifest lists non-ASCII names percent-encoded, while the archive stores them as-is.
  Uint8List? _findPackedBytes(String key) {
    final exactBytes = _entries[key];
    if (exactBytes != null) {
      return exactBytes;
    }
    final decodedKey = _decodeKey(key);
    final decodedBytes = _entries[decodedKey];
    if (decodedBytes != null) {
      return decodedBytes;
    }
    if (_isPackedKey(decodedKey)) {
      throw FlutterError('Asset "$key" is missing from the packed archive.');
    }
    return null;
  }

  String _decodeKey(String key) {
    try {
      return Uri.decodeFull(key);
    } on ArgumentError {
      return key;
    }
  }

  bool _isPackedKey(String key) => packedAssetDirectories.any(
    (directory) => key.startsWith('assets/$directory/'),
  );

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
