import 'package:material_ui/material_ui.dart';

import 'preview_semantics.dart';

/// The side length of the preview badge's image, in pixels.
const previewBadgeImageSizePixels = 64.0;

const _badgePadding = EdgeInsets.all(12.0);
const _cornerRadiusPixels = 20.0;
const _elevation = 4.0;

/// The compact card of the selection preview: the tool's [image] with its
/// [label] centered below, optionally flanked by interactive [leading] and
/// [trailing] controls.
class PreviewBadgeCard extends StatelessWidget {
  /// Creates the card showing [image] above the centered [label].
  const PreviewBadgeCard({
    super.key,
    required this.image,
    required this.label,
    this.leading,
    this.trailing,
  });

  /// The tool's image, square with [previewBadgeImageSizePixels] side length.
  final Widget image;

  /// The tool's name, shown centered below the image.
  final String label;

  /// Optional interactive control placed to the left of the preview.
  final Widget? leading;

  /// Optional interactive control placed to the right of the preview.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        image,
        Text(label, textAlign: TextAlign.center),
      ],
    );
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainer,
      elevation: _elevation,
      borderRadius: BorderRadius.circular(_cornerRadiusPixels),
      child: Padding(
        padding: _badgePadding,
        child: leading == null && trailing == null
            ? content
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ?leading,
                  PreviewSemantics(label: label, child: content),
                  ?trailing,
                ],
              ),
      ),
    );
  }
}
