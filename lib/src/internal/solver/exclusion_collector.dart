import '../../domain/index.dart';
import 'build_deductions.dart';
import 'deduction.dart';

/// Gathers the cells a rule rules out per character and turns them into
/// deductions.
final class ExclusionCollector {
  /// Creates a collector for the characters with [options].
  ExclusionCollector(this.options);

  /// The cells each character can still be on.
  final CharacterOptions options;

  final Map<int, Set<CellPosition>> _excludedCellsByCharacterId = {};

  final Map<int, Set<int>> _readCharacterIdsByCharacterId = {};

  final Map<int, DeductionText> _textsByCharacterId = {};

  /// Rules out [cells] for the character with [characterId], explained by
  /// [title] and [subtitle] unless an earlier call already explained it, having
  /// read the options of [readCharacterIds].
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

  /// One deduction per character that loses at least one option.
  List<Deduction> toDeductions() => buildDeductions(
    options,
    _excludedCellsByCharacterId,
    _readCharacterIdsByCharacterId,
    _textsByCharacterId,
  );
}
