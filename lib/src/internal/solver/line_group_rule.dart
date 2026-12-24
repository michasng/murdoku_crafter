import '../../domain/index.dart';
import 'deduction.dart';
import 'deduction_rule.dart';
import 'exclusion_collector.dart';
import 'line_axis.dart';
import 'solver_context.dart';

final class LineGroupRule implements DeductionRule {
  const LineGroupRule(this.axis);

  final LineAxis axis;

  @override
  int get difficultyWeight => 5;

  @override
  List<Deduction> deduce(SolverContext context, PersonOptions options) {
    final personIds = options.keys.toList();
    final lineMasks = [
      for (final personId in personIds)
        (options[personId] ?? {}).fold(
          0,
          (mask, cell) => mask | (1 << axis.indexOf(cell)),
        ),
    ];
    final everyoneMask = (1 << personIds.length) - 1;
    final collector = ExclusionCollector(options);
    for (var groupMask = 1; groupMask < everyoneMask; groupMask++) {
      final groupSize = _countBits(groupMask);
      if (groupSize < 2) continue;
      final members = [
        for (var index = 0; index < personIds.length; index++)
          if (groupMask & (1 << index) != 0) index,
      ];
      final groupLineMask = members.fold(
        0,
        (mask, index) => mask | lineMasks[index],
      );
      if (_countBits(groupLineMask) != groupSize) continue;
      final memberNames = _joinNames([
        for (final index in members) context.nameOf(personIds[index]),
      ]);
      for (var index = 0; index < personIds.length; index++) {
        if (groupMask & (1 << index) != 0) continue;
        final personId = personIds[index];
        collector.exclude(
          personId,
          (options[personId] ?? {}).where(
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
          readPersonIds: [for (final index in members) personIds[index]],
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
