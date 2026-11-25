import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'line_axis.dart';
import 'solver_context.dart';

const _minimumGroupSize = 2;

const _difficultyWeight = 5;

/// Closes the lines along [axis] to everyone else when a group of N ≥ 2
/// characters can together only use exactly N of them.
final class LineGroupRule implements DeductionRule {
  /// Creates the rule for lines along [axis].
  const LineGroupRule(this.axis);

  /// Whether the rule looks at rows or columns.
  final LineAxis axis;

  @override
  int get difficultyWeight => _difficultyWeight;

  @override
  List<Deduction> deduce(SolverContext context, CharacterOptions options) {
    final characterIds = options.keys.toList();
    final lineMasks = [
      for (final characterId in characterIds)
        (options[characterId] ?? {}).fold(
          0,
          (mask, cell) => mask | (1 << axis.indexOf(cell)),
        ),
    ];
    final everyoneMask = (1 << characterIds.length) - 1;
    final collector = ExclusionCollector(options);
    for (var groupMask = 1; groupMask < everyoneMask; groupMask++) {
      final groupSize = _countBits(groupMask);
      if (groupSize < _minimumGroupSize) continue;
      final members = [
        for (var index = 0; index < characterIds.length; index++)
          if (groupMask & (1 << index) != 0) index,
      ];
      final groupLineMask = members.fold(
        0,
        (mask, index) => mask | lineMasks[index],
      );
      if (_countBits(groupLineMask) != groupSize) continue;
      final memberNames = _joinNames([
        for (final index in members) context.nameOf(characterIds[index]),
      ]);
      for (var index = 0; index < characterIds.length; index++) {
        if (groupMask & (1 << index) != 0) continue;
        final characterId = characterIds[index];
        collector.exclude(
          characterId,
          (options[characterId] ?? {}).where(
            (cell) => groupLineMask & (1 << axis.indexOf(cell)) != 0,
          ),
          title: [
            ...memberNames,
            TextSegment.plain(' belegen ${axis.germanPlural}'),
          ],
          subtitle: [
            ...memberNames,
            TextSegment.plain(
              ' sind $groupSize Personen in $groupSize ${axis.germanPlural}, '
              'also kann niemand anderes in diesen ${axis.germanPlural} sein.',
            ),
          ],
          readCharacterIds: [for (final index in members) characterIds[index]],
        );
      }
    }
    return collector.toDeductions();
  }

  List<TextSegment> _joinNames(List<String> names) => [
    for (final (index, name) in names.indexed) ...[
      if (index > 0)
        TextSegment.plain(index == names.length - 1 ? ' und ' : ', '),
      TextSegment.bold(name),
    ],
  ];

  int _countBits(int mask) {
    var count = 0;
    for (var remaining = mask; remaining != 0; remaining &= remaining - 1) {
      count++;
    }
    return count;
  }
}
