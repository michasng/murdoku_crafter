import 'package:murdoku_crafter/src/domain/index.dart';

/// The text of [segments] without styling.
String segmentsAsText(List<TextSegment> segments) =>
    segments.map((segment) => segment.text).join();
