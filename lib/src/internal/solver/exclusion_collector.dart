import '../../domain/index.dart';
import '../../solver/condition_reference.dart';
import 'build_deductions.dart';
import 'deduction.dart';

final class ExclusionCollector {
  ExclusionCollector(this.options);

  final PersonOptions options;

  final Map<int, Set<CellPosition>> _excludedCellsByPersonId = {};

  final Map<int, Set<int>> _readPersonIdsByPersonId = {};

  final Map<int, Set<ConditionReference>> _sourceConditionsByPersonId = {};

  final Map<int, DeductionText> _textsByPersonId = {};

  void exclude(
    int personId,
    Iterable<CellPosition> cells, {
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
    Iterable<int> readPersonIds = const [],
    Iterable<ConditionReference> sourceConditions = const [],
  }) {
    _excludedCellsByPersonId.putIfAbsent(personId, () => {}).addAll(cells);
    _readPersonIdsByPersonId
        .putIfAbsent(personId, () => {})
        .addAll(readPersonIds);
    _sourceConditionsByPersonId
        .putIfAbsent(personId, () => {})
        .addAll(sourceConditions);
    _textsByPersonId.putIfAbsent(
      personId,
      () => (title: title, subtitle: subtitle),
    );
  }

  List<Deduction> toDeductions() => buildDeductions(
    options,
    _excludedCellsByPersonId,
    _readPersonIdsByPersonId,
    _textsByPersonId,
    sourceConditionsByPersonId: _sourceConditionsByPersonId,
  );
}
