import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import '../internal/avatar_asset_path.dart';

/// The picture of a character's [avatar], [sizePixels] wide and high.
class AvatarPicture extends StatelessWidget {
  /// Creates the picture of [avatar].
  const AvatarPicture({
    super.key,
    required this.avatar,
    required this.sizePixels,
  });

  /// The avatar drawn.
  final Avatar avatar;

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    avatarAssetPath(avatar),
    width: sizePixels,
    height: sizePixels,
  );
}
