/// The value of [values] named [name]; throws a [FormatException] if there is
/// none.
T decodeEnum<T extends Enum>(List<T> values, String name) =>
    values.asNameMap()[name] ??
    (throw FormatException('Unknown ${T.toString()} "$name"'));
