part of 'play_tool_visual.dart';

/// A tool visual whose image is a picture drawn at any size, such as a
/// person's avatar.
final class PlayToolPictureVisual extends PlayToolVisual {
  /// Creates the visual of the [picture] with the [label].
  const PlayToolPictureVisual({required this.picture, required this.label});

  /// Builds the tool's picture, square with the given side length in pixels.
  final Widget Function(double sizePixels) picture;

  @override
  final String label;

  @override
  Widget get tileLeading => image(tileLeadingSizePixels);

  @override
  Widget image(double sizePixels) => picture(sizePixels);
}
