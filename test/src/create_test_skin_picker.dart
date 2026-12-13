import 'package:murdoku_crafter/src/domain/index.dart';

import 'random_stub.dart';

SkinPicker createTestSkinPicker() =>
    SkinPicker(random: RandomStub(0), skins: const []);
