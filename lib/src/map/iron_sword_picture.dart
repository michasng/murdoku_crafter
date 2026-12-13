import 'package:material_ui/material_ui.dart';

// The sword asset is drawn diagonally; this turn makes it stand straight up.
const ironSwordUprightTurns = -0.125;

class IronSwordPicture extends StatelessWidget {
  const IronSwordPicture({super.key, required this.sizePixels});

  final double sizePixels;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/reveal/iron_sword.png',
    width: sizePixels,
    height: sizePixels,
    fit: BoxFit.fill,
    filterQuality: FilterQuality.none,
    semanticLabel: 'Eisenschwert',
  );
}
