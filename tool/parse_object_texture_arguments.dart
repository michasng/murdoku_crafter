import 'package:args/args.dart';
import 'package:image/image.dart' as img;

import 'build_object_texture.dart';

/// Parsed and validated CLI arguments for `generate_object_texture.dart`.
final class ObjectTextureRequest {
  /// Creates a validated object texture generation request.
  const ObjectTextureRequest({
    required this.topFileName,
    required this.frontFileName,
    required this.outputFileName,
    required this.scale,
    required this.clockwiseRotations,
    required this.outlinePlacement,
    required this.skippedOutlineSides,
    required this.verticalAlignment,
    required this.horizontalAlignment,
  });

  /// File name of the top source texture inside `asset_sources/objects/`.
  final String topFileName;

  /// Optional file name of the front source texture inside
  /// `asset_sources/objects/`, or `null` when only the top texture is drawn.
  final String? frontFileName;

  /// File name of the output texture inside `assets/objects/`.
  final String outputFileName;

  /// Nearest-neighbor scale factor applied to the top texture (and front width).
  final int scale;

  /// Number of 90-degree clockwise rotations to apply to the top texture.
  final int clockwiseRotations;

  /// Where to draw the 1-pixel black outline.
  final OutlinePlacement outlinePlacement;

  /// Outer sides whose outline edge should be skipped.
  final Set<OutlineSide> skippedOutlineSides;

  /// Vertical alignment inside the 64x64 output canvas.
  final VerticalAlignment verticalAlignment;

  /// Horizontal alignment inside the 64x64 output canvas.
  final HorizontalAlignment horizontalAlignment;
}

const _topOption = 'top';
const _frontOption = 'front';
const _scaleOption = 'scale';
const _rotationsOption = 'rotations';
const _outlineOption = 'outline';
const _skipTopOutlineFlag = 'skip-top-outline';
const _skipRightOutlineFlag = 'skip-right-outline';
const _skipBottomOutlineFlag = 'skip-bottom-outline';
const _skipLeftOutlineFlag = 'skip-left-outline';
const _verticalAlignOption = 'valign';
const _horizontalAlignOption = 'halign';
const _outOption = 'out';

/// Parses and validates command-line [arguments] for object texture generation.
///
/// Throws a [FormatException] with a descriptive message when any required
/// option is missing, an option value is invalid, or a file name lacks a
/// supported image extension.
ObjectTextureRequest parseObjectTextureArguments(List<String> arguments) {
  final parser = ArgParser()
    ..addOption(_topOption)
    ..addOption(_frontOption)
    ..addOption(_scaleOption, defaultsTo: '$defaultObjectTextureScale')
    ..addOption(_rotationsOption, defaultsTo: '0')
    ..addOption(
      _outlineOption,
      allowed: OutlinePlacement.values.map((value) => value.name),
      defaultsTo: OutlinePlacement.inside.name,
    )
    ..addFlag(_skipTopOutlineFlag, defaultsTo: false)
    ..addFlag(_skipRightOutlineFlag, defaultsTo: false)
    ..addFlag(_skipBottomOutlineFlag, defaultsTo: false)
    ..addFlag(_skipLeftOutlineFlag, defaultsTo: false)
    ..addOption(
      _verticalAlignOption,
      allowed: VerticalAlignment.values.map((value) => value.name),
      defaultsTo: VerticalAlignment.center.name,
    )
    ..addOption(
      _horizontalAlignOption,
      allowed: HorizontalAlignment.values.map((value) => value.name),
      defaultsTo: HorizontalAlignment.center.name,
    )
    ..addOption(_outOption);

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

  final topFileName = _requireNonEmpty(results.option(_topOption), _topOption);
  final frontOption = results.option(_frontOption);
  final frontFileName = frontOption == null
      ? null
      : _requireNonEmpty(frontOption, _frontOption);
  final outputFileName = _requireNonEmpty(
    results.option(_outOption),
    _outOption,
  );

  _validateDecodableFileName(topFileName, _topOption);
  if (frontFileName != null) {
    _validateDecodableFileName(frontFileName, _frontOption);
  }
  _validateEncodableFileName(outputFileName, _outOption);

  final scaleRaw = results.option(_scaleOption) ?? '$defaultObjectTextureScale';
  final scale = int.tryParse(scaleRaw);
  if (scale == null || scale <= 0) {
    throw FormatException(
      'Option --$_scaleOption must be a positive integer (got "$scaleRaw").',
    );
  }

  final rotationsRaw = results.option(_rotationsOption) ?? '0';
  final clockwiseRotations = int.tryParse(rotationsRaw);
  if (clockwiseRotations == null) {
    throw FormatException(
      'Option --$_rotationsOption must be an integer (got "$rotationsRaw").',
    );
  }

  final skippedOutlineSides = {
    if (results.flag(_skipTopOutlineFlag)) OutlineSide.top,
    if (results.flag(_skipRightOutlineFlag)) OutlineSide.right,
    if (results.flag(_skipBottomOutlineFlag)) OutlineSide.bottom,
    if (results.flag(_skipLeftOutlineFlag)) OutlineSide.left,
  };

  return ObjectTextureRequest(
    topFileName: topFileName,
    frontFileName: frontFileName,
    outputFileName: outputFileName,
    scale: scale,
    clockwiseRotations: clockwiseRotations,
    outlinePlacement: OutlinePlacement.values.byName(
      results.option(_outlineOption) ?? OutlinePlacement.inside.name,
    ),
    skippedOutlineSides: skippedOutlineSides,
    verticalAlignment: VerticalAlignment.values.byName(
      results.option(_verticalAlignOption) ?? VerticalAlignment.center.name,
    ),
    horizontalAlignment: HorizontalAlignment.values.byName(
      results.option(_horizontalAlignOption) ?? HorizontalAlignment.center.name,
    ),
  );
}

String _requireNonEmpty(String? value, String optionName) {
  if (value == null || value.trim().isEmpty) {
    throw FormatException('Option --$optionName must not be empty.');
  }
  return value.trim();
}

void _validateDecodableFileName(String fileName, String optionName) {
  if (img.findDecoderForNamedImage(fileName) == null) {
    throw FormatException(
      'Option --$optionName must include a supported image file extension '
      '(got "$fileName").',
    );
  }
}

void _validateEncodableFileName(String fileName, String optionName) {
  if (img.findEncoderForNamedImage(fileName) == null) {
    throw FormatException(
      'Option --$optionName must include a supported output image file '
      'extension (got "$fileName").',
    );
  }
}
