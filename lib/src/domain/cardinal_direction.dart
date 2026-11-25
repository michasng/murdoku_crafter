/// A strict cardinal direction relative to another character.
enum CardinalDirection {
  /// Above.
  north(
    germanName: 'Norden',
    germanAdverb: 'nördlich',
    germanCompoundPrefix: 'nord',
  ),

  /// Below.
  south(
    germanName: 'Süden',
    germanAdverb: 'südlich',
    germanCompoundPrefix: 'süd',
  ),

  /// To the left.
  west(
    germanName: 'Westen',
    germanAdverb: 'westlich',
    germanCompoundPrefix: 'west',
  ),

  /// To the right.
  east(
    germanName: 'Osten',
    germanAdverb: 'östlich',
    germanCompoundPrefix: 'ost',
  );

  const CardinalDirection({
    required this.germanName,
    required this.germanAdverb,
    required this.germanCompoundPrefix,
  });

  /// The direction pointing the other way.
  CardinalDirection get opposite => switch (this) {
    north => south,
    south => north,
    west => east,
    east => west,
  };

  /// The German name, e.g. "Norden".
  final String germanName;

  /// The German prefix of combined adverbs, e.g. "nord" in "nordöstlich".
  final String germanCompoundPrefix;

  /// Whether this is [north] or [south].
  bool get isVertical => this == north || this == south;

  /// The German adverb as in "nördlich von Bianka".
  final String germanAdverb;
}
