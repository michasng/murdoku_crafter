import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'connected_object_asset_path.dart';
import 'connected_object_corners.dart';
import 'connected_object_sides.dart';
import 'object_texture.dart';
import 'plain_object_texture.dart';

/// The object texture joining neighboring cells of object types with
/// connected textures into one continuous surface, showing [plain]
/// pictures for every other object type.
final class ConnectedObjectTexture extends ObjectTexture {
  /// Creates the connected object texture.
  const ConnectedObjectTexture({this.plain = const PlainObjectTexture()});

  /// The texture shown for object types without connected textures.
  final ObjectTexture plain;

  @override
  Widget pictureOf({
    required Puzzle puzzle,
    required ObjectType objectType,
    required CellPosition position,
    required double sizePixels,
  }) {
    if (!objectType.hasConnectedTextures) {
      return plain.pictureOf(
        puzzle: puzzle,
        objectType: objectType,
        position: position,
        sizePixels: sizePixels,
      );
    }
    return SvgPicture.asset(
      connectedObjectAssetPath(
        objectType,
        connectedObjectSides(puzzle, position),
        connectedObjectCorners(puzzle, position),
      ),
      width: sizePixels,
      height: sizePixels,
      semanticsLabel: objectType.germanNoun,
    );
  }
}
