import '../../domain/index.dart';

/// Current input values held by the condition form.
final class ConditionFormState {
  /// Creates a form state snapshot.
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

  /// Active option id for each toggle group, keyed by toggle id.
  final Map<String, String> toggles;

  /// Chosen object types in multi-select object fields.
  final Set<ObjectType> objectTypes;

  /// Chosen area definition ids in multi-select area fields.
  final Set<int> areaIds;

  /// Chosen cardinal directions.
  final Set<CardinalDirection> directions;

  /// Chosen person references in multi-select person fields.
  final Set<PersonReference> persons;

  /// Chosen person reference in single-select person fields.
  final PersonReference? person;

  /// Chosen object type in single-select object fields.
  final ObjectType? referencedObjectType;

  /// Zero-based row or column index.
  final int? lineIndex;

  /// Number of other persons in the area.
  final int otherPersonCount;

  /// Whether "Einzigartig" is turned on.
  final bool isUnique;

  /// Whether "Nicht" is turned on.
  final bool isNegated;

  /// Returns the selected option id for [toggleId], or [fallback] if unset.
  String toggleValue(String toggleId, String fallback) =>
      toggles[toggleId] ?? fallback;

  /// Returns a copy with [toggleId] set to [optionId].
  ConditionFormState withToggle(String toggleId, String optionId) =>
      copyWith(toggles: {...toggles, toggleId: optionId});

  /// Returns a copy with the specified fields replaced.
  ConditionFormState copyWith({
    Map<String, String>? toggles,
    Set<ObjectType>? objectTypes,
    Set<int>? areaIds,
    Set<CardinalDirection>? directions,
    Set<PersonReference>? persons,
    PersonReference? person,
    bool clearPerson = false,
    ObjectType? referencedObjectType,
    bool clearReferencedObjectType = false,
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
    person: clearPerson ? null : (person ?? this.person),
    referencedObjectType: clearReferencedObjectType
        ? null
        : (referencedObjectType ?? this.referencedObjectType),
    lineIndex: clearLineIndex ? null : (lineIndex ?? this.lineIndex),
    otherPersonCount: otherPersonCount ?? this.otherPersonCount,
    isUnique: isUnique ?? this.isUnique,
    isNegated: isNegated ?? this.isNegated,
  );
}
