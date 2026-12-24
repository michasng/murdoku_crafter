import '../domain/index.dart';

typedef ConditionDecoder = Condition Function(Map<String, Object?> json);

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
  AtAreaEdgeCondition.typeKey: AtAreaEdgeCondition.fromJson,
  InAreaCornerCondition.typeKey: InAreaCornerCondition.fromJson,
  InFrontOfCondition.typeKey: InFrontOfCondition.fromJson,
  WithObjectsCondition.typeKey: WithObjectsCondition.fromJson,
};
