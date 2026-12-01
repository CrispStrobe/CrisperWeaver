import 'package:crisper_weaver/services/live_translate/live_translator_worker.dart';
import 'package:crisper_weaver/services/translation_glossary.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const g = TranslationGlossary([
    GlossaryTerm(source: 'CrispASR', target: 'CrispASR'),
    GlossaryTerm(source: 'learning', target: 'Lernen'),
    GlossaryTerm(source: 'machine learning', target: 'maschinelles Lernen'),
    GlossaryTerm(
        source: 'board', target: 'Vorstand', srcLang: 'en', tgtLang: 'de'),
    GlossaryTerm(source: '模型', target: 'Modell'),
  ]);

  group('protect / restore', () {
    test('swaps terms for placeholders and back, longest first', () {
      final p = g.protect(
          'Machine learning with CrispASR beats learning by heart.',
          'en',
          'de');
      expect(p.text, isNot(contains('CrispASR')));
      expect(p.text.toLowerCase(), isNot(contains('machine learning')));
      expect(RegExp('ZXG\\dQZ').allMatches(p.text), hasLength(3));
      // The "translator" copies the placeholders through.
      final out = p.restore(p.text);
      expect(out, contains('maschinelles Lernen'));
      expect(out, contains('CrispASR'));
      expect(out, contains('Lernen by heart'));
      expect(p.missing(p.text), 0);
    });

    test('whole words only, case-insensitive', () {
      final p = g.protect('The keyboard and the Board.', 'en', 'de');
      expect(p.text, startsWith('The keyboard and the ZXG0QZ'));
      expect(p.restore(p.text), 'The keyboard and the Vorstand.');
    });

    test('language-restricted pairs only apply in their direction', () {
      expect(g.protect('the board', 'en', 'fr').isEmpty, isTrue);
      expect(g.protect('the board', 'de', 'de').isEmpty, isTrue);
      expect(g.protect('the board', 'en', 'de').isEmpty, isFalse);
    });

    test('CJK terms match inside running text', () {
      final p = g.protect('这个模型很好', 'zh', 'de');
      expect(p.text, '这个ZXG0QZ很好');
      expect(p.restore('Dieses ZXG0QZ ist gut'), 'Dieses Modell ist gut');
    });

    test('restore tolerates mangled spacing and case; counts lost ones', () {
      final p = g.protect('CrispASR and the board', 'en', 'de');
      expect(p.restore('zxg 0 qz und der Zxg1Qz'),
          anyOf('CrispASR und der Vorstand', 'Vorstand und der CrispASR'));
      expect(p.missing('nothing left'), 2);
    });

    test('no relevant term leaves the text untouched', () {
      final p = g.protect('Hello world', 'en', 'de');
      expect(p.isEmpty, isTrue);
      expect(p.text, 'Hello world');
    });
  });

  test('prompt hint lists only the relevant pairs', () {
    final h = g.promptHint('We use CrispASR.', 'en', 'de');
    expect(h, contains('"CrispASR" → "CrispASR"'));
    expect(h, isNot(contains('Vorstand')));
    expect(g.promptHint('Nothing here', 'en', 'de'), '');
  });

  test('json and wire round trips drop malformed rows', () {
    final back = TranslationGlossary.fromJson([
      ...g.toJson(),
      {'source': '', 'target': 'x'},
      'junk',
    ]);
    expect(back.terms, g.terms);
    final wire = g.toWire('the board', 'en', 'de');
    expect(TranslationGlossary.fromWire(wire).terms.single.target, 'Vorstand');
    expect(TranslationGlossary.fromWire('junk').isEmpty, isTrue);
  });

  group('translateWithGlossary', () {
    test('seq2seq translators see placeholders, get targets back', () async {
      String? seen;
      final out = await translateWithGlossary(
        (text, src, tgt, {String instruction = ''}) async {
          seen = text;
          expect(instruction, '');
          return 'Der ${text.split(' ').last}';
        },
        'the board',
        'en',
        'de',
        g,
        acceptsInstructions: false,
      );
      expect(seen, 'the ZXG0QZ');
      expect(out, 'Der Vorstand');
    });

    test('LLM translators get an instruction and the plain text', () async {
      String? instr, seen;
      await translateWithGlossary(
        (text, src, tgt, {String instruction = ''}) async {
          seen = text;
          instr = instruction;
          return '';
        },
        'the board',
        'en',
        'de',
        g,
        acceptsInstructions: true,
      );
      expect(seen, 'the board');
      expect(instr, contains('"board" → "Vorstand"'));
    });

    test('a mangled placeholder falls back to an unforced translation',
        () async {
      final seen = <String>[];
      final out = await translateWithGlossary(
        (text, src, tgt, {String instruction = ''}) async {
          seen.add(text);
          return text.contains('ZXG') ? 'Der ZXG 0 Q' : 'Das Brett';
        },
        'the board',
        'en',
        'de',
        g,
        acceptsInstructions: false,
      );
      expect(seen, ['the ZXG0QZ', 'the board']);
      expect(out, 'Das Brett');
    });
  });

  test('prompt without instruction is unchanged; with one adds a line', () {
    final plain = buildTranslationPrompt('hy-mt2', 'Hi', 'en', 'de');
    expect(plain, endsWith('explanation:\n\nHi'));
    final withHint = buildTranslationPrompt('hy-mt2', 'Hi', 'en', 'de',
        instruction: 'Use X.');
    expect(withHint, endsWith('explanation:\nUse X.\n\nHi'));
  });
}
