part of 'play_tool_visual.dart';

final class PlayToolIconVisual extends PlayToolVisual {
  const PlayToolIconVisual({required this.icon, required this.label});

  final IconData icon;

  @override
  final String label;

  @override
  Widget get tileLeading => TileLeading(child: Icon(icon));

  @override
  Widget image(double sizePixels) => Icon(icon, size: sizePixels);
}
