/// A strict cardinal direction relative to another character.
enum CardinalDirection {
  /// Above.
  north(germanName: 'Norden', germanAdverb: 'nördlich'),

  /// Below.
  south(germanName: 'Süden', germanAdverb: 'südlich'),

  /// To the left.
  west(germanName: 'Westen', germanAdverb: 'westlich'),

  /// To the right.
  east(germanName: 'Osten', germanAdverb: 'östlich');

  const CardinalDirection({
    required this.germanName,
    required this.germanAdverb,
  });

  /// The German name, e.g. "Norden".
  final String germanName;

  /// The German adverb as in "nördlich von Bianka".
  final String germanAdverb;
}
