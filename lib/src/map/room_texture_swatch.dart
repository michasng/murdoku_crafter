import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/room_texture_image.dart';
import 'room_texture_scope.dart';

const _cornerRadiusPixels = 4.0;

/// A small square sample of a room texture.
class RoomTextureSwatch extends StatelessWidget {
  /// Creates a sample of [texture] with a side length of [sizePixels].
  const RoomTextureSwatch({
    super.key,
    required this.texture,
    required this.sizePixels,
  });

  /// The texture shown.
  final RoomTexture texture;

  /// The width and height of the sample.
  final double sizePixels;

  @override
  Widget build(BuildContext context) {
    final image = roomTextureImage(RoomTextureScope.imagesOf(context), texture);
    return ClipRRect(
      borderRadius: BorderRadius.circular(_cornerRadiusPixels),
      child: SizedBox.square(
        dimension: sizePixels,
        child: image == null
            ? ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
              )
            : RawImage(
                image: image,
                fit: BoxFit.cover,
                filterQuality: FilterQuality.none,
              ),
      ),
    );
  }
}
