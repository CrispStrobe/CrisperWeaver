// Live utterance streams (CrispASR stream kind 4) and word tap-to-play in the
// transcript view.
//
// * The full-text view draws the partial part of a live transcript (after the
//   committed prefix) in italics, because its last words may still change.
// * Tapping a word with a timestamp plays the audio from that word. With no
//   source file loaded the widget shows its "Playing segment" notice, which is
//   enough to prove the tap reached the word's recognizer.

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:crisper_weaver/engines/transcription_engine.dart';
import 'package:crisper_weaver/l10n/generated/app_localizations.dart';
import 'package:crisper_weaver/widgets/transcription_output_widget.dart';

Widget _host(Widget child) {
  return ProviderScope(
    child: MaterialApp(
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(body: child),
    ),
  );
}

// The span with exactly [text] inside any SelectableText.rich, or null.
TextSpan? _span(WidgetTester tester, String text) {
  for (final st
      in tester.widgetList<SelectableText>(find.byType(SelectableText))) {
    TextSpan? hit;
    st.textSpan?.visitChildren((s) {
      if (s is TextSpan && s.text == text) {
        hit = s;
        return false;
      }
      return true;
    });
    if (hit != null) return hit;
  }
  return null;
}

void main() {
  testWidgets('a live transcript draws its uncommitted partial in italics',
      (tester) async {
    await tester.pumpWidget(_host(const TranscriptionOutputWidget(
      segments: [],
      currentTranscription: 'Die Stadt ist auch der Ausgangspunkt',
      liveCommittedText: 'Die Stadt ist',
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Text'));
    await tester.pumpAndSettle();

    final committed = _span(tester, 'Die Stadt ist');
    final partial = _span(tester, ' auch der Ausgangspunkt');
    expect(committed, isNotNull);
    expect(partial, isNotNull);
    expect(partial!.style?.fontStyle, FontStyle.italic);
    expect(committed!.style?.fontStyle, isNot(FontStyle.italic));
  });

  testWidgets('without a committed prefix the transcript is plain',
      (tester) async {
    await tester.pumpWidget(_host(const TranscriptionOutputWidget(
      segments: [],
      currentTranscription: 'Die Stadt ist auch der Ausgangspunkt',
    )));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Full Text'));
    await tester.pumpAndSettle();
    expect(_span(tester, ' auch der Ausgangspunkt'), isNull);
    expect(find.text('Die Stadt ist auch der Ausgangspunkt'), findsOneWidget);
  });

  testWidgets('tapping a timed word plays from that word', (tester) async {
    const segments = [
      TranscriptionSegment(
        text: 'kubectl apply now',
        startTime: 0.0,
        endTime: 1.5,
        words: [
          TranscriptionWord(
              word: 'kubectl', startTime: 0.0, endTime: 0.6, confidence: 0.9),
          TranscriptionWord(
              word: ' apply', startTime: 0.6, endTime: 1.0, confidence: 0.9),
          TranscriptionWord(
              word: ' now', startTime: 1.0, endTime: 1.5, confidence: 0.9),
        ],
      ),
    ];
    await tester
        .pumpWidget(_host(const TranscriptionOutputWidget(segments: segments)));
    await tester.pumpAndSettle();

    final apply = _span(tester, ' apply');
    expect(apply, isNotNull, reason: 'timed words are separate spans');
    expect(apply!.recognizer, isNotNull, reason: 'timed words are tappable');

    // Tap the middle of "apply" inside the selectable text.
    final editable = find.descendant(
        of: find.byType(SelectableText), matching: find.byType(EditableText));
    final state = tester.state<EditableTextState>(editable.first);
    final re = state.renderEditable;
    final i = re.text!.toPlainText().indexOf('apply');
    expect(i, greaterThanOrEqualTo(0));
    final rect = re.getLocalRectForCaret(TextPosition(offset: i + 2));
    await tester.tapAt(re.localToGlobal(rect.center));
    await tester.pump();
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('a word without a time is not tappable', (tester) async {
    await tester.pumpWidget(_host(const TranscriptionOutputWidget(segments: [
      TranscriptionSegment(
        text: 'kubectl apply',
        startTime: 0.0,
        endTime: 1.5,
        words: [
          TranscriptionWord(
              word: 'kubectl', startTime: 0.0, endTime: 0.6, confidence: 0.9),
          TranscriptionWord(
              word: ' apply', startTime: -1, endTime: -1, confidence: 0.9),
        ],
      ),
    ])));
    await tester.pumpAndSettle();
    expect(_span(tester, 'kubectl')!.recognizer, isNotNull);
    expect(_span(tester, ' apply')!.recognizer, isNull);
  });
}
