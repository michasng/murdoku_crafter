import 'dart:collection';
import 'dart:convert';
import 'dart:io';

import 'sha256_hex.dart';

const serviceWorkerFileName = 'sw.js';
const serviceWorkerAssetManifestPlaceholder = '/*__ASSET_MANIFEST__*/';
const serviceWorkerCacheVersionPlaceholder = '/*__CACHE_VERSION__*/';

const excludedServiceWorkerAssets = {
  serviceWorkerFileName,
  '404.html',
  'flutter_service_worker.js',
};

final class ServiceWorkerManifestResult {
  const ServiceWorkerManifestResult({
    required this.serviceWorkerFile,
    required this.assetHashes,
    required this.cacheVersion,
  });

  final File serviceWorkerFile;

  final Map<String, String> assetHashes;

  final String cacheVersion;
}

ServiceWorkerManifestResult generateServiceWorkerManifest(
  Directory buildDirectory, {
  Set<String> excludedAssets = excludedServiceWorkerAssets,
}) {
  final serviceWorkerFile = File(
    '${buildDirectory.path}/$serviceWorkerFileName',
  );
  if (!serviceWorkerFile.existsSync()) {
    throw StateError(
      'Service worker file not found: "${serviceWorkerFile.path}".',
    );
  }

  final template = serviceWorkerFile.readAsStringSync();
  if (!template.contains(serviceWorkerAssetManifestPlaceholder) ||
      !template.contains(serviceWorkerCacheVersionPlaceholder)) {
    throw FormatException(
      'Service worker template "${serviceWorkerFile.path}" must contain '
      '$serviceWorkerAssetManifestPlaceholder and '
      '$serviceWorkerCacheVersionPlaceholder.',
    );
  }

  final normalizedRoot = _normalizeSlashes(buildDirectory.path);
  final sortedHashes = SplayTreeMap<String, String>();

  for (final entity in buildDirectory.listSync(recursive: true)) {
    if (entity is! File) {
      continue;
    }
    final normalizedPath = _normalizeSlashes(entity.path);
    final relativePath = normalizedPath.substring(normalizedRoot.length + 1);
    if (_shouldExclude(relativePath, excludedAssets)) {
      continue;
    }
    sortedHashes[relativePath] = sha256Hex(entity.readAsBytesSync());
  }

  final assetHashes = Map<String, String>.unmodifiable(sortedHashes);
  final manifestJson = jsonEncode(assetHashes);
  final cacheVersion = sha256Hex(utf8.encode(manifestJson));

  final updatedSource = template
      .replaceFirst(serviceWorkerAssetManifestPlaceholder, manifestJson)
      .replaceFirst(
        serviceWorkerCacheVersionPlaceholder,
        jsonEncode(cacheVersion),
      );
  serviceWorkerFile.writeAsStringSync(updatedSource);

  return ServiceWorkerManifestResult(
    serviceWorkerFile: serviceWorkerFile,
    assetHashes: assetHashes,
    cacheVersion: cacheVersion,
  );
}

bool _shouldExclude(String relativePath, Set<String> excludedAssets) {
  if (excludedAssets.contains(relativePath)) {
    return true;
  }
  return relativePath.split('/').any((segment) => segment.startsWith('.'));
}

String _normalizeSlashes(String path) => path.replaceAll('\\', '/');
