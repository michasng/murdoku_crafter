// Generates the corner-pocket connected-texture variants of the object types
// with connected textures. Run from the repository root, e.g.
// `dart run tool/generate_connected_textures.dart carpet`.
//
// Variants without a corner pocket are not written: the zero-pocket masks are
// the already committed original variants. Re-running the generator is
// idempotent: every variant is written deterministically from its mask.

import 'dart:io';

import 'package:murdoku_maker/src/domain/index.dart';
import 'package:murdoku_maker/src/internal/object_pictures_directory.dart';

/// The side length of every connected-texture cell, in SVG units.
const _textureSize = 32;

/// The opening tag every variant SVG starts with.
const _svgOpening =
    '<svg xmlns="http://www.w3.org/2000/svg" width="$_textureSize"'
    ' height="$_textureSize" viewBox="0 0 $_textureSize $_textureSize">';

/// The command line usage of this generator.
const _usage =
    'usage: dart run tool/generate_connected_textures.dart <objectType>';

/// The exit code for an invalid command line.
const _usageErrorExitCode = 1;

/// The sweep flag of an arc bulging away from the cell, for convex corners.
const _clockwiseArcSweep = 1;

/// The sweep flag of an arc bulging towards the pocket's inner vertex.
const _counterClockwiseArcSweep = 0;

/// The sides in the bit order of the variant mask, as documented in
/// `lib/src/connected_textures/mask_bit_order.dart`.
const _sideBitOrder = [
  CardinalDirection.north,
  CardinalDirection.east,
  CardinalDirection.south,
  CardinalDirection.west,
];

/// The cell corners in the bit order of the variant mask, clockwise.
const _cornerBitOrder = [
  _CellCorner.northEast,
  _CellCorner.southEast,
  _CellCorner.southWest,
  _CellCorner.northWest,
];

/// One of the four diagonal cell corners, in clockwise order.
enum _CellCorner { northEast, southEast, southWest, northWest }

extension _CellCornerSides on _CellCorner {
  /// The side whose line runs horizontally into this corner.
  CardinalDirection get horizontalSide => switch (this) {
    _CellCorner.northEast => CardinalDirection.north,
    _CellCorner.southEast => CardinalDirection.south,
    _CellCorner.southWest => CardinalDirection.south,
    _CellCorner.northWest => CardinalDirection.north,
  };

  /// The side whose line runs vertically into this corner.
  CardinalDirection get verticalSide => switch (this) {
    _CellCorner.northEast => CardinalDirection.east,
    _CellCorner.southEast => CardinalDirection.east,
    _CellCorner.southWest => CardinalDirection.west,
    _CellCorner.northWest => CardinalDirection.west,
  };
}

/// A point on the texture grid.
typedef _Point = ({int x, int y});

/// One drawn segment of a layer's clockwise outline walk.
final class _WalkSegment {
  const _WalkSegment(
    this.command,
    this.start,
    this.end, {
    required this.isSeam,
  });

  /// The path command drawing this segment, e.g. `L28 6` or `A2 2 0 0 1 4 24`.
  final String command;

  /// The point the segment starts at.
  final _Point start;

  /// The point the segment ends at.
  final _Point end;

  /// Whether the segment is a cell seam covered by a connected neighbor and
  /// therefore not stroked.
  final bool isSeam;

  bool get isDegenerate => start == end;
}

/// The connected sides and corner pockets of one texture variant.
final class _VariantMask {
  const _VariantMask(this.sides, this.pockets);

  final Set<CardinalDirection> sides;
  final Set<_CellCorner> pockets;
}

/// The outline layout of one layer of an object type's textures: how far the
/// layer is inset from the cell edges and how its corners are rounded.
final class _LayerGeometry {
  const _LayerGeometry({
    required this.westInset,
    required this.eastInset,
    required this.northInset,
    required this.southInset,
    required this.convexCornerRadius,
    required this.pocketArcRadius,
  });

  final int westInset;
  final int eastInset;
  final int northInset;
  final int southInset;
  final int convexCornerRadius;
  final int pocketArcRadius;

  int get westX => westInset;
  int get eastX => _textureSize - eastInset;
  int get northY => northInset;
  int get southY => _textureSize - southInset;
}

/// The clockwise outline walk of one layer for one variant: the closed fill
/// path and the stroked runs that outline the layer seam-to-seam.
final class _LayerWalk {
  const _LayerWalk(this.geometry, this.mask);

  final _LayerGeometry geometry;
  final _VariantMask mask;

  _Point vertexOf(_CellCorner corner) => switch (corner) {
    _CellCorner.northEast => (x: geometry.eastX, y: geometry.northY),
    _CellCorner.southEast => (x: geometry.eastX, y: geometry.southY),
    _CellCorner.southWest => (x: geometry.westX, y: geometry.southY),
    _CellCorner.northWest => (x: geometry.westX, y: geometry.northY),
  };

  _Point cellCornerOf(_CellCorner corner) => switch (corner) {
    _CellCorner.northEast => (x: _textureSize, y: 0),
    _CellCorner.southEast => (x: _textureSize, y: _textureSize),
    _CellCorner.southWest => (x: 0, y: _textureSize),
    _CellCorner.northWest => (x: 0, y: 0),
  };

  /// The x coordinate where the corner's horizontal line ends.
  int horizontalEndX(_CellCorner corner) {
    final vertex = vertexOf(corner);
    if (mask.pockets.contains(corner)) return vertex.x;
    if (isConvex(corner)) {
      final cell = cellCornerOf(corner);
      return vertex.x + _sign(vertex.x - cell.x) * geometry.convexCornerRadius;
    }
    if (mask.sides.contains(corner.verticalSide)) {
      return cellCornerOf(corner).x;
    }
    return vertex.x;
  }

  /// The y coordinate where the corner's vertical line ends.
  int verticalEndY(_CellCorner corner) {
    final vertex = vertexOf(corner);
    if (mask.pockets.contains(corner)) return vertex.y;
    if (isConvex(corner)) {
      final cell = cellCornerOf(corner);
      return vertex.y + _sign(vertex.y - cell.y) * geometry.convexCornerRadius;
    }
    if (mask.sides.contains(corner.horizontalSide)) {
      return cellCornerOf(corner).y;
    }
    return vertex.y;
  }

  bool isConvex(_CellCorner corner) =>
      !mask.pockets.contains(corner) &&
      !mask.sides.contains(corner.horizontalSide) &&
      !mask.sides.contains(corner.verticalSide);

  _WalkSegment get northLine {
    final connected = mask.sides.contains(CardinalDirection.north);
    final y = connected ? 0 : geometry.northY;
    return _line(
      (x: horizontalEndX(_CellCorner.northWest), y: y),
      (x: horizontalEndX(_CellCorner.northEast), y: y),
      isSeam: connected,
    );
  }

  _WalkSegment get eastLine {
    final connected = mask.sides.contains(CardinalDirection.east);
    final x = connected ? _textureSize : geometry.eastX;
    return _line(
      (x: x, y: verticalEndY(_CellCorner.northEast)),
      (x: x, y: verticalEndY(_CellCorner.southEast)),
      isSeam: connected,
    );
  }

  _WalkSegment get southLine {
    final connected = mask.sides.contains(CardinalDirection.south);
    final y = connected ? _textureSize : geometry.southY;
    return _line(
      (x: horizontalEndX(_CellCorner.southEast), y: y),
      (x: horizontalEndX(_CellCorner.southWest), y: y),
      isSeam: connected,
    );
  }

  _WalkSegment get westLine {
    final connected = mask.sides.contains(CardinalDirection.west);
    final x = connected ? 0 : geometry.westX;
    return _line(
      (x: x, y: verticalEndY(_CellCorner.southWest)),
      (x: x, y: verticalEndY(_CellCorner.northWest)),
      isSeam: connected,
    );
  }

  /// All non-degenerate segments of the clockwise walk, starting at the
  /// north line.
  List<_WalkSegment> segments() => [
    northLine,
    ...cornerSegments(_CellCorner.northEast),
    eastLine,
    ...cornerSegments(_CellCorner.southEast),
    southLine,
    ...cornerSegments(_CellCorner.southWest),
    westLine,
    ...cornerSegments(_CellCorner.northWest),
  ].where((segment) => !segment.isDegenerate).toList();

  /// The corner's fill and stroke segments, clockwise; empty for a sharp
  /// corner.
  List<_WalkSegment> cornerSegments(_CellCorner corner) {
    final vertex = vertexOf(corner);
    final cell = cellCornerOf(corner);
    final arrivesHorizontally =
        corner == _CellCorner.northEast || corner == _CellCorner.southWest;
    if (mask.pockets.contains(corner)) {
      final radius = geometry.pocketArcRadius;
      final arcCenter = (
        x: vertex.x - _sign(vertex.x - cell.x) * radius,
        y: vertex.y - _sign(vertex.y - cell.y) * radius,
      );
      final verticalTangent = (x: vertex.x, y: arcCenter.y);
      final horizontalTangent = (x: arcCenter.x, y: vertex.y);
      final cellVertical = (x: vertex.x, y: cell.y);
      final cellHorizontal = (x: cell.x, y: vertex.y);
      return arrivesHorizontally
          ? [
              _line(cellVertical, verticalTangent, isSeam: false),
              _arc(
                verticalTangent,
                horizontalTangent,
                radius,
                _counterClockwiseArcSweep,
              ),
              _line(horizontalTangent, cellHorizontal, isSeam: false),
            ]
          : [
              _line(cellHorizontal, horizontalTangent, isSeam: false),
              _arc(
                horizontalTangent,
                verticalTangent,
                radius,
                _counterClockwiseArcSweep,
              ),
              _line(verticalTangent, cellVertical, isSeam: false),
            ];
    }
    if (isConvex(corner)) {
      final radius = geometry.convexCornerRadius;
      final horizontalEnd = (x: horizontalEndX(corner), y: vertex.y);
      final verticalEnd = (x: vertex.x, y: verticalEndY(corner));
      return [
        arrivesHorizontally
            ? _arc(horizontalEnd, verticalEnd, radius, _clockwiseArcSweep)
            : _arc(verticalEnd, horizontalEnd, radius, _clockwiseArcSweep),
      ];
    }
    return const [];
  }
}

/// The inner frame of a carpet: an additional stroked layer inside the body.
final class _FrameProfile {
  const _FrameProfile({
    required this.color,
    required this.width,
    required this.geometry,
  });

  final String color;
  final String width;
  final _LayerGeometry geometry;
}

/// The fringes of a carpet: strands hanging off the body's open north and
/// south ends.
final class _FringeProfile {
  const _FringeProfile({
    required this.color,
    required this.width,
    required this.strandLength,
    required this.strandXPositions,
  });

  final String color;
  final String width;

  /// How far a strand reaches beyond the body edge it hangs off.
  final int strandLength;

  /// The candidate strand x positions across the texture width.
  final List<int> strandXPositions;
}

/// The legs of a table: filled rectangles at the body's open south corners.
final class _LegsProfile {
  const _LegsProfile({
    required this.fill,
    required this.westX,
    required this.eastX,
    required this.topY,
    required this.width,
    required this.height,
  });

  final String fill;

  /// The x coordinate of the west leg's left edge.
  final int westX;

  /// The x coordinate of the east leg's left edge.
  final int eastX;

  final int topY;
  final int width;
  final int height;
}

/// The highlight of a table: a stroke along the body's north edge.
final class _HighlightProfile {
  const _HighlightProfile({
    required this.color,
    required this.width,
    required this.y,
    required this.endMargin,
  });

  final String color;
  final String width;

  /// The y coordinate the highlight runs along.
  final int y;

  /// How far the highlight stays clear of the body's open east and west
  /// ends.
  final int endMargin;
}

/// The drawing constants of one object type's connected textures.
final class _TextureProfile {
  const _TextureProfile({
    required this.bodyFill,
    required this.outlineColor,
    required this.outlineWidth,
    required this.body,
    this.frame,
    this.fringe,
    this.legs,
    this.highlight,
  });

  final String bodyFill;
  final String outlineColor;
  final String outlineWidth;
  final _LayerGeometry body;
  final _FrameProfile? frame;
  final _FringeProfile? fringe;
  final _LegsProfile? legs;
  final _HighlightProfile? highlight;
}

const _carpetProfile = _TextureProfile(
  bodyFill: '#F4B6C2',
  outlineColor: '#B9707F',
  outlineWidth: '1.2',
  body: _LayerGeometry(
    westInset: 4,
    eastInset: 4,
    northInset: 6,
    southInset: 6,
    convexCornerRadius: 2,
    pocketArcRadius: 2,
  ),
  frame: _FrameProfile(
    color: '#FFF3F5',
    width: '1.2',
    geometry: _LayerGeometry(
      westInset: 7,
      eastInset: 7,
      northInset: 9,
      southInset: 9,
      convexCornerRadius: 1,
      pocketArcRadius: 2,
    ),
  ),
  fringe: _FringeProfile(
    color: '#B9707F',
    width: '1',
    strandLength: 3,
    strandXPositions: [2, 6, 10, 14, 18, 22, 26, 30],
  ),
);

const _tableProfile = _TextureProfile(
  bodyFill: '#E3B98F',
  outlineColor: '#6B5A4E',
  outlineWidth: '1.2',
  body: _LayerGeometry(
    westInset: 3,
    eastInset: 3,
    northInset: 7,
    southInset: 9,
    convexCornerRadius: 3,
    pocketArcRadius: 3,
  ),
  legs: _LegsProfile(
    fill: '#C99C74',
    westX: 5,
    eastX: 24,
    topY: 22,
    width: 3,
    height: 6,
  ),
  highlight: _HighlightProfile(
    color: '#F2D3B0',
    width: '1.5',
    y: 11,
    endMargin: 5,
  ),
);

_TextureProfile _profileOf(ObjectType objectType) => switch (objectType) {
  ObjectType.carpet => _carpetProfile,
  ObjectType.table => _tableProfile,
  _ => throw UnsupportedError(
    '${objectType.name} has no connected-texture profile',
  ),
};

/// All variants with at least one corner pocket: every non-empty set of
/// connected sides combined with every non-empty set of corners pocketed
/// between two connected flanking sides.
List<_VariantMask> _pocketVariantMasks() => [
  for (final sides in _nonEmptySubsets(_sideBitOrder))
    for (final pockets in _nonEmptySubsets(_pocketableCorners(sides)))
      _VariantMask(sides, pockets),
];

List<_CellCorner> _pocketableCorners(Set<CardinalDirection> sides) => [
  for (final corner in _cornerBitOrder)
    if (sides.contains(corner.horizontalSide) &&
        sides.contains(corner.verticalSide))
      corner,
];

/// All non-empty subsets of [items], ordered like counting up over the item
/// positions.
List<Set<T>> _nonEmptySubsets<T>(List<T> items) => [
  for (var combination = 1; combination < 1 << items.length; combination++)
    {
      for (var position = 0; position < items.length; position++)
        if ((combination >> position & 1) == 1) items[position],
    },
];

/// The variant's file name: the side bits then the corner bits of its mask.
String _maskFileName(_VariantMask mask) {
  final bits = [
    for (final side in _sideBitOrder) _bit(mask.sides.contains(side)),
    for (final corner in _cornerBitOrder) _bit(mask.pockets.contains(corner)),
  ].join();
  return '$bits$objectPictureFileExtension';
}

String _bit(bool set) => set ? '1' : '0';

/// The closed path filling the whole walked outline.
String _fillPathD(List<_WalkSegment> segments) {
  final buffer = StringBuffer(
    'M${segments.first.start.x} ${segments.first.start.y}',
  );
  for (final segment in segments) {
    buffer.write(segment.command);
  }
  buffer.write('Z');
  return buffer.toString();
}

/// The path of every stroked run of the walk: seams covered by connected
/// neighbors are skipped, everything else is stroked seam-to-seam, split
/// into one path per maximal run.
List<String> _strokeRunDs(List<_WalkSegment> segments) {
  final runStarts = <int>[];
  for (var index = 0; index < segments.length; index++) {
    final previous = segments[(index + segments.length - 1) % segments.length];
    if (!segments[index].isSeam && previous.isSeam) runStarts.add(index);
  }
  if (runStarts.isEmpty && segments.any((segment) => !segment.isSeam)) {
    runStarts.add(0);
  }
  return [for (final startIndex in runStarts) _runD(segments, startIndex)];
}

String _runD(List<_WalkSegment> segments, int startIndex) {
  final buffer = StringBuffer(
    'M${segments[startIndex].start.x} ${segments[startIndex].start.y}',
  );
  var index = startIndex;
  while (true) {
    buffer.write(segments[index].command);
    index = (index + 1) % segments.length;
    if (segments[index].isSeam || index == startIndex) break;
  }
  return buffer.toString();
}

/// The complete SVG of one variant, byte-identical on re-generation.
String _variantSvg(_TextureProfile profile, _VariantMask mask) {
  final bodyWalk = _LayerWalk(profile.body, mask);
  final bodySegments = bodyWalk.segments();
  final buffer = StringBuffer('$_svgOpening\n')
    ..writeln(
      '  <g stroke="${profile.outlineColor}" stroke-width='
      '"${profile.outlineWidth}" stroke-linejoin="round">',
    );
  final legs = profile.legs;
  if (legs != null) {
    final southConnected = mask.sides.contains(CardinalDirection.south);
    if (!mask.sides.contains(CardinalDirection.west) && !southConnected) {
      buffer.writeln(_legSvg(legs, legs.westX));
    }
    if (!mask.sides.contains(CardinalDirection.east) && !southConnected) {
      buffer.writeln(_legSvg(legs, legs.eastX));
    }
  }
  buffer.writeln(
    '    <path d="${_fillPathD(bodySegments)}" fill="${profile.bodyFill}"'
    ' stroke="none"/>',
  );
  for (final runD in _strokeRunDs(bodySegments)) {
    buffer.writeln('    <path d="$runD" fill="none"/>');
  }
  buffer.writeln('  </g>');
  final frame = profile.frame;
  if (frame != null) {
    final frameRunDs = _strokeRunDs(
      _LayerWalk(frame.geometry, mask).segments(),
    );
    if (frameRunDs.isNotEmpty) {
      buffer.writeln(
        '  <g stroke="${frame.color}" stroke-width="${frame.width}"'
        ' stroke-linejoin="round">',
      );
      for (final runD in frameRunDs) {
        buffer.writeln('    <path d="$runD" fill="none"/>');
      }
      buffer.writeln('  </g>');
    }
  }
  final fringe = profile.fringe;
  if (fringe != null) {
    final strandPathDs = _fringePathDs(fringe, bodyWalk, mask);
    if (strandPathDs.isNotEmpty) {
      buffer.writeln(
        '  <g stroke="${fringe.color}" stroke-width="${fringe.width}"'
        ' stroke-linecap="round">',
      );
      for (final strandPathD in strandPathDs) {
        buffer.writeln('    <path d="$strandPathD"/>');
      }
      buffer.writeln('  </g>');
    }
  }
  final highlight = profile.highlight;
  if (highlight != null && !mask.sides.contains(CardinalDirection.north)) {
    final westEndX = mask.sides.contains(CardinalDirection.west)
        ? 0
        : profile.body.westInset + highlight.endMargin;
    final eastEndX = mask.sides.contains(CardinalDirection.east)
        ? _textureSize
        : _textureSize - profile.body.eastInset - highlight.endMargin;
    buffer.writeln(
      '  <path d="M$westEndX ${highlight.y}H$eastEndX"'
      ' stroke="${highlight.color}" stroke-width="${highlight.width}"'
      ' stroke-linecap="round"/>',
    );
  }
  buffer.writeln('</svg>');
  return buffer.toString();
}

String _legSvg(_LegsProfile legs, int x) =>
    '    <rect x="$x" y="${legs.topY}" width="${legs.width}"'
    ' height="${legs.height}" fill="${legs.fill}"/>';

/// One fringe path per open body end: the strands between the end's line
/// endpoints.
List<String> _fringePathDs(
  _FringeProfile fringe,
  _LayerWalk bodyWalk,
  _VariantMask mask,
) {
  final pathDs = <String>[];
  if (!mask.sides.contains(CardinalDirection.north)) {
    final northLine = bodyWalk.northLine;
    pathDs.add(
      _strandPathD(
        fringe,
        lineY: northLine.start.y,
        strandTipY: northLine.start.y - fringe.strandLength,
        lineFromX: northLine.start.x,
        lineToX: northLine.end.x,
      ),
    );
  }
  if (!mask.sides.contains(CardinalDirection.south)) {
    final southLine = bodyWalk.southLine;
    pathDs.add(
      _strandPathD(
        fringe,
        lineY: southLine.start.y,
        strandTipY: southLine.start.y + fringe.strandLength,
        lineFromX: southLine.start.x,
        lineToX: southLine.end.x,
      ),
    );
  }
  return pathDs;
}

String _strandPathD(
  _FringeProfile fringe, {
  required int lineY,
  required int strandTipY,
  required int lineFromX,
  required int lineToX,
}) {
  final lowerX = lineFromX <= lineToX ? lineFromX : lineToX;
  final upperX = lineFromX <= lineToX ? lineToX : lineFromX;
  final buffer = StringBuffer();
  for (final strandX in fringe.strandXPositions) {
    if (strandX < lowerX || strandX > upperX) {
      continue;
    }
    buffer.write('M$strandX ${lineY}V$strandTipY');
  }
  return buffer.toString();
}

/// The sign of a corner-axis delta, which is never zero.
int _sign(int delta) => delta.isNegative ? -1 : 1;

_WalkSegment _line(_Point start, _Point end, {required bool isSeam}) =>
    _WalkSegment('L${end.x} ${end.y}', start, end, isSeam: isSeam);

_WalkSegment _arc(_Point start, _Point end, int radius, int sweep) =>
    _WalkSegment(
      'A$radius $radius 0 0 $sweep ${end.x} ${end.y}',
      start,
      end,
      isSeam: false,
    );

/// Writes every corner-pocket connected-texture variant of the given object
/// type into the object pictures directory.
///
/// Run from the repository root with the object type as the only argument,
/// e.g. `dart run tool/generate_connected_textures.dart carpet`.
void main(List<String> arguments) {
  if (arguments.length != 1) {
    stderr.writeln(_usage);
    exitCode = _usageErrorExitCode;
    return;
  }
  final objectTypes = ObjectType.values
      .where((type) => type.name == arguments.first)
      .toList();
  if (objectTypes.isEmpty) {
    stderr.writeln('unknown object type "${arguments.first}"');
    stderr.writeln(_usage);
    exitCode = _usageErrorExitCode;
    return;
  }
  final objectType = objectTypes.single;
  if (!objectType.hasConnectedTextures) {
    stderr.writeln('${objectType.name} has no connected textures');
    exitCode = _usageErrorExitCode;
    return;
  }
  final profile = _profileOf(objectType);
  final directory = Directory('$objectPicturesDirectory/${objectType.name}');
  directory.createSync(recursive: true);
  for (final mask in _pocketVariantMasks()) {
    final file = File('${directory.path}/${_maskFileName(mask)}');
    file.writeAsStringSync(_variantSvg(profile, mask));
    stdout.writeln(file.path);
  }
}
