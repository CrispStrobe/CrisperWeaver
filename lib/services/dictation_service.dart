import 'dart:typed_data';

import 'package:flutter/services.dart'
    show MethodCall, MissingPluginException, PlatformException;
import 'package:shared_preferences/shared_preferences.dart';

import 'baked_catalog_loader.dart';
import 'memory_estimator.dart';
import 'model_service.dart';
import 'settings_service.dart';
import 'transcription_worker.dart';
import 'transcription_worker_pool.dart';

/// The keyboard supplies an in-memory 16 kHz mono PCM16LE utterance.
/// Use the app's local model, irrespective of its preferred cloud engine.
class DictationService {
  DictationService({
    this.workerEntry = transcriptionWorkerEntry,
    MemoryEstimator? memory,
  }) : _memory = memory ?? MemoryEstimator();

  final void Function(TranscriptionWorkerArgs) workerEntry;
  final MemoryEstimator _memory;
  static const _sampleRate = 16000;

  Future<String> handle(MethodCall call) async {
    if (call.method != 'transcribe') throw MissingPluginException();
    final Object? pcm = call.arguments;
    if (pcm is! Uint8List ||
        pcm.isEmpty ||
        pcm.length.isOdd ||
        pcm.length > 30 * _sampleRate * 2) {
      throw PlatformException(code: 'audio');
    }
    // A muted microphone can produce a full buffer of digital silence.
    if (pcm.every((byte) => byte == 0)) return '';

    try {
      return await _transcribe(pcm);
    } on _Failure catch (failure) {
      throw PlatformException(code: failure.name);
    } catch (_) {
      // Neither native diagnostics nor file paths belong in the IME.
      throw PlatformException(code: 'transcription');
    }
  }

  Future<String> _transcribe(Uint8List pcm) async {
    await BakedCatalogLoader.load();
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    final settings = SettingsService(prefs);
    final models = ModelService(settings, replayUserRepos: false);
    final id = settings.defaultModel;
    final def = models.lookupDefinition(id);
    // The isolate worker opens a single file and cannot attach a codec.
    if (def == null || def.kind != ModelKind.asr || def.companions.isNotEmpty) {
      throw _Failure.model;
    }
    final path = await models.getWhisperCppModelPath(id);
    if (path == null) throw _Failure.model;
    final backend = def.backend.isEmpty || def.backend == 'auto'
        ? models.detectBackend(path)
        : def.backend;
    if (backend == null || backend.isEmpty || backend == 'auto') {
      throw _Failure.model;
    }
    final estimate = _memory.estimateTranscribe(
      modelPath: path,
      audioSeconds: pcm.length / (2 * _sampleRate),
    );
    if (!estimate.fits) throw _Failure.memory;

    // As in CrispASREngine, Cohere 2 needs the literal 'auto' hint.
    final preferred = settings.defaultLanguage;
    final supported = ModelCatalog.resolveLanguageCodes(
      def,
      expandAll: () => [preferred],
    );
    final auto = preferred.isEmpty ||
        preferred == 'auto' ||
        (supported.isNotEmpty && !supported.contains(preferred));
    final language =
        auto ? (backend == 'cohere_v2' ? 'auto' : null) : preferred;
    final data = ByteData.sublistView(pcm);
    final samples = Float32List(pcm.length ~/ 2);
    for (var i = 0; i < samples.length; i++) {
      samples[i] = data.getInt16(i * 2, Endian.little) / 32768.0;
    }

    // Keep only one model resident and close it before Android tears down
    // this request's headless Flutter engine, even when decoding fails.
    final pool = await TranscriptionWorkerPool.spawn(
      count: 1,
      modelPath: path,
      backend: backend,
      nThreads: 4,
      useGpu: false,
      workerEntry: workerEntry,
    );
    try {
      final segments =
          await pool.dispatch(samples: samples, language: language);
      return segments
          .map((segment) => segment.text.trim())
          .where((text) => text.isNotEmpty)
          .join(' ');
    } finally {
      await pool.shutdown();
    }
  }
}

enum _Failure implements Exception { model, memory }
