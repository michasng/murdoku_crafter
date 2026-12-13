import 'package:material_ui/material_ui.dart';

const tileLeadingSizePixels = 48.0;

// Centering in a fixed square aligns tiles with icons and tiles with pictures.
class TileLeading extends StatelessWidget {
  const TileLeading({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: tileLeadingSizePixels,
    child: Center(child: child),
  );
}
