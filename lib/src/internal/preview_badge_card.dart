import 'package:material_ui/material_ui.dart';

import 'preview_semantics.dart';

const previewBadgeImageSizePixels = 64.0;

class PreviewBadgeCard extends StatelessWidget {
  const PreviewBadgeCard({
    super.key,
    required this.image,
    required this.label,
    this.leading,
    this.trailing,
  });

  final Widget image;

  final String label;

  final Widget? leading;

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
      elevation: 4.0,
      borderRadius: BorderRadius.circular(20.0),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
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
