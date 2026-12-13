import 'package:murdoku_crafter/src/domain/index.dart';

String segmentsAsText(List<TextSegment> segments) =>
    segments.map((segment) => segment.text).join();
