const _wordSeparator = '_';

/// Turns an asset name like `bretter_eiche` into `Bretter Eiche`.
String formatAssetName(String name) => name
    .split(_wordSeparator)
    .where((word) => word.isNotEmpty)
    .map((word) => word[0].toUpperCase() + word.substring(1))
    .join(' ');
