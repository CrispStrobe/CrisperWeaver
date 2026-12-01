import 'dart:async';
import 'dart:typed_data';

import 'package:crisper_weaver/services/live_translate/live_dubber.dart';
import 'package:crisper_weaver/services/model_catalog.dart';
import 'package:crisper_weaver/services/tts_service.dart';
import 'package:flutter_test/flutter_test.dart';

SynthesizedAudio _clip(String text) =>
    SynthesizedAudio(samples: Float32List(text.length * 10), sampleRate: 24000);

ModelInfo _m(String name, String backend, ModelKind kind,
        {List<String> langs = const [], int size = 1, bool dl = true}) =>
    ModelInfo(
      name: name,
      displayName: name,
      size: '',
      sizeBytes: size,
      isDownloaded: dl,
      localPath: dl ? '/m/$name.gguf' : null,
      description: '',
      modelType: ModelType.whisperCpp,
      backend: backend,
      kind: kind,
      languages: langs,
    );

void main() {
  group('queue', () {
    test('plays in order, one clip at a time', () async {
      final events = <String>[];
      var playing = 0;
      final d = LiveDubber(
        tail: Duration.zero,
        synth: (t) async {
          events.add('synth $t');
          return _clip(t);
        },
        play: (a) async {
          playing++;
          expect(playing, 1, reason: 'two clips overlapped');
          events.add('play ${a.samples.length ~/ 10}');
          await Future<void>.delayed(const Duration(milliseconds: 5));
          playing--;
        },
      );
      d.enqueue('a');
      d.enqueue('bb');
      d.enqueue('ccc');
      await d.drained(const Duration(seconds: 2));
      expect(events, [
        'synth a',
        'play 1',
        'synth bb',
        'play 2',
        'synth ccc',
        'play 3',
      ]);
      expect(d.busy, isFalse);
    });

    test('speaking spans back-to-back clips and ends after the last', () async {
      final flags = <bool>[];
      final d = LiveDubber(
        tail: Duration.zero,
        synth: (t) async => _clip(t),
        play: (_) async {},
        onSpeaking: flags.add,
      );
      d.enqueue('one');
      d.enqueue('two');
      await d.drained(const Duration(seconds: 2));
      expect(flags, [true, false]);
      expect(d.speaking, isFalse);
    });

    test('drops the oldest sentences when it falls behind', () async {
      final gate = Completer<void>();
      final played = <int>[];
      final d = LiveDubber(
        maxBacklog: 2,
        tail: Duration.zero,
        synth: (t) async => _clip(t),
        play: (a) async {
          played.add(a.samples.length ~/ 10);
          if (played.length == 1) await gate.future;
        },
      );
      d.enqueue('1');
      await Future<void>.delayed(Duration.zero);
      d.enqueue('22');
      d.enqueue('333');
      d.enqueue('4444');
      expect(d.dropped, 1);
      gate.complete();
      await d.drained(const Duration(seconds: 2));
      expect(played, [1, 3, 4]);
    });

    test('failed synthesis is skipped, empty text ignored', () async {
      final played = <int>[];
      final d = LiveDubber(
        tail: Duration.zero,
        synth: (t) async => t == 'bad' ? throw StateError('x') : _clip(t),
        play: (a) async => played.add(a.samples.length ~/ 10),
      );
      d.enqueue('   ');
      d.enqueue('bad');
      d.enqueue('ok');
      await d.drained(const Duration(seconds: 2));
      expect(played, [2]);
    });

    test('close drops the queue and stops playback', () async {
      var stopped = false;
      final gate = Completer<void>();
      final played = <int>[];
      final d = LiveDubber(
        tail: Duration.zero,
        synth: (t) async => _clip(t),
        play: (a) async {
          played.add(1);
          await gate.future;
        },
        stopPlayback: () async {
          stopped = true;
          gate.complete();
        },
      );
      d.enqueue('a');
      d.enqueue('b');
      await Future<void>.delayed(Duration.zero);
      await d.close();
      d.enqueue('c');
      await d.drained(const Duration(seconds: 2));
      expect(stopped, isTrue);
      expect(played, [1]);
    });
  });

  group('pickDubTts', () {
    List<String> none(String _) => const [];

    test('prefers Kokoro with a voice in the language', () {
      final models = [
        _m('vibevoice', 'vibevoice-tts', ModelKind.tts, langs: ['*'], size: 1),
        _m('kokoro', 'kokoro', ModelKind.tts, langs: ['en', 'de'], size: 100),
        _m('kokoro-voice-af', 'kokoro', ModelKind.voice, langs: ['en']),
        _m('kokoro-voice-df', 'kokoro', ModelKind.voice, langs: ['de']),
      ];
      final c = LiveDubber.pickDubTts(
          models: models, lang: 'de', companionsOf: none)!;
      expect(c.model, 'kokoro');
      expect(c.voice, 'kokoro-voice-df');
    });

    test('a model without a voice in the language loses to one that has', () {
      final models = [
        _m('kokoro', 'kokoro', ModelKind.tts, langs: ['en', 'de']),
        _m('kokoro-voice-af', 'kokoro', ModelKind.voice, langs: ['en']),
        _m('piper-de', 'piper', ModelKind.tts, langs: ['de']),
      ];
      final c = LiveDubber.pickDubTts(
          models: models, lang: 'de', companionsOf: none)!;
      expect(c.model, 'piper-de');
      expect(c.voice, isNull);
    });

    test('the app default TTS model wins when it covers the language', () {
      final models = [
        _m('piper-en', 'piper', ModelKind.tts, langs: ['en']),
        _m('qwen3', 'qwen3-tts', ModelKind.tts, langs: ['*'], size: 999),
      ];
      expect(
          LiveDubber.pickDubTts(
                  models: models,
                  lang: 'en',
                  companionsOf: none,
                  defaultModel: 'qwen3')!
              .model,
          'qwen3');
    });

    test('null when nothing downloaded speaks the language', () {
      final models = [
        _m('piper-en', 'piper', ModelKind.tts, langs: ['en']),
        _m('piper-de', 'piper', ModelKind.tts, langs: ['de'], dl: false),
      ];
      expect(
          LiveDubber.pickDubTts(models: models, lang: 'de', companionsOf: none),
          isNull);
    });
  });
}
