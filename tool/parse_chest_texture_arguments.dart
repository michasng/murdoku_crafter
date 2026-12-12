import 'package:args/args.dart';
import 'package:image/image.dart' as img;

import 'extract_chest_textures.dart';

/// Parsed and validated CLI arguments for `generate_chest_textures.dart`.
final class ChestTextureRequest {
  /// Creates a validated chest sprite sheet extraction request.
  const ChestTextureRequest({
    required this.sheetFileName,
    required this.size,
    required this.side,
    required this.outputTopFileName,
    required this.outputFrontFileName,
  });

  /// File name of the chest sprite sheet inside `asset_sources/objects/`.
  final String sheetFileName;

  /// Whether the sprite sheet is a single chest or one half of a large chest.
  final ChestSize size;

  /// Horizontal alignment side, required for [ChestSize.large] and `null` for
  /// [ChestSize.single].
  final ChestSide? side;

  /// File name of the output top texture inside `asset_sources/objects/`.
  final String outputTopFileName;

  /// File name of the output front texture inside `asset_sources/objects/`.
  final String outputFrontFileName;
}

const _sheetOption = 'sheet';
const _sizeOption = 'size';
const _sideOption = 'side';
const _outTopOption = 'out-top';
const _outFrontOption = 'out-front';

/// Parses and validates command-line [arguments] for chest texture extraction.
///
/// Throws a [FormatException] when any required option is missing, `--side` is
/// missing for `--size=large` or provided for `--size=single`, unexpected
/// positional arguments are provided, or a file name lacks a supported image
/// extension.
ChestTextureRequest parseChestTextureArguments(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(_sheetOption)
    ..addOption(
      _sizeOption,
      allowed: ChestSize.values.map((value) => value.name),
    )
    ..addOption(
      _sideOption,
      allowed: ChestSide.values.map((value) => value.name),
    )
    ..addOption(_outTopOption)
    ..addOption(_outFrontOption);

  final ArgResults results;
  try {
    results = parser.parse(arguments);
  } on ArgParserException catch (error) {
    throw FormatException(error.message);
  }

  if (results.rest.isNotEmpty) {
    throw FormatException(
      'Unexpected positional arguments: ${results.rest.join(', ')}',
    );
  }

  final sheetFileName = _requireNonEmpty(
    results.option(_sheetOption),
    _sheetOption,
  );
  final sizeName = _requireNonEmpty(results.option(_sizeOption), _sizeOption);
  final size = ChestSize.values.byName(sizeName);

  final sideRaw = results.option(_sideOption);
  final ChestSide? side;
  switch (size) {
    case ChestSize.single:
      if (sideRaw != null) {
        throw const FormatException(
          'Option --$_sideOption is only allowed when --$_sizeOption=large.',
        );
      }
      side = null;
    case ChestSize.large:
      if (sideRaw == null || sideRaw.trim().isEmpty) {
        throw const FormatException(
          'Option --$_sideOption is required when --$_sizeOption=large.',
        );
      }
      side = ChestSide.values.byName(sideRaw);
  }

  final outputTopFileName = _requireNonEmpty(
    results.option(_outTopOption),
    _outTopOption,
  );
  final outputFrontFileName = _requireNonEmpty(
    results.option(_outFrontOption),
    _outFrontOption,
  );

  if (img.findDecoderForNamedImage(sheetFileName) == null) {
    throw FormatException(
      'Option --$_sheetOption must include a supported image file extension '
      '(got "$sheetFileName").',
    );
  }
  _validateEncodableFileName(outputTopFileName, _outTopOption);
  _validateEncodableFileName(outputFrontFileName, _outFrontOption);

  return ChestTextureRequest(
    sheetFileName: sheetFileName,
    size: size,
    side: side,
    outputTopFileName: outputTopFileName,
    outputFrontFileName: outputFrontFileName,
  );
}

String _requireNonEmpty(String? value, String optionName) {
  if (value == null || value.trim().isEmpty) {
    throw FormatException('Option --$optionName must not be empty.');
  }
  return value.trim();
}

void _validateEncodableFileName(String fileName, String optionName) {
  if (img.findEncoderForNamedImage(fileName) == null) {
    throw FormatException(
      'Option --$optionName must include a supported output image file '
      'extension (got "$fileName").',
    );
  }
}
