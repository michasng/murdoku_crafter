// Constructs a 64x64 2.5D pixel-art object texture from 16x16 (or smaller)
// top and front source textures. Run from the repository root, e.g.:
//
// dart run tool/generate_object_texture.dart \
//   --top=crafting_table_top.png \
//   --front=crafting_table_front.png \
//   --out=crafting_table.png

import 'dart:io';

import 'package:image/image.dart' as img;

import 'build_object_texture.dart';
import 'parse_object_texture_arguments.dart';

const _sourceDirectory = 'asset_sources/objects';
const _outputDirectory = 'assets/objects';
const _errorExitCode = 1;

const _usage =
    'usage: dart run tool/generate_object_texture.dart '
    '--top=<file> [--front=<file>] [--scale=<int>] [--rotations=<int>] '
    '[--outline=<inside|outside>] '
    '[--skip-top-outline] [--skip-right-outline] '
    '[--skip-bottom-outline] [--skip-left-outline] '
    '[--valign=<top|center|bottom>] [--halign=<left|center|right>] '
    '--out=<file>';

/// Entry point for generating a single 64x64 object texture.
void main(List<String> arguments) {
  final ObjectTextureRequest request;
  try {
    request = parseObjectTextureArguments(arguments);
  } on FormatException catch (error) {
    stderr.writeln('Error: ${error.message}');
    stderr.writeln(_usage);
    exit(_errorExitCode);
  }

  final topTexture = _loadSourceTexture(request.topFileName);
  final frontFileName = request.frontFileName;
  final frontTexture = frontFileName == null
      ? null
      : _loadSourceTexture(frontFileName);

  final img.Image outputTexture;
  try {
    outputTexture = buildObjectTexture(
      topTexture: topTexture,
      frontTexture: frontTexture,
      scale: request.scale,
      clockwiseRotations: request.clockwiseRotations,
      outlinePlacement: request.outlinePlacement,
      skippedOutlineSides: request.skippedOutlineSides,
      verticalAlignment: request.verticalAlignment,
      horizontalAlignment: request.horizontalAlignment,
    );
  } on ArgumentError catch (error) {
    stderr.writeln('Error: ${error.message}');
    exit(_errorExitCode);
  }

  final outputPath = '$_outputDirectory/${request.outputFileName}';
  final encodedBytes = img.encodeNamedImage(outputPath, outputTexture);
  if (encodedBytes == null) {
    stderr.writeln('Error: failed to encode output image "$outputPath".');
    exit(_errorExitCode);
  }

  final outputFile = File(outputPath);
  outputFile.parent.createSync(recursive: true);
  outputFile.writeAsBytesSync(encodedBytes);
  stdout.writeln('Generated $outputPath');
}

img.Image _loadSourceTexture(String fileName) {
  final path = '$_sourceDirectory/$fileName';
  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Error: source texture not found: "$path".');
    exit(_errorExitCode);
  }

  final decoded = img.decodeNamedImage(path, file.readAsBytesSync());
  if (decoded == null) {
    stderr.writeln('Error: failed to decode source texture "$path".');
    exit(_errorExitCode);
  }
  return decoded;
}
