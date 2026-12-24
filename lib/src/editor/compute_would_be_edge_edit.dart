import '../domain/index.dart';
import 'tool/index.dart';

Map<CellEdge, ObjectType>? computeWouldBeEdgeEdit(
  Puzzle puzzle,
  EditorTool tool,
  CellEdge edge,
) => switch (tool) {
  ObjectTool(:final objectType) when objectType.isEdgeObject =>
    puzzle.edgeObjects[edge] == objectType
        ? _removeEdgeObject(puzzle.edgeObjects, edge)
        : edge.isAreaEdgeOn(puzzle)
        ? {...puzzle.edgeObjects, edge: objectType}
        : null,
  EraserTool() =>
    puzzle.edgeObjects.containsKey(edge)
        ? _removeEdgeObject(puzzle.edgeObjects, edge)
        : null,
  _ => null,
};

Map<CellEdge, ObjectType> _removeEdgeObject(
  Map<CellEdge, ObjectType> edgeObjects,
  CellEdge edge,
) => {
  for (final entry in edgeObjects.entries)
    if (entry.key != edge) entry.key: entry.value,
};
