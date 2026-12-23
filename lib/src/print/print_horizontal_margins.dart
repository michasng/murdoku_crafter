import 'package:material_ui/material_ui.dart';

class PrintHorizontalMargins {
  const PrintHorizontalMargins({
    this.leftCentimeters = defaultCentimeters,
    this.rightCentimeters = defaultCentimeters,
  }) : assert(
         leftCentimeters >= minimumCentimeters &&
             leftCentimeters <= maximumCentimeters,
       ),
       assert(
         rightCentimeters >= minimumCentimeters &&
             rightCentimeters <= maximumCentimeters,
       );

  static const _pointsPerCentimeter = 72.0 / 2.54;

  static const minimumCentimeters = 0.0;

  static const maximumCentimeters = 4.0;

  static const defaultCentimeters = 1.5;

  static const stepCentimeters = 0.1;

  static const divisions = 40;

  static const defaultPoints = defaultCentimeters * _pointsPerCentimeter;

  static const defaultMargins = PrintHorizontalMargins();

  final double leftCentimeters;

  final double rightCentimeters;

  double get leftPoints => leftCentimeters * _pointsPerCentimeter;

  double get rightPoints => rightCentimeters * _pointsPerCentimeter;

  EdgeInsets toEdgeInsets() => EdgeInsets.fromLTRB(
    leftPoints,
    defaultPoints,
    rightPoints,
    defaultPoints,
  );

  PrintHorizontalMargins copyWith({
    double? leftCentimeters,
    double? rightCentimeters,
  }) => PrintHorizontalMargins(
    leftCentimeters: leftCentimeters ?? this.leftCentimeters,
    rightCentimeters: rightCentimeters ?? this.rightCentimeters,
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is PrintHorizontalMargins &&
          other.leftCentimeters == leftCentimeters &&
          other.rightCentimeters == rightCentimeters;

  @override
  int get hashCode => Object.hash(leftCentimeters, rightCentimeters);
}
