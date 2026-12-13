import '../../domain/cardinal_direction.dart';

String describeDirections(Set<CardinalDirection> directions) {
  final vertical = directions.where((direction) => direction.isVertical);
  final horizontal = directions.where((direction) => !direction.isVertical);
  if (vertical.isEmpty || horizontal.isEmpty) {
    return directions.first.germanAdverb;
  }
  return '${vertical.first.germanCompoundPrefix}${horizontal.first.germanAdverb}';
}
