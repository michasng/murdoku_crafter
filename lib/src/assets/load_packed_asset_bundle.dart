import 'package:flutter/services.dart';

import 'asset_archive_codec.dart';
import 'packed_asset_bundle.dart';

const defaultAssetArchiveKey = 'assets/assets.pak';

Future<AssetBundle> loadPackedAssetBundle(
  AssetBundle fallback, {
  String archiveKey = defaultAssetArchiveKey,
  AssetArchiveCodec codec = const AssetArchiveCodec(),
}) async {
  try {
    final data = await fallback.load(archiveKey);
    final bytes = data.buffer.asUint8List(
      data.offsetInBytes,
      data.lengthInBytes,
    );
    final entries = codec.decode(bytes);
    return PackedAssetBundle(entries: entries, fallback: fallback);
  } on Object {
    return fallback;
  }
}
