import 'dart:collection';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const serviceWorkerFileName = 'sw.js';
const serviceWorkerAssetManifestPlaceholder = '/*__ASSET_MANIFEST__*/';
const serviceWorkerCacheVersionPlaceholder = '/*__CACHE_VERSION__*/';

const excludedServiceWorkerAssets = {
  serviceWorkerFileName,
  '404.html',
  'flutter_service_worker.js',
};

const _sha256BlockBytes = 64;
const _sha256LengthFieldBytes = 8;
const _sha256PaddingThresholdBytes = 56;
const _sha256WordCount = 64;
const _uint32Mask = 0xFFFFFFFF;
const _bitsPerByte = 8;
const _hexRadix = 16;
const _hexWordWidth = 8;

const _sha256InitialHash = [
  0x6a09e667,
  0xbb67ae85,
  0x3c6ef372,
  0xa54ff53a,
  0x510e527f,
  0x9b05688c,
  0x1f83d9ab,
  0x5be0cd19,
];

const _sha256RoundConstants = [
  0x428a2f98,
  0x71374491,
  0xb5c0fbcf,
  0xe9b5dba5,
  0x3956c25b,
  0x59f111f1,
  0x923f82a4,
  0xab1c5ed5,
  0xd807aa98,
  0x12835b01,
  0x243185be,
  0x550c7dc3,
  0x72be5d74,
  0x80deb1fe,
  0x9bdc06a7,
  0xc19bf174,
  0xe49b69c1,
  0xefbe4786,
  0x0fc19dc6,
  0x240ca1cc,
  0x2de92c6f,
  0x4a7484aa,
  0x5cb0a9dc,
  0x76f988da,
  0x983e5152,
  0xa831c66d,
  0xb00327c8,
  0xbf597fc7,
  0xc6e00bf3,
  0xd5a79147,
  0x06ca6351,
  0x14292967,
  0x27b70a85,
  0x2e1b2138,
  0x4d2c6dfc,
  0x53380d13,
  0x650a7354,
  0x766a0abb,
  0x81c2c92e,
  0x92722c85,
  0xa2bfe8a1,
  0xa81a664b,
  0xc24b8b70,
  0xc76c51a3,
  0xd192e819,
  0xd6990624,
  0xf40e3585,
  0x106aa070,
  0x19a4c116,
  0x1e376c08,
  0x2748774c,
  0x34b0bcb5,
  0x391c0cb3,
  0x4ed8aa4a,
  0x5b9cca4f,
  0x682e6ff3,
  0x748f82ee,
  0x78a5636f,
  0x84c87814,
  0x8cc70208,
  0x90befffa,
  0xa4506ceb,
  0xbef9a3f7,
  0xc67178f2,
];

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
    sortedHashes[relativePath] = _sha256Hex(entity.readAsBytesSync());
  }

  final assetHashes = Map<String, String>.unmodifiable(sortedHashes);
  final manifestJson = jsonEncode(assetHashes);
  final cacheVersion = _sha256Hex(utf8.encode(manifestJson));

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

String _sha256Hex(List<int> input) {
  final byteLength = input.length;
  final bitLength = byteLength * _bitsPerByte;
  final remainder = byteLength % _sha256BlockBytes;
  final zeroPadBytes = remainder < _sha256PaddingThresholdBytes
      ? _sha256PaddingThresholdBytes - remainder - 1
      : _sha256BlockBytes + _sha256PaddingThresholdBytes - remainder - 1;
  final paddedLength =
      byteLength + 1 + zeroPadBytes + _sha256LengthFieldBytes;

  final padded = Uint8List(paddedLength);
  padded.setAll(0, input);
  padded[byteLength] = 0x80;

  final lengthData = ByteData.sublistView(padded);
  final highBits = bitLength ~/ 0x100000000;
  final lowBits = bitLength & _uint32Mask;
  lengthData.setUint32(paddedLength - _sha256LengthFieldBytes, highBits);
  lengthData.setUint32(paddedLength - 4, lowBits);

  final hash = List<int>.of(_sha256InitialHash);
  final schedule = Uint32List(_sha256WordCount);

  for (var offset = 0; offset < paddedLength; offset += _sha256BlockBytes) {
    for (var i = 0; i < 16; i++) {
      schedule[i] = lengthData.getUint32(offset + i * 4);
    }
    for (var i = 16; i < _sha256WordCount; i++) {
      final s0 =
          _rotr(schedule[i - 15], 7) ^
          _rotr(schedule[i - 15], 18) ^
          (schedule[i - 15] >>> 3);
      final s1 =
          _rotr(schedule[i - 2], 17) ^
          _rotr(schedule[i - 2], 19) ^
          (schedule[i - 2] >>> 10);
      schedule[i] =
          (schedule[i - 16] + s0 + schedule[i - 7] + s1) & _uint32Mask;
    }

    var a = hash[0];
    var b = hash[1];
    var c = hash[2];
    var d = hash[3];
    var e = hash[4];
    var f = hash[5];
    var g = hash[6];
    var h = hash[7];

    for (var i = 0; i < _sha256WordCount; i++) {
      final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
      final ch = (e & f) ^ ((~e & _uint32Mask) & g);
      final temp1 =
          (h + s1 + ch + _sha256RoundConstants[i] + schedule[i]) & _uint32Mask;
      final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final temp2 = (s0 + maj) & _uint32Mask;

      h = g;
      g = f;
      f = e;
      e = (d + temp1) & _uint32Mask;
      d = c;
      c = b;
      b = a;
      a = (temp1 + temp2) & _uint32Mask;
    }

    hash[0] = (hash[0] + a) & _uint32Mask;
    hash[1] = (hash[1] + b) & _uint32Mask;
    hash[2] = (hash[2] + c) & _uint32Mask;
    hash[3] = (hash[3] + d) & _uint32Mask;
    hash[4] = (hash[4] + e) & _uint32Mask;
    hash[5] = (hash[5] + f) & _uint32Mask;
    hash[6] = (hash[6] + g) & _uint32Mask;
    hash[7] = (hash[7] + h) & _uint32Mask;
  }

  final buffer = StringBuffer();
  for (final word in hash) {
    buffer.write(word.toRadixString(_hexRadix).padLeft(_hexWordWidth, '0'));
  }
  return buffer.toString();
}

int _rotr(int value, int shift) =>
    ((value >>> shift) | (value << (32 - shift))) & _uint32Mask;
