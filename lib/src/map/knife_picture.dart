import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// The murderer's knife, [sizePixels] wide and high.
class KnifePicture extends StatelessWidget {
  /// Creates the knife picture.
  const KnifePicture({super.key, required this.sizePixels});

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/reveal/knife.svg',
    width: sizePixels,
    height: sizePixels,
    semanticsLabel: 'Messer',
  );
}
