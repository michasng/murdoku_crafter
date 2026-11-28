import 'package:flutter_test/flutter_test.dart';

import '../../tool/parse_first_names.dart';

/// A lexikon page whose name list has [entries], one per `<dt>`.
String pageWith(List<String> entries) =>
    '''
<!DOCTYPE html>
<html lang="de"><body>
<h2>Namenslexikon</h2>
<dl>
${entries.map((entry) => '  <dt>$entry</dt>\n  <dd>Bedeutung.</dd>').join()}
</dl>
</body></html>
''';

void main() {
  group('parseFirstNames', () {
    test('when the page lists names, then they are trimmed, de-duplicated and '
        'sorted ascending', () {
      final names = parseFirstNames(
        pageWith(['Emil', ' Egon ', 'Egon', 'Adam', 'Elias']),
        'e',
      );

      expect(names, ['Egon', 'Elias', 'Emil']);
    });

    test(
      'when a name links to its detail page, then the link text is the name',
      () {
        final names = parseFirstNames(
          pageWith([
            '<a href="/6478-emil.htm">Emil</a>',
            '<a href="/5410-elias.htm">Elias</a>, Elia',
          ]),
          'e',
        );

        expect(names, ['Elia', 'Elias', 'Emil']);
      },
    );

    test('when an entry lists spelling variants, then each is a name', () {
      expect(parseFirstNames(pageWith(['Asja; Assja']), 'a'), [
        'Asja',
        'Assja',
      ]);
      expect(parseFirstNames(pageWith(['Anna / Anne']), 'a'), ['Anna', 'Anne']);
      expect(parseFirstNames(pageWith(['Jocasta – Joan – Jolan']), 'j'), [
        'Joan',
        'Jocasta',
        'Jolan',
      ]);
    });

    test('when an entry marks an optional letter in parentheses, then only the '
        'base name is kept', () {
      final names = parseFirstNames(pageWith(['Aldegund(e)']), 'a');

      expect(names, ['Aldegund']);
    });

    test('when a hyphenated name is listed, then it is kept', () {
      final names = parseFirstNames(pageWith(['Anna-Lena']), 'a');

      expect(names, ['Anna-Lena']);
    });

    test('when a name starts with another letter than the page, then it is '
        'dropped', () {
      final names = parseFirstNames(pageWith(['Emil', 'Andreas', 'Ödön']), 'e');

      expect(names, ['Emil']);
    });

    test(
      'when a name has an umlaut after its first letter, then it is kept',
      () {
        final names = parseFirstNames(pageWith(['Jöns']), 'j');

        expect(names, ['Jöns']);
      },
    );

    test('when the page capitalizes the initial differently, then names '
        'still match it', () {
      final names = parseFirstNames(pageWith(['emil']), 'E');

      expect(names, ['emil']);
    });

    test('when names appear in descriptions, then they are not extracted', () {
      final names = parseFirstNames('''
<html><body><dl>
<dt>Emil</dt>
<dd>Form von <a href="/11595-hubert.htm">Hubert</a>.</dd>
</dl></body></html>
''', 'e');

      expect(names, ['Emil']);
    });

    test('when the page has several name lists, then all are extracted', () {
      final names = parseFirstNames('''
<html><body>
<dl><dt>Emil</dt></dl>
<h2>Französische Jungennamen mit dem Anfangsbuchstaben E</h2>
<dl><dt>Etienne</dt></dl>
</body></html>
''', 'e');

      expect(names, ['Emil', 'Etienne']);
    });
  });
}
