import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/area_texture_image.dart';
import 'area_texture_scope.dart';

class AreaTextureSwatch extends StatelessWidget {
  const AreaTextureSwatch({
    super.key,
    required this.texture,
    required this.sizePixels,
  });

  final AreaTexture texture;

  final double sizePixels;

  @override
  Widget build(BuildContext context) {
    final image = areaTextureImage(AreaTextureScope.imagesOf(context), texture);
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
