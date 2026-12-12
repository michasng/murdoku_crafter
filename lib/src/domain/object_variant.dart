/// A purely visual alternative appearance of an object type.
final class ObjectVariant {
  /// Creates the variant identified by [id], the base name of its PNG texture.
  const ObjectVariant(this.id);

  /// The stable identifier, serialized in saved puzzles.
  final String id;

  @override
  bool operator ==(Object other) => other is ObjectVariant && other.id == id;

  @override
  int get hashCode => id.hashCode;
}
