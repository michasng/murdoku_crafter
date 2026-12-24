import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

void main() {
  group('RoomDefinitionDialog', () {
    testWidgets('given a room with an unknown texture, when saved unchanged, '
        'then the default texture is chosen', (tester) async {
      RoomDefinitionSettings? settings;
      await tester.pumpWidget(
        MaterialApp(
          home: RoomTextureCatalogScope(
            textures: const [RoomTexture('sand'), RoomTexture.defaultTexture],
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () async => settings = await showDialog(
                  context: context,
                  builder: (_) => const RoomDefinitionDialog(
                    initialDefinition: RoomDefinition(
                      id: 1,
                      name: 'Flur',
                      texture: RoomTexture('verschwunden'),
                      gender: GrammaticalGender.masculine,
                    ),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();

      expect(settings?.texture, RoomTexture.defaultTexture);
    });
  });
}
