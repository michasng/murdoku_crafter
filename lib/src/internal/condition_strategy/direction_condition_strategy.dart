import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

const _referenceToggleId = 'reference';
const _personOptionId = 'person';
const _objectOptionId = 'object';

/// Strategy for cardinal direction conditions relative to one person or one
/// object type.
final class DirectionConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels and flags configured in the central
  /// registry.
  const DirectionConditionStrategy({
    required this.label,
    required this.directionsLabel,
    required this.personLabel,
    required this.objectLabel,
    required this.flags,
  });

  @override
  final String label;

  /// Label for the cardinal directions chip field.
  final String directionsLabel;

  /// Segment and field label for the person reference.
  final String personLabel;

  /// Segment and field label for the object reference.
  final String objectLabel;

  /// Modifier flags for direction conditions.
  final ConditionFlags flags;

  bool _isObjectReference(ConditionFormState state) =>
      state.toggleValue(_referenceToggleId, _personOptionId) == _objectOptionId;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => [
    ConditionToggle(
      id: _referenceToggleId,
      options: [
        ConditionToggleOption(id: _personOptionId, label: personLabel),
        ConditionToggleOption(id: _objectOptionId, label: objectLabel),
      ],
    ),
  ];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => [
    DirectionsField(label: directionsLabel),
    if (_isObjectReference(state))
      ObjectField(label: objectLabel)
    else
      PersonField(label: personLabel),
  ];

  @override
  ConditionFlags flagsFor(ConditionFormState state) => flags;

  @override
  bool accepts(Condition condition) => condition is DirectionCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    DirectionCondition(
      :final directions,
      :final person,
      :final objectType,
      :final isUnique,
    ) =>
      ConditionFormState(
        toggles: {
          _referenceToggleId: objectType != null
              ? _objectOptionId
              : _personOptionId,
        },
        directions: {...directions},
        person: person,
        referencedObjectType: objectType,
        isUnique: isUnique,
      ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    if (state.directions.isEmpty) return null;
    if (_isObjectReference(state)) {
      final objectType = state.referencedObjectType;
      if (objectType == null) return null;
      return DirectionCondition(
        directions: state.directions,
        objectType: objectType,
        isUnique: state.isUnique,
      );
    }
    final person = state.person;
    if (person == null || !context.personOptions.contains(person)) return null;
    return DirectionCondition(
      directions: state.directions,
      person: person,
      isUnique: state.isUnique,
    );
  }
}
