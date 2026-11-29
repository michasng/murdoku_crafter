import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

/// A flat blood splash, [sizePixels] wide and high.
class BloodSplashPicture extends StatelessWidget {
  /// Creates the blood splash picture.
  const BloodSplashPicture({super.key, required this.sizePixels});

  /// The width and height of the picture.
  final double sizePixels;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/reveal/blood_splash.svg',
    width: sizePixels,
    height: sizePixels,
    semanticsLabel: 'Blut',
  );
}
