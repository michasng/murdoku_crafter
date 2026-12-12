import 'package:collection/collection.dart';

import '../../internal/condition/describe_sentence.dart';
import '../../internal/condition/join_german_segments.dart';
import '../cell_position.dart';
import '../character.dart';
import '../character_options.dart';
import '../map_facts.dart';
import '../room_definition.dart';
import 'condition.dart';
import 'room_reference.dart';
import 'text_segment.dart';
import 'truth.dart';

/// In one of several rooms ("in").
final class InRoomCondition extends Condition {
  /// Creates the condition.
  const InRoomCondition({
    required this.rooms,
    required super.isUnique,
    required super.isNegated,
  });

  /// The key of this kind in saved puzzles.
  static const typeKey = 'inRoom';

  /// Creates the condition from [json] as written by [toJson]; throws a
  /// [FormatException] if it does not describe one.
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

  /// The rooms of which the character is in one.
  final Set<RoomReference> rooms;

  @override
  String get type => typeKey;

  @override
  Set<int> get referencedRoomIds => {for (final room in rooms) room.id};

  @override
  InRoomCondition withRoomRenamed(RoomDefinition room) => InRoomCondition(
    rooms: {
      for (final reference in rooms)
        reference.id == room.id ? RoomReference.of(room) : reference,
    },
    isUnique: isUnique,
    isNegated: isNegated,
  );

  @override
  Truth evaluateAffirmative({
    required Character owner,
    required CellPosition cell,
    required MapFacts mapFacts,
    required CharacterOptions options,
  }) => Truth.of(
    referencedRoomIds.contains(mapFacts.puzzle.cellAt(cell).roomDefinitionId),
  );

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
