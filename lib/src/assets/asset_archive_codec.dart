import 'dart:convert';
import 'dart:typed_data';

final class AssetArchiveCodec {
  const AssetArchiveCodec();

  static const _magicBytes = [0x4D, 0x50, 0x41, 0x4B];
  static const _formatVersion = 1;
  static const _uint32ByteLength = 4;
  static const _headerByteLength = 9;

  Uint8List encode(Map<String, Uint8List> entries) {
    final sortedKeys = entries.keys.toList()..sort();
    final encodedEntries = [
      for (final key in sortedKeys)
        (utf8.encode(key), entries[key] ?? Uint8List(0)),
    ];

    var totalBytes = _headerByteLength;
    for (final (keyBytes, payload) in encodedEntries) {
      totalBytes +=
          _uint32ByteLength +
          keyBytes.length +
          _uint32ByteLength +
          payload.length;
    }

    final output = Uint8List(totalBytes);
    final view = ByteData.sublistView(output);
    var offset = 0;

    for (final byte in _magicBytes) {
      output[offset++] = byte;
    }
    output[offset++] = _formatVersion;
    view.setUint32(offset, encodedEntries.length);
    offset += _uint32ByteLength;

    for (final (keyBytes, payload) in encodedEntries) {
      view.setUint32(offset, keyBytes.length);
      offset += _uint32ByteLength;
      output.setRange(offset, offset + keyBytes.length, keyBytes);
      offset += keyBytes.length;

      view.setUint32(offset, payload.length);
      offset += _uint32ByteLength;
      output.setRange(offset, offset + payload.length, payload);
      offset += payload.length;
    }

    return output;
  }

  Map<String, Uint8List> decode(Uint8List bytes) {
    if (bytes.length < _headerByteLength) {
      throw const FormatException('Asset archive is too short.');
    }

    for (var i = 0; i < _magicBytes.length; i++) {
      if (bytes[i] != _magicBytes[i]) {
        throw const FormatException('Asset archive has invalid magic header.');
      }
    }

    final version = bytes[_magicBytes.length];
    if (version != _formatVersion) {
      throw FormatException('Unsupported asset archive version: $version.');
    }

    final view = ByteData.sublistView(bytes);
    var offset = _magicBytes.length + 1;
    final entryCount = view.getUint32(offset);
    offset += _uint32ByteLength;

    final entries = <String, Uint8List>{};
    for (var i = 0; i < entryCount; i++) {
      final keyLength = _readUint32(view, offset, bytes.length);
      offset += _uint32ByteLength;
      _requireRemaining(bytes.length, offset, keyLength);
      final key = utf8.decode(
        Uint8List.sublistView(bytes, offset, offset + keyLength),
      );
      offset += keyLength;

      if (entries.containsKey(key)) {
        throw FormatException('Asset archive contains duplicate key: $key.');
      }

      final payloadLength = _readUint32(view, offset, bytes.length);
      offset += _uint32ByteLength;
      _requireRemaining(bytes.length, offset, payloadLength);
      // Give each entry its own backing storage so callers reading an entry's
      // full buffer do not observe bytes from neighboring archive entries.
      entries[key] = bytes.sublist(offset, offset + payloadLength);
      offset += payloadLength;
    }

    if (offset != bytes.length) {
      throw const FormatException(
        'Asset archive contains unexpected trailing bytes.',
      );
    }

    return entries;
  }

  static int _readUint32(ByteData view, int offset, int totalLength) {
    _requireRemaining(totalLength, offset, _uint32ByteLength);
    return view.getUint32(offset);
  }

  static void _requireRemaining(int totalLength, int offset, int needed) {
    if (needed < 0 || offset > totalLength - needed) {
      throw const FormatException('Asset archive is truncated.');
    }
  }
}
