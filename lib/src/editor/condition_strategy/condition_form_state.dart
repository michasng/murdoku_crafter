import '../../domain/index.dart';

final class ConditionFormState {
  const ConditionFormState({
    this.toggles = const {},
    this.objectTypes = const {},
    this.areaIds = const {},
    this.directions = const {},
    this.persons = const {},
    this.person,
    this.referencedObjectType,
    this.lineIndex,
    this.otherPersonCount = 0,
    this.isUnique = false,
    this.isNegated = false,
  });

  final Map<String, String> toggles;

  final Set<ObjectType> objectTypes;

  final Set<int> areaIds;

  final Set<CardinalDirection> directions;

  final Set<PersonReference> persons;

  final PersonReference? person;

  final ObjectType? referencedObjectType;

  final int? lineIndex;

  final int otherPersonCount;

  final bool isUnique;

  final bool isNegated;

  String toggleValue(String toggleId, String fallback) =>
      toggles[toggleId] ?? fallback;

  ConditionFormState withToggle(String toggleId, String optionId) =>
      copyWith(toggles: {...toggles, toggleId: optionId});

  ConditionFormState copyWith({
    Map<String, String>? toggles,
    Set<ObjectType>? objectTypes,
    Set<int>? areaIds,
    Set<CardinalDirection>? directions,
    Set<PersonReference>? persons,
    PersonReference? person,
    ObjectType? referencedObjectType,
    int? lineIndex,
    bool clearLineIndex = false,
    int? otherPersonCount,
    bool? isUnique,
    bool? isNegated,
  }) => ConditionFormState(
    toggles: toggles ?? this.toggles,
    objectTypes: objectTypes ?? this.objectTypes,
    areaIds: areaIds ?? this.areaIds,
    directions: directions ?? this.directions,
    persons: persons ?? this.persons,
    person: person ?? this.person,
    referencedObjectType: referencedObjectType ?? this.referencedObjectType,
    lineIndex: clearLineIndex ? null : (lineIndex ?? this.lineIndex),
    otherPersonCount: otherPersonCount ?? this.otherPersonCount,
    isUnique: isUnique ?? this.isUnique,
    isNegated: isNegated ?? this.isNegated,
  );
}
