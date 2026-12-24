import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'printed_person_cell.dart';

const cardCornerRadiusPoints = 12.0;

class PersonGrid extends StatelessWidget {
  const PersonGrid({super.key, required this.puzzle});

  final Puzzle puzzle;

  @override
  Widget build(BuildContext context) {
    const columnCount = 4;
    final persons = puzzle.persons;
    return Column(
      children: [
        for (var start = 0; start < persons.length; start += columnCount)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var index = start; index < start + columnCount; index++)
                Expanded(
                  child: index < persons.length
                      ? Padding(
                          padding: const EdgeInsets.all(3.0),
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              color: Theme.of(context)
                                  .colorScheme
                                  .secondaryContainer,
                              borderRadius: BorderRadius.circular(
                                cardCornerRadiusPoints,
                              ),
                            ),
                            child: PrintedPersonCell(
                              person: persons[index],
                              persons: persons,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(),
                ),
            ],
          ),
      ],
    );
  }
}
