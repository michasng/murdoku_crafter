import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

class BloodSplashPicture extends StatelessWidget {
  const BloodSplashPicture({super.key, required this.sizePixels});

  final double sizePixels;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    'assets/reveal/blood_splash.svg',
    width: sizePixels,
    height: sizePixels,
    semanticsLabel: 'Blut',
  );
}
