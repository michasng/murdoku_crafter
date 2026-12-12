// Extracts 16x16 top and front source textures from a 64x64 chest sprite sheet.
// Run from the repository root, e.g.:
//
// dart run tool/generate_chest_textures.dart \
//   --sheet=normal.png \
//   --out-top=chest_top.png \
//   --out-front=chest_front.png

import 'dart:io';

import 'package:image/image.dart' as img;

import 'extract_chest_textures.dart';
import 'parse_chest_texture_arguments.dart';

const _objectsSourceDirectory = 'asset_sources/objects';
const _errorExitCode = 1;

const _usage =
    'usage: dart run tool/generate_chest_textures.dart '
    '--sheet=<file> --size=<single|large> [--side=<left|right>] '
    '--out-top=<file> --out-front=<file>';

/// Entry point for extracting top and front textures from a chest sprite sheet.
void main(List<String> arguments) {
  final ChestTextureRequest request;
  try {
    request = parseChestTextureArguments(arguments);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    stderr.writeln(_usage);
    exit(_errorExitCode);
  }

  final sheet = _loadSpriteSheet(request.sheetFileName);

  final ChestTextures textures;
  try {
    textures = extractChestTextures(
      sheet,
      size: request.size,
      side: request.side,
    );
  } on ArgumentError catch (error) {
    stderr.writeln('Error: ${error.message}');
    exit(_errorExitCode);
  }

  _writeTexture(request.outputTopFileName, textures.top);
  _writeTexture(request.outputFrontFileName, textures.front);
}

img.Image _loadSpriteSheet(String fileName) {
  final path = '$_objectsSourceDirectory/$fileName';
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Error: sprite sheet not found: "$path".');
    exit(_errorExitCode);
  }

  final decoded = img.decodeNamedImage(path, file.readAsBytesSync());
  if (decoded == null) {
    stderr.writeln('Error: failed to decode sprite sheet "$path".');
    exit(_errorExitCode);
  }
  return decoded;
}

void _writeTexture(String fileName, img.Image texture) {
  final path = '$_objectsSourceDirectory/$fileName';
  final encodedBytes = img.encodeNamedImage(path, texture);
  if (encodedBytes == null) {
    stderr.writeln('Error: failed to encode output image "$path".');
    exit(_errorExitCode);
  }

  final outputFile = File(path);
  outputFile.parent.createSync(recursive: true);
  outputFile.writeAsBytesSync(encodedBytes);
  stdout.writeln('Generated $path');
}
