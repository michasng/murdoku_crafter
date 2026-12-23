import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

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

final class WithObjectsConditionStrategy implements ConditionStrategy {
  const WithObjectsConditionStrategy({
    required this.label,
    required this.sameRoomLabel,
    required this.besideLabel,
    required this.onLabel,
    required this.inFrontOfLabel,
    required this.objectsLabel,
    required this.sameRoomSelectionMode,
    required this.besideSelectionMode,
    required this.onSelectionMode,
    required this.inFrontOfSelectionMode,
    required this.flags,
  });

  static const _relationToggleId = 'relation';
  static const _sameRoomOptionId = 'sameRoom';
  static const _besideOptionId = 'beside';
  static const _onOptionId = 'on';
  static const _inFrontOfOptionId = 'inFrontOf';

  @override
  final String label;

  final String sameRoomLabel;

  final String besideLabel;

  final String onLabel;

  final String inFrontOfLabel;

  final String objectsLabel;

  final MultiSelectMode sameRoomSelectionMode;

  final MultiSelectMode besideSelectionMode;

  final MultiSelectMode onSelectionMode;

  final MultiSelectMode inFrontOfSelectionMode;

  final ConditionFlags flags;

  List<_RelationDescriptor> get _relations => [
    (
      id: _sameRoomOptionId,
      label: sameRoomLabel,
      selectionMode: sameRoomSelectionMode,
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
    final relationId = state.toggleValue(_relationToggleId, _sameRoomOptionId);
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
        toggles: const {_relationToggleId: _sameRoomOptionId},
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
