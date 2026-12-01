// LiveDubber — speaks finished live translations aloud, one after another.
//
// The live session hands every committed translation in the voiced
// language to [LiveDubber.enqueue]; a single loop synthesises and plays
// them strictly in order, never two at once. While a clip plays (plus a
// short tail for room echo) [LiveDubber.speaking] is true — the controller
// uses it to feed the recogniser silence instead of the microphone, so the
// dub is not transcribed and translated again.
//
// Synthesis and playback are injected, so the queueing rules are testable
// without native TTS or an audio device; the controller wires them to
// `TtsService` and just_audio.

import 'dart:async';
import 'dart:collection';

import '../../screens/synthesize_screen.dart' show SynthesizeScreen;
import '../log_service.dart';
import '../model_catalog.dart';
import '../tts_service.dart' show SynthesizedAudio;

typedef DubSynth = Future<SynthesizedAudio?> Function(String text);
typedef DubPlay = Future<void> Function(SynthesizedAudio audio);

class LiveDubber {
  LiveDubber({
    required this.synth,
    required this.play,
    this.stopPlayback,
    this.maxBacklog = 4,
    this.tail = const Duration(milliseconds: 300),
    this.onSpeaking,
    this.onClip,
  });

  final DubSynth synth;
  final DubPlay play;

  /// Interrupts a clip that is playing (used by [close]).
  final Future<void> Function()? stopPlayback;

  /// Sentences waiting beyond this many are dropped, oldest first: a dub
  /// that falls minutes behind the speaker helps nobody.
  final int maxBacklog;

  /// Extra time [speaking] stays true after a clip, for the room's echo.
  final Duration tail;

  final void Function(bool speaking)? onSpeaking;

  /// Every clip that is about to play (for the session's dub track).
  final void Function(SynthesizedAudio audio)? onClip;

  final Queue<String> _queue = Queue();
  bool _running = false;
  bool _closed = false;
  bool _speaking = false;
  Completer<void>? _idle;

  /// Sentences dropped because the dub fell behind.
  int dropped = 0;

  bool get speaking => _speaking;
  int get backlog => _queue.length;
  bool get busy => _running;

  void enqueue(String text) {
    final t = text.trim();
    if (_closed || t.isEmpty) return;
    _queue.add(t);
    while (_queue.length > maxBacklog) {
      _queue.removeFirst();
      dropped++;
    }
    if (!_running) unawaited(_drain());
  }

  void _setSpeaking(bool on) {
    if (_speaking == on) return;
    _speaking = on;
    // Not after close(): the owner may be tearing down and must not be
    // called back.
    if (!_closed) onSpeaking?.call(on);
  }

  Future<void> _drain() async {
    _running = true;
    try {
      while (_queue.isNotEmpty && !_closed) {
        final text = _queue.removeFirst();
        SynthesizedAudio? audio;
        try {
          audio = await synth(text);
        } catch (e) {
          Log.instance.w('live', 'dub synthesis failed', error: e);
          continue;
        }
        if (audio == null || audio.samples.isEmpty || _closed) continue;
        _setSpeaking(true);
        onClip?.call(audio);
        try {
          await play(audio);
        } catch (e) {
          Log.instance.w('live', 'dub playback failed', error: e);
        }
        if (tail > Duration.zero && !_closed) await Future<void>.delayed(tail);
        // Stay "speaking" across back-to-back clips; drop it only when
        // nothing else is ready to say.
        if (_queue.isEmpty) _setSpeaking(false);
      }
    } finally {
      _running = false;
      _setSpeaking(false);
      _idle?.complete();
      _idle = null;
    }
  }

  /// Wait until everything queued was spoken, at most [limit].
  Future<void> drained(Duration limit) async {
    if (!_running) return;
    _idle ??= Completer<void>();
    await _idle!.future.timeout(limit, onTimeout: () {});
  }

  /// Drop the queue and stop the clip that is playing. [onSpeaking] is
  /// not called from here on.
  Future<void> close() async {
    _closed = true;
    _queue.clear();
    await stopPlayback?.call();
    _setSpeaking(false);
  }

  /// Which downloaded TTS model / voice / codec speaks [lang]. Prefers the
  /// app's default TTS model, then the fast small engines (Kokoro, Piper),
  /// then the smallest; a model whose voicepacks are all for other
  /// languages loses to one that has a voice for [lang]. Null when no
  /// downloaded TTS model covers [lang]. Pure, for tests.
  static DubTtsChoice? pickDubTts({
    required List<ModelInfo> models,
    required String lang,
    required List<String> Function(String model) companionsOf,
    String defaultModel = '',
    String defaultVoice = '',
  }) {
    final tts = models
        .where((m) =>
            m.kind == ModelKind.tts &&
            m.isDownloaded &&
            m.matchesLanguage(lang))
        .toList();
    if (tts.isEmpty) return null;
    int rank(ModelInfo m) => m.name == defaultModel
        ? -1
        : switch (m.backend) {
            'kokoro' => 0,
            'piper' => 1,
            _ => 2,
          };
    tts.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.sizeBytes.compareTo(b.sizeBytes);
    });

    DubTtsChoice? fallback;
    for (final m in tts) {
      final cb = SynthesizeScreen.companionBackendFor(m.backend);
      final companions = companionsOf(m.name);
      final codec = SynthesizeScreen.pickDefaultTtsCodec(
          models: models, backend: cb, companions: companions);
      final voices = models
          .where((v) =>
              v.kind == ModelKind.voice && v.backend == cb && v.isDownloaded)
          .toList();
      if (voices.isEmpty) {
        return DubTtsChoice(model: m.name, codec: codec);
      }
      bool speaks(ModelInfo v) => v.languages.contains(lang);
      String? voice;
      for (final v in voices) {
        if (v.name == defaultVoice && speaks(v)) voice = v.name;
      }
      if (voice == null) {
        for (final name in companions) {
          for (final v in voices) {
            if (v.name == name && speaks(v)) voice ??= v.name;
          }
        }
      }
      voice ??= voices.where(speaks).firstOrNull?.name;
      if (voice != null) {
        return DubTtsChoice(model: m.name, voice: voice, codec: codec);
      }
      fallback ??= DubTtsChoice(
        model: m.name,
        voice: SynthesizeScreen.pickDefaultTtsVoice(
            models: models,
            backend: cb,
            companions: companions,
            preferred: defaultVoice),
        codec: codec,
      );
    }
    return fallback;
  }
}

/// What [LiveDubber.pickDubTts] chose.
class DubTtsChoice {
  const DubTtsChoice({required this.model, this.voice, this.codec});
  final String model;
  final String? voice;
  final String? codec;

  @override
  String toString() => '$model${voice == null ? '' : ' · $voice'}';
}
