import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

/// Text made of plain and bold [segments].
class SegmentsText extends StatelessWidget {
  /// Creates the text of [segments].
  const SegmentsText(this.segments, {super.key});

  /// The pieces of text shown one after another.
  final List<TextSegment> segments;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        for (final segment in segments)
          TextSpan(
            text: segment.text,
            style: segment.isBold
                ? const TextStyle(fontWeight: FontWeight.bold)
                : null,
          ),
      ],
    ),
  );
}
