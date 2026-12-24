import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';
import 'package:murdoku_crafter/src/internal/object_part_asset_path.dart';

import '../multi_cell_variant_of.dart';

Cell _part(ObjectType type, int partIndex) => Cell(
  roomDefinitionId: 1,
  roomId: 1,
  objectType: type,
  objectVariant: multiCellVariantOf(type),
  objectOrientation: ObjectType.defaultOrientation,
  objectPartIndex: partIndex,
);

void main() {
  group('PuzzleGridView large chests', () {
    testWidgets('given large chests, then each part is drawn with '
        'nearest-neighbor scaling', (tester) async {
      const chestTypes = [ObjectType.chest, ObjectType.christmasChest];
      final puzzle = Puzzle(
        id: 'id',
        name: 'Villa',
        columnCount: 4,
        rowCount: 1,
        cells: [
          for (final type in chestTypes)
            for (var partIndex = 0; partIndex < 2; partIndex++)
              _part(type, partIndex),
        ],
        roomDefinitions: const [
          RoomDefinition(
            id: 1,
            name: 'Schlafzimmer',
            texture: RoomTexture('bretter_eiche'),
          ),
        ],
        characters: [],
        status: PuzzleStatus.unchecked,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: SizedBox(
              width: 500,
              height: 300,
              child: PuzzleGridView(puzzle: puzzle),
            ),
          ),
        ),
      );

      for (final type in chestTypes) {
        for (var partIndex = 0; partIndex < 2; partIndex++) {
          final path = objectPartAssetPath(
            type,
            multiCellVariantOf(type),
            ObjectType.defaultOrientation,
            partIndex,
          );
          final finder = find.image(AssetImage(path));
          expect(finder, findsOneWidget);
          expect(
            tester.widget<Image>(finder).filterQuality,
            FilterQuality.none,
          );
        }
      }
    });
  });
}
