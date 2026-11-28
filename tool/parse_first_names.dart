final _entryPattern = RegExp(r'<dt>(.*?)</dt>', dotAll: true);
final _tagPattern = RegExp(r'<[^>]*>');
final _optionalLetterPattern = RegExp(r'\([^)]*\)');
final _variantSeparatorPattern = RegExp(r'[,;/–]');

/// The first names in a lexikon page's [html]: the entries of the page's
/// name lists, kept when their first letter matches the page's [initial]
/// (case-insensitive), trimmed, de-duplicated and sorted ascending.
///
/// Entries may link names to their detail pages and list spelling variants
/// separated by commas, semicolons, slashes or dashes; letters marked
/// optional in parentheses are dropped.
List<String> parseFirstNames(String html, String initial) {
  final expectedInitial = initial.toLowerCase();
  final names = <String>{};
  for (final Match match in _entryPattern.allMatches(html)) {
    final entryText = (match.group(1) ?? '')
        .replaceAll(_tagPattern, '')
        .replaceAll(_optionalLetterPattern, '');
    for (final candidate in entryText.split(_variantSeparatorPattern)) {
      final name = candidate.trim();
      if (name.isEmpty) continue;
      if (name.substring(0, 1).toLowerCase() != expectedInitial) continue;
      names.add(name);
    }
  }
  return names.toList()..sort();
}
