import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/room_texture_image.dart';
import 'room_texture_scope.dart';

class RoomTextureSwatch extends StatelessWidget {
  const RoomTextureSwatch({
    super.key,
    required this.texture,
    required this.sizePixels,
  });

  final RoomTexture texture;

  final double sizePixels;

  @override
  Widget build(BuildContext context) {
    final image = roomTextureImage(RoomTextureScope.imagesOf(context), texture);
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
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
