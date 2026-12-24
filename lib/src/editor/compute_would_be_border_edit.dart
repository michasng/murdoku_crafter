import '../domain/index.dart';
import 'tool/index.dart';

Map<BorderEdge, ObjectType>? computeWouldBeBorderEdit(
  Puzzle puzzle,
  EditorTool tool,
  BorderEdge edge,
) => switch (tool) {
  ObjectTool(:final objectType) when objectType.isEdgeObject =>
    puzzle.edgeObjects[edge] == objectType
        ? _removeEdgeObject(puzzle.edgeObjects, edge)
        : edge.isWallOn(puzzle)
        ? {...puzzle.edgeObjects, edge: objectType}
        : null,
  EraserTool() =>
    puzzle.edgeObjects.containsKey(edge)
        ? _removeEdgeObject(puzzle.edgeObjects, edge)
        : null,
  _ => null,
};

Map<BorderEdge, ObjectType> _removeEdgeObject(
  Map<BorderEdge, ObjectType> edgeObjects,
  BorderEdge edge,
) => {
  for (final entry in edgeObjects.entries)
    if (entry.key != edge) entry.key: entry.value,
};
