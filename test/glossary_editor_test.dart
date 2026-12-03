// GlossaryEditorDialog / GlossaryButton: what the user types is what the
// translators get. Rows are trimmed, language codes lower-cased, half-filled
// rows dropped; Cancel changes nothing; the button saves through settings.
import 'package:crisper_weaver/l10n/generated/app_localizations.dart';
import 'package:crisper_weaver/services/settings_service.dart';
import 'package:crisper_weaver/services/translation_glossary.dart';
import 'package:crisper_weaver/widgets/glossary_editor.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _app(Widget home, {List<Override> overrides = const []}) =>
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: const Locale('en'),
        home: Scaffold(body: home),
      ),
    );

/// Opens the dialog over [initial]; the dialog's result lands in [out].
Future<void> _open(WidgetTester tester, TranslationGlossary initial,
    List<TranslationGlossary?> out) async {
  tester.view.physicalSize = const Size(1200, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_app(Builder(
    builder: (context) => TextButton(
      onPressed: () async => out.add(await showDialog<TranslationGlossary>(
        context: context,
        builder: (_) => GlossaryEditorDialog(initial: initial),
      )),
      child: const Text('open'),
    ),
  )));
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

Finder _fields() => find.descendant(
    of: find.byType(AlertDialog), matching: find.byType(TextField));

void main() {
  testWidgets(
      'an empty glossary opens with one blank row; saving it keeps nothing',
      (tester) async {
    final out = <TranslationGlossary?>[];
    await _open(tester, TranslationGlossary.empty, out);
    expect(_fields(), findsNWidgets(4)); // source, target, from, to
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(out.single!.terms, isEmpty);
  });

  testWidgets('existing terms are shown, edited, trimmed and lower-cased',
      (tester) async {
    final out = <TranslationGlossary?>[];
    await _open(
        tester,
        const TranslationGlossary([
          GlossaryTerm(source: 'Kubernetes', target: 'Kubernetes'),
          GlossaryTerm(
              source: 'board',
              target: 'Vorstand',
              srcLang: 'en',
              tgtLang: 'de'),
        ]),
        out);
    expect(find.text('Vorstand'), findsOneWidget);

    // Row 2: retarget, and type an upper-case direction with stray spaces.
    await tester.enterText(_fields().at(5), '  Aufsichtsrat ');
    await tester.enterText(_fields().at(6), ' EN ');
    await tester.enterText(_fields().at(7), 'DE');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(out.single!.terms, const [
      GlossaryTerm(source: 'Kubernetes', target: 'Kubernetes'),
      GlossaryTerm(
          source: 'board',
          target: 'Aufsichtsrat',
          srcLang: 'en',
          tgtLang: 'de'),
    ]);
  });

  testWidgets(
      'added rows count only when both terms are filled; removed rows are gone',
      (tester) async {
    final out = <TranslationGlossary?>[];
    await _open(
        tester,
        const TranslationGlossary(
            [GlossaryTerm(source: 'drop me', target: 'x')]),
        out);

    await tester.tap(find.text('Add term'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add term'));
    await tester.pumpAndSettle();
    expect(_fields(), findsNWidgets(12));
    await tester.enterText(_fields().at(4), 'GPU');
    await tester.enterText(_fields().at(5), 'Grafikprozessor');
    await tester.enterText(
        _fields().at(8), 'only a source'); // no target: dropped

    await tester.tap(find.byTooltip('Remove').first); // the original row
    await tester.pumpAndSettle();
    expect(find.text('drop me'), findsNothing);

    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(out.single!.terms,
        const [GlossaryTerm(source: 'GPU', target: 'Grafikprozessor')]);
  });

  testWidgets('Cancel returns nothing', (tester) async {
    final out = <TranslationGlossary?>[];
    await _open(tester, TranslationGlossary.empty, out);
    await tester.enterText(_fields().at(0), 'a');
    await tester.enterText(_fields().at(1), 'b');
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(out.single, isNull);
  });

  testWidgets('GlossaryButton shows the count and saves through settings',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final settings = SettingsService(await SharedPreferences.getInstance());
    await settings.setTranslationGlossary(
        const TranslationGlossary([GlossaryTerm(source: 'a', target: 'b')]));
    await tester.pumpWidget(_app(const GlossaryButton(),
        overrides: [settingsServiceProvider.overrideWithValue(settings)]));
    expect(find.text('Glossary (1 term)'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('glossary-button')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add term'));
    await tester.pumpAndSettle();
    await tester.enterText(_fields().at(4), 'c');
    await tester.enterText(_fields().at(5), 'd');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();

    expect(settings.translationGlossary.terms, const [
      GlossaryTerm(source: 'a', target: 'b'),
      GlossaryTerm(source: 'c', target: 'd'),
    ]);
    expect(find.text('Glossary (2 terms)'), findsOneWidget);
  });
}
