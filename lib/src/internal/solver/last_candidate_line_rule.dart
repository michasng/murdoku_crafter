import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'line_axis.dart';
import 'solver_context.dart';

// Pigeonhole: if persons and candidate lines are equally many, each line
// needs one.
final class LastCandidateLineRule implements DeductionRule {
  const LastCandidateLineRule(this.axis);

  final LineAxis axis;

  @override
  int get difficultyWeight => 3;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) {
    final lineIndices = context.gridFacts.occupiableCells
        .map(axis.indexOf)
        .toSet();
    if (options.length != lineIndices.length) return const [];
    final collector = ExclusionCollector(options);
    for (final lineIndex in lineIndices) {
      final candidateIds = [
        for (final MapEntry(key: personId, value: cells) in options.entries)
          if (cells.any((cell) => axis.indexOf(cell) == lineIndex)) personId,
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
        readPersonIds: options.keys,
      );
    }
    return collector.toDeductions();
  }
}
