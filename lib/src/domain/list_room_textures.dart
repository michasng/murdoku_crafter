import '../assets/index.dart';
import 'room_texture.dart';

Future<List<RoomTexture>> listRoomTextures(AssetPathSource source) async => [
  for (final name in await listAssetNames(source, RoomTexture.assetFolder))
    RoomTexture(name),
];
