import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

const _axisToggleId = 'axis';
const _rowOptionId = 'row';
const _columnOptionId = 'column';
const _modeToggleId = 'mode';
const _numberOptionId = 'number';
const _objectsOptionId = 'objects';

/// Strategy for row and column conditions, either by line number or by objects.
final class LineConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels, selection mode, and flags configured in
  /// the central registry.
  const LineConditionStrategy({
    required this.label,
    required this.rowLabel,
    required this.columnLabel,
    required this.numberLabel,
    required this.objectsLabel,
    required this.objectsSelectionMode,
    required this.numberFlags,
    required this.objectsFlags,
  });

  @override
  final String label;

  /// Segment label for rows.
  final String rowLabel;

  /// Segment label for columns.
  final String columnLabel;

  /// Segment and field label for line numbers.
  final String numberLabel;

  /// Segment and field label for object filters.
  final String objectsLabel;

  /// Multi-select semantics for the objects variant.
  final MultiSelectMode objectsSelectionMode;

  /// Modifier flags for the line-number variant.
  final ConditionFlags numberFlags;

  /// Modifier flags for the objects variant.
  final ConditionFlags objectsFlags;

  bool _isColumn(ConditionFormState state) =>
      state.toggleValue(_axisToggleId, _rowOptionId) == _columnOptionId;

  bool _isObjectsMode(ConditionFormState state) =>
      state.toggleValue(_modeToggleId, _numberOptionId) == _objectsOptionId;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => [
    ConditionToggle(
      id: _axisToggleId,
      options: [
        ConditionToggleOption(id: _rowOptionId, label: rowLabel),
        ConditionToggleOption(id: _columnOptionId, label: columnLabel),
      ],
    ),
    ConditionToggle(
      id: _modeToggleId,
      options: [
        ConditionToggleOption(id: _numberOptionId, label: numberLabel),
        ConditionToggleOption(id: _objectsOptionId, label: objectsLabel),
      ],
    ),
  ];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) {
    if (_isObjectsMode(state)) {
      return [
        ObjectsField(label: objectsLabel, selectionMode: objectsSelectionMode),
      ];
    }
    return [
      LineNumberField(
        label: numberLabel,
        lineCount: _isColumn(state) ? context.columnCount : context.rowCount,
      ),
    ];
  }

  @override
  ConditionFlags flagsFor(ConditionFormState state) =>
      _isObjectsMode(state) ? objectsFlags : numberFlags;

  @override
  bool accepts(Condition condition) =>
      condition is InRowCondition ||
      condition is InColumnCondition ||
      condition is RowWithCondition ||
      condition is ColumnWithCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    InRowCondition(:final row, :final isNegated) => ConditionFormState(
      toggles: const {
        _axisToggleId: _rowOptionId,
        _modeToggleId: _numberOptionId,
      },
      lineIndex: row,
      isNegated: isNegated,
    ),
    InColumnCondition(:final column, :final isNegated) => ConditionFormState(
      toggles: const {
        _axisToggleId: _columnOptionId,
        _modeToggleId: _numberOptionId,
      },
      lineIndex: column,
      isNegated: isNegated,
    ),
    RowWithCondition(:final objectTypes, :final isUnique, :final isNegated) =>
      ConditionFormState(
        toggles: const {
          _axisToggleId: _rowOptionId,
          _modeToggleId: _objectsOptionId,
        },
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    ColumnWithCondition(
      :final objectTypes,
      :final isUnique,
      :final isNegated,
    ) =>
      ConditionFormState(
        toggles: const {
          _axisToggleId: _columnOptionId,
          _modeToggleId: _objectsOptionId,
        },
        objectTypes: {...objectTypes},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    final isColumn = _isColumn(state);
    if (_isObjectsMode(state)) {
      if (state.objectTypes.isEmpty) return null;
      return isColumn
          ? ColumnWithCondition(
              objectTypes: state.objectTypes,
              isUnique: state.isUnique,
              isNegated: state.isNegated,
            )
          : RowWithCondition(
              objectTypes: state.objectTypes,
              isUnique: state.isUnique,
              isNegated: state.isNegated,
            );
    }
    final lineIndex = state.lineIndex;
    final lineCount = isColumn ? context.columnCount : context.rowCount;
    if (lineIndex == null || lineIndex < 0 || lineIndex >= lineCount) {
      return null;
    }
    return isColumn
        ? InColumnCondition(column: lineIndex, isNegated: state.isNegated)
        : InRowCondition(row: lineIndex, isNegated: state.isNegated);
  }
}
