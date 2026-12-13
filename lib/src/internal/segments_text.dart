import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';

class SegmentsText extends StatelessWidget {
  const SegmentsText(this.segments, {super.key});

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
