import '../domain/index.dart';

typedef ObjectLegend = ({
  Map<ObjectType, List<ObjectVariant>> occupiable,
  Map<ObjectType, List<ObjectVariant>> nonOccupiable,
});

// Border objects such as windows are not part of the legend.
ObjectLegend collectObjectLegend(Puzzle puzzle) {
  final usedVariants = <ObjectType, Set<ObjectVariant>>{};
  for (final cell in puzzle.cells) {
    final objectType = cell.objectType;
    final variant = cell.resolvedObjectVariant;
    if (objectType == null || variant == null) continue;
    if (objectType.isBorderObject) continue;
    usedVariants.putIfAbsent(objectType, () => {}).add(variant);
  }
  Map<ObjectType, List<ObjectVariant>> groupBy({required bool occupiable}) => {
    for (final objectType in ObjectType.values)
      if (objectType.isOccupiable == occupiable)
        if (usedVariants[objectType] case final used?)
          objectType: [
            for (final variant in objectType.variants)
              if (used.contains(variant)) variant,
          ],
  };
  return (
    occupiable: groupBy(occupiable: true),
    nonOccupiable: groupBy(occupiable: false),
  );
}
