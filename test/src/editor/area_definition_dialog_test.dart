import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:murdoku_crafter/src/domain/index.dart';
import 'package:murdoku_crafter/src/editor/index.dart';
import 'package:murdoku_crafter/src/grid/index.dart';

void main() {
  group('AreaDefinitionDialog', () {
    testWidgets('given an area with an unknown texture, when saved unchanged, '
        'then the default texture is chosen', (tester) async {
      AreaDefinitionSettings? settings;
      await tester.pumpWidget(
        MaterialApp(
          home: AreaTextureCatalogScope(
            textures: const [AreaTexture('sand'), AreaTexture.defaultTexture],
            child: Builder(
              builder: (context) => TextButton(
                onPressed: () async => settings = await showDialog(
                  context: context,
                  builder: (_) => const AreaDefinitionDialog(
                    initialDefinition: AreaDefinition(
                      id: 1,
                      name: 'Flur',
                      texture: AreaTexture('verschwunden'),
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

      expect(settings?.texture, AreaTexture.defaultTexture);
    });
  });
}
