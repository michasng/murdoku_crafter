import '../../editor/condition_strategy/index.dart';
import 'alone_with_condition_strategy.dart';
import 'at_area_edge_condition_strategy.dart';
import 'direction_condition_strategy.dart';
import 'in_area_condition_strategy.dart';
import 'in_area_corner_condition_strategy.dart';
import 'line_condition_strategy.dart';
import 'with_objects_condition_strategy.dart';

// Order here is the order offered in the clue editor.
const List<ConditionStrategy> conditionStrategies = [
  LineConditionStrategy(
    label: 'Zeile / Spalte',
    rowLabel: 'Zeile',
    columnLabel: 'Spalte',
    numberLabel: 'Nummer',
    objectsLabel: 'Objekte',
    objectsSelectionMode: MultiSelectMode.all,
    numberFlags: ConditionFlags(canBeUnique: false, canBeNegated: true),
    objectsFlags: ConditionFlags(canBeUnique: true, canBeNegated: true),
  ),
  InAreaConditionStrategy(
    label: 'In Bereichen',
    areasLabel: 'Bereiche',
    selectionMode: MultiSelectMode.one,
    flags: ConditionFlags(canBeUnique: true, canBeNegated: true),
  ),
  WithObjectsConditionStrategy(
    label: 'Mit Objekten',
    sameAreaLabel: 'Im gleichen Bereich',
    besideLabel: 'Neben',
    onLabel: 'Auf',
    inFrontOfLabel: 'Vor',
    objectsLabel: 'Objekte',
    sameAreaSelectionMode: MultiSelectMode.all,
    besideSelectionMode: MultiSelectMode.all,
    onSelectionMode: MultiSelectMode.one,
    inFrontOfSelectionMode: MultiSelectMode.all,
    flags: ConditionFlags(canBeUnique: true, canBeNegated: true),
  ),
  AloneWithConditionStrategy(
    label: 'Allein mit',
    countLabel: 'Anzahl',
    personsLabel: 'Personen',
    otherPersonCountLabel: 'Andere Personen',
    personsSelectionMode: MultiSelectMode.all,
    countFlags: ConditionFlags(
      canBeUnique: true,
      canBeNegated: true,
      canBeUniqueAndNegated: false,
    ),
    personsFlags: ConditionFlags(canBeUnique: false, canBeNegated: true),
  ),
  DirectionConditionStrategy(
    label: 'Himmelsrichtung',
    directionsLabel: 'Himmelsrichtung',
    personLabel: 'Person',
    objectLabel: 'Objekt',
    flags: ConditionFlags(canBeUnique: true, canBeNegated: false),
  ),
  AtAreaEdgeConditionStrategy(
    label: 'Am Rand eines Bereichs',
    flags: ConditionFlags(canBeUnique: true, canBeNegated: true),
  ),
  InAreaCornerConditionStrategy(
    label: 'In einer Ecke eines Bereichs',
    flags: ConditionFlags(canBeUnique: true, canBeNegated: true),
  ),
];
