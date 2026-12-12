import '../assets/index.dart';
import 'room_texture.dart';

/// The textures found in the rooms folder of [source], sorted alphabetically.
Future<List<RoomTexture>> listRoomTextures(AssetPathSource source) async => [
  for (final name in await listAssetNames(source, RoomTexture.assetFolder))
    RoomTexture(name),
];
