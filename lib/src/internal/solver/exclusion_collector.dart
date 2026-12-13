import '../../domain/index.dart';
import 'build_deductions.dart';
import 'deduction.dart';

final class ExclusionCollector {
  ExclusionCollector(this.options);

  final CharacterOptions options;

  final Map<int, Set<CellPosition>> _excludedCellsByCharacterId = {};

  final Map<int, Set<int>> _readCharacterIdsByCharacterId = {};

  final Map<int, DeductionText> _textsByCharacterId = {};

  void exclude(
    int characterId,
    Iterable<CellPosition> cells, {
    required List<TextSegment> title,
    required List<TextSegment> subtitle,
    Iterable<int> readCharacterIds = const [],
  }) {
    _excludedCellsByCharacterId
        .putIfAbsent(characterId, () => {})
        .addAll(cells);
    _readCharacterIdsByCharacterId
        .putIfAbsent(characterId, () => {})
        .addAll(readCharacterIds);
    _textsByCharacterId.putIfAbsent(
      characterId,
      () => (title: title, subtitle: subtitle),
    );
  }

  List<Deduction> toDeductions() => buildDeductions(
    options,
    _excludedCellsByCharacterId,
    _readCharacterIdsByCharacterId,
    _textsByCharacterId,
  );
}
