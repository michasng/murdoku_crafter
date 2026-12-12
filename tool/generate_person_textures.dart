// Composes 16x32 front-view person textures from 64x64 Minecraft skins in
// asset_sources/persons/ into assets/persons/.
// Run from the repository root:
//
// dart run tool/generate_person_textures.dart

import 'dart:io';

import 'package:image/image.dart' as img;

import 'build_person_texture.dart';

const _sourceDirectory = 'asset_sources/persons';
const _outputDirectory = 'assets/persons';
const _pngExtension = '.png';
const _errorExitCode = 1;

const _usage = 'usage: dart run tool/generate_person_textures.dart';

/// Entry point for generating all 2D front-view person textures.
void main(List<String> arguments) {
  if (arguments.isNotEmpty) {
    stderr.writeln('Error: unexpected arguments: ${arguments.join(' ')}.');
    stderr.writeln(_usage);
    exit(_errorExitCode);
  }

  final directory = Directory(_sourceDirectory);
  if (!directory.existsSync()) {
    stderr.writeln('Error: source directory not found: "$_sourceDirectory".');
    exit(_errorExitCode);
  }

  final files =
      directory
          .listSync()
          .whereType<File>()
          .where((file) => file.path.toLowerCase().endsWith(_pngExtension))
          .toList()
        ..sort((a, b) => a.path.compareTo(b.path));

  for (final file in files) {
    final fileName = file.uri.pathSegments.last;
    final sheet = _loadSpriteSheet(file);

    final img.Image texture;
    try {
      texture = buildPersonTexture(sheet);
    } on ArgumentError catch (error) {
      stderr.writeln('Error: "${file.path}": ${error.message}');
      exit(_errorExitCode);
    }

    _writeTexture(fileName, texture);
  }
}

img.Image _loadSpriteSheet(File file) {
  final decoded = img.decodeNamedImage(file.path, file.readAsBytesSync());
  if (decoded == null) {
    stderr.writeln('Error: failed to decode skin sprite sheet "${file.path}".');
    exit(_errorExitCode);
  }
  return decoded;
}

void _writeTexture(String fileName, img.Image texture) {
  final path = '$_outputDirectory/$fileName';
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
