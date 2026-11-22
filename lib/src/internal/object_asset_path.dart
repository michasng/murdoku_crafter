import '../domain/index.dart';

/// The asset path of the picture of [objectType].
String objectAssetPath(ObjectType objectType) =>
    'assets/objects/${objectType.name}.svg';
