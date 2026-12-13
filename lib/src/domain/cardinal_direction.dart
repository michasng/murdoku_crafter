enum CardinalDirection {
  north(
    germanName: 'Norden',
    germanAdverb: 'nördlich',
    germanCompoundPrefix: 'nord',
  ),

  south(
    germanName: 'Süden',
    germanAdverb: 'südlich',
    germanCompoundPrefix: 'süd',
  ),

  west(
    germanName: 'Westen',
    germanAdverb: 'westlich',
    germanCompoundPrefix: 'west',
  ),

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

  CardinalDirection get opposite => switch (this) {
    north => south,
    south => north,
    west => east,
    east => west,
  };

  CardinalDirection get rotatedClockwise => switch (this) {
    north => east,
    east => south,
    south => west,
    west => north,
  };

  CardinalDirection get rotatedCounterClockwise => switch (this) {
    north => west,
    west => south,
    south => east,
    east => north,
  };

  final String germanName;

  final String germanCompoundPrefix;

  bool get isVertical => this == north || this == south;

  final String germanAdverb;
}
