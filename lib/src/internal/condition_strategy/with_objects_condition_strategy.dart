import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

const _relationToggleId = 'relation';
const _sameAreaOptionId = 'sameArea';
const _besideOptionId = 'beside';
const _onOptionId = 'on';
const _inFrontOfOptionId = 'inFrontOf';

typedef _ConditionBuilder = Condition Function({
  required Set<ObjectType> objectTypes,
  required bool isUnique,
  required bool isNegated,
});

typedef _RelationDescriptor = ({
  String id,
  String label,
  MultiSelectMode selectionMode,
  ObjectTypeFilter filter,
  _ConditionBuilder buildCondition,
});

/// Strategy for object-based placement conditions: in the same area, beside,
/// on occupiable objects, or in front of border objects.
final class WithObjectsConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels, selection modes, and flags configured in
  /// the central registry.
  const WithObjectsConditionStrategy({
    required this.label,
    required this.sameAreaLabel,
    required this.besideLabel,
    required this.onLabel,
    required this.inFrontOfLabel,
    required this.objectsLabel,
    required this.sameAreaSelectionMode,
    required this.besideSelectionMode,
    required this.onSelectionMode,
    required this.inFrontOfSelectionMode,
    required this.flags,
  });

  @override
  final String label;

  /// Segment label for the same-area variant.
  final String sameAreaLabel;

  /// Segment label for the beside variant.
  final String besideLabel;

  /// Segment label for the on-occupiable-object variant.
  final String onLabel;

  /// Segment label for the in-front-of-border-object variant.
  final String inFrontOfLabel;

  /// Label for the objects multi-select field.
  final String objectsLabel;

  /// Multi-select semantics for the same-area variant.
  final MultiSelectMode sameAreaSelectionMode;

  /// Multi-select semantics for the beside variant.
  final MultiSelectMode besideSelectionMode;

  /// Multi-select semantics for the on variant.
  final MultiSelectMode onSelectionMode;

  /// Multi-select semantics for the in-front-of variant.
  final MultiSelectMode inFrontOfSelectionMode;

  /// Modifier flags for object-relation conditions.
  final ConditionFlags flags;

  List<_RelationDescriptor> get _relations => [
    (
      id: _sameAreaOptionId,
      label: sameAreaLabel,
      selectionMode: sameAreaSelectionMode,
      filter: ObjectTypeFilter.all,
      buildCondition: WithObjectsCondition.new,
    ),
    (
      id: _besideOptionId,
      label: besideLabel,
      selectionMode: besideSelectionMode,
      filter: ObjectTypeFilter.cellObjectsOnly,
      buildCondition: BesideCondition.new,
    ),
    (
      id: _onOptionId,
      label: onLabel,
      selectionMode: onSelectionMode,
      filter: ObjectTypeFilter.occupiableOnly,
      buildCondition: OnCondition.new,
    ),
    (
      id: _inFrontOfOptionId,
      label: inFrontOfLabel,
      selectionMode: inFrontOfSelectionMode,
      filter: ObjectTypeFilter.borderObjectsOnly,
      buildCondition: InFrontOfCondition.new,
    ),
  ];

  _RelationDescriptor _descriptorFor(ConditionFormState state) {
    final relationId = state.toggleValue(_relationToggleId, _sameAreaOptionId);
    final relations = _relations;
    for (final relation in relations) {
      if (relation.id == relationId) return relation;
    }
    return relations.first;
  }

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => [
    ConditionToggle(
      id: _relationToggleId,
      options: [
        for (final relation in _relations)
          ConditionToggleOption(id: relation.id, label: relation.label),
      ],
    ),
  ];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) {
    final relation = _descriptorFor(state);
    return [
      ObjectsField(
        label: objectsLabel,
        selectionMode: relation.selectionMode,
        filter: relation.filter,
      ),
    ];
  }

  @override
  ConditionFlags flagsFor(ConditionFormState state) => flags;

  @override
  bool accepts(Condition condition) =>
      condition is WithObjectsCondition ||
      condition is BesideCondition ||
      condition is OnCondition ||
      condition is InFrontOfCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    WithObjectsCondition(
      :final objectTypes,
      :final isUnique,
      :final isNegated,
    ) =>
      ConditionFormState(
        toggles: const {_relationToggleId: _sameAreaOptionId},
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    BesideCondition(:final objectTypes, :final isUnique, :final isNegated) =>
      ConditionFormState(
        toggles: const {_relationToggleId: _besideOptionId},
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    OnCondition(:final objectTypes, :final isUnique, :final isNegated) =>
      ConditionFormState(
        toggles: const {_relationToggleId: _onOptionId},
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    InFrontOfCondition(:final objectTypes, :final isUnique, :final isNegated) =>
      ConditionFormState(
        toggles: const {_relationToggleId: _inFrontOfOptionId},
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    final relation = _descriptorFor(state);
    final objectTypes = {
      for (final type in state.objectTypes)
        if (relation.filter.matches(type)) type,
    };
    if (objectTypes.isEmpty) return null;
    return relation.buildCondition(
      objectTypes: objectTypes,
      isUnique: state.isUnique,
      isNegated: state.isNegated,
    );
  }
}
