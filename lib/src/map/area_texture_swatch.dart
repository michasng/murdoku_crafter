import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'area_texture_scope.dart';

const _cornerRadiusPixels = 4.0;

/// A small square sample of an area texture.
class AreaTextureSwatch extends StatelessWidget {
  /// Creates a sample of [texture] with a side length of [sizePixels].
  const AreaTextureSwatch({
    super.key,
    required this.texture,
    required this.sizePixels,
  });

  /// The texture shown.
  final AreaTexture texture;

  /// The width and height of the sample.
  final double sizePixels;

  @override
  Widget build(BuildContext context) {
    final image = AreaTextureScope.imagesOf(context)[texture];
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
