import 'package:material_ui/material_ui.dart';

/// The side length of the preview badge's image, in pixels.
const previewBadgeImageSizePixels = 64.0;

const _badgePadding = EdgeInsets.all(12.0);
const _cornerRadiusPixels = 20.0;
const _elevation = 4.0;

/// The compact card of the selection preview: the tool's [image] with its
/// [label] centered below. It is informational only — it ignores pointers,
/// and it is announced to screen readers as "Ausgewählt: <label>".
class PreviewBadgeCard extends StatelessWidget {
  /// Creates the card showing [image] above the centered [label].
  const PreviewBadgeCard({super.key, required this.image, required this.label});

  /// The tool's image, square with [previewBadgeImageSizePixels] side length.
  final Widget image;

  /// The tool's name, shown centered below the image.
  final String label;

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Semantics(
      label: 'Ausgewählt: $label',
      excludeSemantics: true,
      child: Material(
        color: Theme.of(context).colorScheme.surfaceContainer,
        elevation: _elevation,
        borderRadius: BorderRadius.circular(_cornerRadiusPixels),
        child: Padding(
          padding: _badgePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              image,
              Text(label, textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}
