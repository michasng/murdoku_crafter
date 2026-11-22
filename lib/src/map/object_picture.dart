import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// The picture of an object of [objectType], [sizePixels] wide and high.
class ObjectPicture extends StatelessWidget {
  /// Creates the picture of [objectType].
  const ObjectPicture({
    super.key,
    required this.objectType,
    required this.sizePixels,
  });

  /// The kind of object drawn.
  final ObjectType objectType;

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/objects/${objectType.name}.svg',
    width: sizePixels,
    height: sizePixels,
    semanticsLabel: objectType.germanNoun,
  );
}
