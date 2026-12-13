part of 'play_tool_visual.dart';

final class PlayToolPictureVisual extends PlayToolVisual {
  const PlayToolPictureVisual({required this.picture, required this.label});

  final Widget Function(double sizePixels) picture;

  @override
  final String label;

  @override
  Widget get tileLeading => image(tileLeadingSizePixels);

  @override
  Widget image(double sizePixels) => picture(sizePixels);
}
