import 'package:crisper_weaver/services/live_translate/face_to_face.dart';
import 'package:crisper_weaver/services/live_translate/live_translate_config.dart';
import 'package:crisper_weaver/services/live_translate/live_translate_controller.dart';
import 'package:flutter_test/flutter_test.dart';

LiveUnit _u(String lang, String text, List<String> targets) => LiveUnit(
    key: 0, lang: lang, text: text, targets: targets, at: DateTime(2026));

void main() {
  group('faceToFaceLine', () {
    test('own speech on its own side, translation on the other', () {
      final u = _u('de', 'Guten Tag', ['en'])..translations['en'] = 'Hello';
      final de = faceToFaceLine(u, 'de')!;
      expect(de.text, 'Guten Tag');
      expect(de.own, isTrue);
      final en = faceToFaceLine(u, 'en')!;
      expect(en.text, 'Hello');
      expect(en.own, isFalse);
      expect(faceToFaceLine(u, 'de', showOwn: false), isNull);
    });

    test('pending, failed, merged and unrelated languages', () {
      final u = _u('en', 'Hi', ['de']);
      expect(faceToFaceLine(u, 'de')!.pending, isTrue);
      u.failed.add('de');
      expect(faceToFaceLine(u, 'de'), isNull);
      final m = _u('en', 'Hi', ['de'])
        ..translations['de'] = 'Hallo'
        ..merged.add('de');
      expect(faceToFaceLine(m, 'de'), isNull);
      expect(faceToFaceLine(u, 'fr'), isNull);
    });
  });

  group('config', () {
    test('new options survive saving and default off', () {
      const d = LiveTranslateConfig();
      expect(d.dubEnabled, isFalse);
      expect(d.saveSessionAudio, isFalse);
      expect(d.dubPauseCapture, isTrue);
      final c = d.copyWith(
          dubEnabled: true,
          dubLanguage: 'de',
          dubPauseCapture: false,
          saveSessionAudio: true,
          layout: LiveLayout.faceToFace,
          faceA: 'en',
          faceB: 'de');
      final back = LiveTranslateConfig.fromJson(c.toJson());
      expect(back.dubEnabled, isTrue);
      expect(back.dubLanguage, 'de');
      expect(back.dubPauseCapture, isFalse);
      expect(back.saveSessionAudio, isTrue);
      expect(back.layout, LiveLayout.faceToFace);
      expect(back.facePair, ('en', 'de'));
    });

    test('dub language falls back to the first target', () {
      const c = LiveTranslateConfig(routes: {
        'de': ['en'],
        'fr': ['de', 'en'],
      }, defaultTargets: []);
      expect(c.allTargets, ['en', 'de']);
      expect(c.effectiveDubLanguage, 'en');
      expect(c.copyWith(dubLanguage: 'de').effectiveDubLanguage, 'de');
      expect(c.copyWith(dubLanguage: 'ja').effectiveDubLanguage, 'en');
      expect(
          const LiveTranslateConfig(
              lidMode: LiveLidMode.fixed,
              fixedSource: 'it',
              routes: {'it': []}).effectiveDubLanguage,
          isNull);
    });

    test('face pair defaults to the first two languages', () {
      const c = LiveTranslateConfig();
      expect(c.facePair, ('de', 'en'));
      expect(c.copyWith(faceA: 'en', faceB: 'en').facePair, ('en', 'de'));
    });
  });
}
