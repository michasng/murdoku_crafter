import '../domain/index.dart';

/// Reads a condition of one kind from its JSON.
typedef ConditionDecoder = Condition Function(Map<String, Object?> json);

/// The decoder of every kind of condition, keyed by its `type`.
final Map<String, ConditionDecoder> conditionDecoders = {
  OnCondition.typeKey: OnCondition.fromJson,
  BesideCondition.typeKey: BesideCondition.fromJson,
  DirectionCondition.typeKey: DirectionCondition.fromJson,
  InAreaCondition.typeKey: InAreaCondition.fromJson,
  InRowCondition.typeKey: InRowCondition.fromJson,
  InColumnCondition.typeKey: InColumnCondition.fromJson,
  RowWithCondition.typeKey: RowWithCondition.fromJson,
  ColumnWithCondition.typeKey: ColumnWithCondition.fromJson,
  AloneWithCondition.typeKey: AloneWithCondition.fromJson,
  AloneWithCountCondition.typeKey: AloneWithCountCondition.fromJson,
  AtWallCondition.typeKey: AtWallCondition.fromJson,
  InCornerCondition.typeKey: InCornerCondition.fromJson,
  InFrontOfCondition.typeKey: InFrontOfCondition.fromJson,
  WithObjectsCondition.typeKey: WithObjectsCondition.fromJson,
};
