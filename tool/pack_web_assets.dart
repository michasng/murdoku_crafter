import 'dart:io';
import 'dart:typed_data';

import 'package:murdoku_crafter/src/assets/asset_archive_codec.dart';
import 'package:murdoku_crafter/src/assets/packed_asset_directories.dart';

const _webAssetsRelativePath = 'assets/assets';
const _archiveFileName = 'assets.pak';
const _assetKeyPrefix = 'assets';

final class PackWebAssetsResult {
  const PackWebAssetsResult({
    required this.archiveFile,
    required this.entryCount,
    required this.archiveByteLength,
  });

  final File archiveFile;

  final int entryCount;

  final int archiveByteLength;
}

PackWebAssetsResult packWebAssets(
  Directory buildDirectory, {
  List<String> directories = packedAssetDirectories,
  AssetArchiveCodec codec = const AssetArchiveCodec(),
}) {
  final assetsRoot = Directory(
    '${buildDirectory.path}/$_webAssetsRelativePath',
  );
  final entries = <String, Uint8List>{};
  final directoriesToClean = <Directory>[];

  for (final directoryName in directories) {
    final targetDirectory = Directory('${assetsRoot.path}/$directoryName');
    if (!targetDirectory.existsSync()) {
      continue;
    }
    directoriesToClean.add(targetDirectory);
    final normalizedTargetRoot = _normalizeSlashes(targetDirectory.path);
    for (final entity in targetDirectory.listSync(recursive: true)) {
      if (entity is! File) {
        continue;
      }
      final normalizedFilePath = _normalizeSlashes(entity.path);
      final relativePath = normalizedFilePath.substring(
        normalizedTargetRoot.length + 1,
      );
      // Flutter writes non-ASCII asset files percent-encoded, but the app requests them by their raw names.
      final assetKey = Uri.decodeFull(
        '$_assetKeyPrefix/$directoryName/$relativePath',
      );
      entries[assetKey] = entity.readAsBytesSync();
    }
  }

  final encoded = codec.encode(entries);
  final archiveFile = File('${assetsRoot.path}/$_archiveFileName');
  archiveFile.parent.createSync(recursive: true);
  archiveFile.writeAsBytesSync(encoded);

  for (final directory in directoriesToClean) {
    directory.deleteSync(recursive: true);
  }

  return PackWebAssetsResult(
    archiveFile: archiveFile,
    entryCount: entries.length,
    archiveByteLength: encoded.length,
  );
}

String _normalizeSlashes(String path) => path.replaceAll('\\', '/');
