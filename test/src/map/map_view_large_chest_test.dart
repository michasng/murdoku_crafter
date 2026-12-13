import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/map/index.dart';

const _bedroom = RoomDefinition(
  id: 1,
  name: 'Schlafzimmer',
  texture: RoomTexture('bretter_eiche'),
);

Cell _part(ObjectType type, int partIndex) => Cell(
  roomDefinitionId: 1,
  objectType: type,
  objectVariant: type.otherVariants.single,
  objectOrientation: ObjectType.defaultOrientation,
  objectPartIndex: partIndex,
);

void main() {
  group('MapView large chests', () {
    testWidgets('given large chests, then each part is drawn with '
        'nearest-neighbor scaling', (tester) async {
      final puzzle = Puzzle(
        id: 'id',
        name: 'Villa',
        columnCount: 4,
        rowCount: 1,
        cells: [
          _part(ObjectType.chest, 0),
          _part(ObjectType.chest, 1),
          _part(ObjectType.christmasChest, 0),
          _part(ObjectType.christmasChest, 1),
        ],
        roomDefinitions: [_bedroom],
        characters: [],
        status: PuzzleStatus.unchecked,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 500,
              height: 300,
              child: MapView(puzzle: puzzle),
            ),
          ),
        ),
      );

      for (final name in [
        'large_chest_left',
        'large_chest_right',
        'large_christmas_chest_left',
        'large_christmas_chest_right',
      ]) {
        final finder = find.image(AssetImage('assets/objects/$name.png'));
        expect(finder, findsOneWidget);
        expect(tester.widget<Image>(finder).filterQuality, FilterQuality.none);
      }
    });
  });
}
