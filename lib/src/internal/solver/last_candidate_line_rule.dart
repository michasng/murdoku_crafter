import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'line_axis.dart';
import 'solver_context.dart';

const _difficultyWeight = 3;

/// When there are as many characters as lines along [axis] with occupiable
/// cells, every such line needs a character; a line only one character can
/// still use must hold that character.
final class LastCandidateLineRule implements DeductionRule {
  /// Creates the rule for lines along [axis].
  const LastCandidateLineRule(this.axis);

  /// Whether the rule looks at rows or columns.
  final LineAxis axis;

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final lineIndices = context.mapFacts.occupiableCells
        .map(axis.indexOf)
        .toSet();
    if (options.length != lineIndices.length) return const [];
    final collector = ExclusionCollector(options);
    for (final lineIndex in lineIndices) {
      final candidateIds = [
        for (final MapEntry(key: characterId, value: cells) in options.entries)
          if (cells.any((cell) => axis.indexOf(cell) == lineIndex)) characterId,
      ];
      if (candidateIds.length != 1) continue;
      final candidateId = candidateIds.single;
      final candidateName = context.nameOf(candidateId);
      final lineName = '${axis.germanSingular} ${lineIndex + 1}';
      collector.exclude(
        candidateId,
        (options[candidateId] ?? {}).where(
          (cell) => axis.indexOf(cell) != lineIndex,
        ),
        title: [
          TextSegment.bold(candidateName),
          const TextSegment.plain(' war in '),
          TextSegment.bold(lineName),
        ],
        subtitle: [
          const TextSegment.plain('Nur '),
          TextSegment.bold(candidateName),
          TextSegment.plain(' kann in $lineName sein.'),
        ],
        readCharacterIds: options.keys,
      );
    }
    return collector.toDeductions();
  }
}
