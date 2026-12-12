import '../../domain/index.dart';

/// Current input values held by the condition form.
final class ConditionFormState {
  /// Creates a form state snapshot.
  const ConditionFormState({
    this.toggles = const {},
    this.objectTypes = const {},
    this.roomIds = const {},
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

  /// Chosen room definition ids in multi-select room fields.
  final Set<int> roomIds;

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

  /// Number of other persons in the room.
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
    Set<int>? roomIds,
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
    roomIds: roomIds ?? this.roomIds,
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
