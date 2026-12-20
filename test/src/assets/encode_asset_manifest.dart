import 'package:flutter/services.dart';

Uint8List encodeAssetManifest(Iterable<String> assetKeys) {
  final encoded = const StandardMessageCodec().encodeMessage(<Object?, Object?>{
    for (final key in assetKeys)
      key: <Object?>[
        <Object?, Object?>{'asset': key},
      ],
  });
  return encoded == null
      ? Uint8List(0)
      : encoded.buffer.asUint8List(
          encoded.offsetInBytes,
          encoded.lengthInBytes,
        );
}
