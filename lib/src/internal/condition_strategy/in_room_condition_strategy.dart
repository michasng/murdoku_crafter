import '../../domain/index.dart';
import '../../editor/condition_strategy/index.dart';

/// Strategy for room-membership conditions.
final class InRoomConditionStrategy implements ConditionStrategy {
  /// Creates the strategy with labels, selection mode, and flags configured in
  /// the central registry.
  const InRoomConditionStrategy({
    required this.label,
    required this.roomsLabel,
    required this.selectionMode,
    required this.flags,
  });

  @override
  final String label;

  /// Label for the room multi-select field.
  final String roomsLabel;

  /// Multi-select semantics for rooms.
  final MultiSelectMode selectionMode;

  /// Modifier flags for this condition.
  final ConditionFlags flags;

  @override
  List<ConditionToggle> togglesFor(ConditionFormState state) => const [];

  @override
  List<ConditionField> fieldsFor(
    ConditionFormState state,
    ConditionFormContext context,
  ) => [RoomsField(label: roomsLabel, selectionMode: selectionMode)];

  @override
  ConditionFlags flagsFor(ConditionFormState state) => flags;

  @override
  bool accepts(Condition condition) => condition is InRoomCondition;

  @override
  ConditionFormState readFrom(Condition condition) => switch (condition) {
    InRoomCondition(:final rooms, :final isUnique, :final isNegated) =>
      ConditionFormState(
        roomIds: {for (final room in rooms) room.id},
        isUnique: isUnique,
        isNegated: isNegated,
      ),
    _ => const ConditionFormState(),
  };

  @override
  Condition? build(ConditionFormState state, ConditionFormContext context) {
    final rooms = {
      for (final room in context.roomDefinitions)
        if (state.roomIds.contains(room.id)) RoomReference.of(room),
    };
    if (rooms.isEmpty) return null;
    return InRoomCondition(
      rooms: rooms,
      isUnique: state.isUnique,
      isNegated: state.isNegated,
    );
  }
}
