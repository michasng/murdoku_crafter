import '../domain/index.dart';
import 'tool/index.dart';

Map<BorderEdge, ObjectType>? computeWouldBeBorderEdit(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) => switch (tool) {
  ObjectTool(:final objectType) when objectType.isBorderObject =>
    puzzle.borderObjects[edge] == objectType
        ? _withoutBorderObject(puzzle.borderObjects, edge)
        : edge.isWallOn(puzzle)
        ? {...puzzle.borderObjects, edge: objectType}
        : null,
  EraserTool() =>
    puzzle.borderObjects.containsKey(edge)
        ? _withoutBorderObject(puzzle.borderObjects, edge)
        : null,
  _ => null,
};

Map<BorderEdge, ObjectType> _withoutBorderObject(
  Map<BorderEdge, ObjectType> borderObjects,
  BorderEdge edge,
) => {
  for (final entry in borderObjects.entries)
    if (entry.key != edge) entry.key: entry.value,
};
