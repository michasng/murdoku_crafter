final _entryPattern = RegExp(r'<dt>(.*?)</dt>', dotAll: true);
final _tagPattern = RegExp(r'<[^>]*>');
final _optionalLetterPattern = RegExp(r'\([^)]*\)');
final _variantSeparatorPattern = RegExp(r'[,;/–]');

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
