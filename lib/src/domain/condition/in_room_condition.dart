import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/join_german_segments.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../grid_facts.dart';
import '../room.dart';
import 'condition.dart';
import 'room_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

final class InRoomCondition extends Condition {
  const InRoomCondition({
    required this.rooms,
    required super.isUnique,
    required super.isNegated,
  });

  // Stable, because saved puzzles store this key.
  static const typeKey = 'inRoom';

  factory InRoomCondition.fromJson(Map<String, Object?> json) {
    if (json case {
      'rooms': final List<Object?> rooms,
      'isUnique': final bool isUnique,
      'isNegated': final bool isNegated,
    }) {
      return InRoomCondition(
        rooms: rooms.map(RoomReference.fromJson).toSet(),
        isUnique: isUnique,
        isNegated: isNegated,
      );
    }
    throw const FormatException('Not an in room condition');
  }

  final Set<RoomReference> rooms;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedRoomIds => {for (final room in rooms) room.id};

  @override
  InRoomCondition withRoomsSynced(List<Room> currentRooms) => InRoomCondition(
    rooms: {
      for (final reference in rooms)
        currentRooms
                .where((room) => room.id == reference.id)
                .map(RoomReference.of)
                .firstOrNull ??
            reference,
    },
    isUnique: isUnique,
    isNegated: isNegated,
  );

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required GridFacts mapFacts,
    required CharacterOptions options,
  }) =>
      Truth.of(referencedRoomIds.contains(mapFacts.puzzle.cellAt(cell).roomId));

  @override
  List<TextSegment> describe({
    required Character owner,
    required List<Character> characters,
  }) => describeSentence(
    ownerGender: owner.gender,
    isUnique: isUnique,
    isNegated: isNegated,
    predicate: joinGermanSegments([
      for (final room in rooms)
        [
          TextSegment.plain('${room.gender.locativePreposition} '),
          TextSegment.bold(room.name),
        ],
    ], conjunction: 'oder'),
  );

  @override
  Map<String, Object?> toJson() => {
    'type': typeKey,
    'rooms': [for (final room in rooms) room.toJson()],
    'isUnique': isUnique,
    'isNegated': isNegated,
  };

  @override
  bool operator ==(Object other) =>
      other is InRoomCondition &&
      const SetEquality<RoomReference>().equals(other.rooms, rooms) &&
      other.isUnique == isUnique &&
      other.isNegated == isNegated;

  @override
  int get hashCode => Object.hash(
    InRoomCondition,
    const SetEquality<RoomReference>().hash(rooms),
    isUnique,
    isNegated,
  );
}
