import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

const _modeToggleId = 'mode';
const _countOptionId = 'count';
const _personsOptionId = 'persons';

/// Strategy for being alone in an area with a count of other persons or with
/// specific persons.
final class AloneWithConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels, selection mode, and flags configured in
  /// the central registry.
  const AloneWithConditionStrategy({
    required this.label,
    required this.countLabel,
    required this.personsLabel,
    required this.otherPersonCountLabel,
    required this.personsSelectionMode,
    required this.countFlags,
    required this.personsFlags,
  });

  @override
  final String label;

  /// Segment label for the count variant.
  final String countLabel;

  /// Segment and field label for the persons variant.
  final String personsLabel;

  /// Dropdown label for the number of other persons.
  final String otherPersonCountLabel;

  /// Multi-select semantics for the persons variant.
  final MultiSelectMode personsSelectionMode;

  /// Modifier flags for the count variant.
  final ConditionFlags countFlags;

  /// Modifier flags for the persons variant.
  final ConditionFlags personsFlags;

  bool _isPersonsMode(ConditionFormState state) =>
      state.toggleValue(_modeToggleId, _countOptionId) == _personsOptionId;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => [
    ConditionToggle(
      id: _modeToggleId,
      options: [
        ConditionToggleOption(id: _countOptionId, label: countLabel),
        ConditionToggleOption(id: _personsOptionId, label: personsLabel),
      ],
    ),
  ];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => _isPersonsMode(state)
      ? [PersonsField(label: personsLabel, selectionMode: personsSelectionMode)]
      : [OtherPersonCountField(label: otherPersonCountLabel)];

  @override
  ConditionFlags flagsFor(ConditionFormState state) =>
      _isPersonsMode(state) ? personsFlags : countFlags;

  @override
  bool accepts(Condition condition) =>
      condition is AloneWithCountCondition || condition is AloneWithCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    AloneWithCountCondition(:final count, :final isUnique, :final isNegated) =>
      ConditionFormState(
        toggles: const {_modeToggleId: _countOptionId},
        otherPersonCount: count,
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    AloneWithCondition(:final persons, :final isNegated) => ConditionFormState(
      toggles: const {_modeToggleId: _personsOptionId},
      persons: {...persons},
      isNegated: isNegated,
    ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    if (_isPersonsMode(state)) {
      final validPersons = [
        for (final person in context.personOptions)
          if (state.persons.contains(person)) person,
      ];
      if (validPersons.isEmpty) return null;
      return AloneWithCondition(
        persons: validPersons,
        isNegated: state.isNegated,
      );
    }
    final maxCount = context.otherCharacters.length;
    final count = state.otherPersonCount.clamp(0, maxCount);
    return AloneWithCountCondition(
      count: count,
      isUnique: state.isUnique,
      isNegated: state.isNegated,
    );
  }
}
