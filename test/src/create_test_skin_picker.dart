import 'package:murdoku_crafter/src/domain/index.dart';

import 'random_stub.dart';

/// A picker without skins, so every new person wears the default skin.
SkinPicker createTestSkinPicker() =>
    SkinPicker(random: RandomStub(0), skins: const []);
