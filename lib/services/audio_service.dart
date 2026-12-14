import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import '../constants/build_flavor.dart';
import '../utils/platform_utils.dart' as plat;
import '../native/crispasr_import.dart' as crispasr;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:record/record.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:http/http.dart' as http;

import 'audio_prefetch_service.dart';
import '../native/system_audio.dart';
import 'glint_codec_service.dart';
import 'log_service.dart';
import 'settings_service.dart';

/// Singleton-per-ProviderScope. Lives alongside [AudioService] so
/// downstream services (BatchQueueNotifier, transcription pipeline)
/// can wire to it without depending on main.dart's provider graph.
final audioServiceProvider = Provider<AudioService>((ref) {
  // Read the prefetch service eagerly so loadAudioFile can probe its
  // cache before falling through to a synchronous decode (§5.23 Q2).
  final prefetch = ref.read(audioPrefetchServiceProvider);
  return AudioService(prefetch: prefetch);
});

final microphoneDevicesProvider = FutureProvider<List<InputDevice>>((ref) =>
    ref.read(audioServiceProvider).listInputDevices());

class AudioService {
  AudioService({AudioPrefetchService? prefetch}) : _prefetch = prefetch;

  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();
  final AudioPrefetchService? _prefetch;

  bool get isRecording => _isRecording;
  bool _isRecording = false;

  Future<List<InputDevice>> listInputDevices() => _recorder.listInputDevices();

  /// Record audio from microphone
  Future<String?> startRecording({SettingsService? settingsService}) async {
    try {
      if (await _recorder.hasPermission()) {
        final appDir = plat.isWeb ? null : await getApplicationDocumentsDirectory();
        final fileName =
            'recording_${DateTime.now().millisecondsSinceEpoch}.wav';
        final filePath = appDir == null ? fileName : path.join(appDir.path, fileName);

        final bitRate = settingsService != null
            ? (settingsService.audioQuality * 128000).toInt()
            : 128000;

        final config = RecordConfig(
          encoder: AudioEncoder.wav,
          sampleRate: 16000,
          numChannels: 1,
          bitRate: bitRate,
        );

        await _recorder.start(config, path: filePath);
        _isRecording = true;
        return filePath;
      }
      return null;
    } catch (e) {
      Log.instance.e('audio', 'Error starting recording', error: e);
      return null;
    }
  }

  /// Start a live PCM stream for stream-transcribe (Whisper sliding
  /// window). Each emitted Float32List is 16 kHz mono in [-1, 1],
  /// converted from the underlying int16 little-endian frames the
  /// `record` package delivers. Caller is responsible for `cancel()`
  /// on the returned subscription handle and calling [stopStreaming]
  /// to release the platform recorder.
  ///
  /// Why not pipe through a file? Because the file path requires a
  /// stop+read+decode round trip per chunk; the streaming PCM API
  /// hands us samples as soon as the OS buffers them so the live
  /// transcript heartbeat can be sub-second.
  Future<Stream<Float32List>?> startStreamingRecording({InputDevice? device}) async {
    try {
      if (!await _recorder.hasPermission()) return null;
      final config = RecordConfig(
        encoder: AudioEncoder.pcm16bits,
        sampleRate: 16000,
        numChannels: 1,
        device: device,
      );
      final byteStream = await _recorder.startStream(config);
      _isRecording = true;
      // Map int16 little-endian → Float32 in-stream so downstream
      // doesn't deal with the byte-level conversion.
      return byteStream.map((bytes) {
        final n = bytes.length ~/ 2;
        final out = Float32List(n);
        final bd = ByteData.view(bytes.buffer, bytes.offsetInBytes, bytes.length);
        for (var i = 0; i < n; i++) {
          out[i] = bd.getInt16(i * 2, Endian.little) / 32768.0;
        }
        return out;
      });
    } catch (e) {
      Log.instance.e('audio', 'Error starting stream', error: e);
      return null;
    }
  }

  /// Stop the live PCM stream started by [startStreamingRecording].
  /// Idempotent — safe to call when not streaming.
  Future<void> stopStreaming() async {
    try {
      await _recorder.stop();
      _isRecording = false;
    } catch (e) {
      Log.instance.w('audio', 'Error stopping stream', error: e);
    }
  }

  /// Stop recording and return the file path
  Future<String?> stopRecording() async {
    try {
      final path = await _recorder.stop();
      _isRecording = false;
      return path;
    } catch (e) {
      Log.instance.e('audio', 'Error stopping recording', error: e);
      return null;
    }
  }

  /// Get current microphone amplitude
  Future<double> getAmplitude() async {
    try {
      final amp = await _recorder.getAmplitude();
      // Map -160..0 dB to 0..1 linear
      final linear = (amp.current + 160) / 160;
      return linear.clamp(0.0, 1.0);
    } catch (e) {
      Log.instance.d('audio', 'getAmplitude failed',
          fields: {'err': e.toString()});
      return 0.0;
    }
  }

  /// Cheap header-only duration probe for batch ETA estimation
  /// (§5.23 Q1). Uses a throwaway [AudioPlayer] so we don't stomp the
  /// shared `_player` mid-playback. just_audio reads the container
  /// header to derive duration — no decode work — so this is sub-
  /// second on every supported format and platform.
  ///
  /// Returns null on any failure (unreadable file, unsupported
  /// codec, just_audio platform implementation missing). Callers
  /// (BatchQueueNotifier.enqueue) treat null as "we don't know,
  /// don't show an ETA" rather than failing the enqueue.
  Future<Duration?> probeDuration(File audioFile) async {
    AudioPlayer? probe;
    try {
      probe = AudioPlayer();
      // setFilePath returns the parsed duration when known (every
      // common container — wav/mp3/m4a/flac/ogg/opus — exposes it
      // in the header).
      final d = await probe.setFilePath(audioFile.path);
      if (d != null) return d;
      // Fallback: some platforms hand duration through the stream
      // shortly after setFilePath returns null. One short await is
      // enough; if it never arrives the file is genuinely
      // unprobable and we return null.
      return probe.duration;
    } catch (e, st) {
      Log.instance.d('audio', 'probeDuration failed',
          fields: {'file': path.basename(audioFile.path)},
          error: e,
          stack: st);
      return null;
    } finally {
      try {
        await probe?.dispose();
      } catch (e) {
        Log.instance.d('audio', 'probe player dispose failed',
            fields: {'err': e.toString()});
      }
    }
  }

  /// Convert audio file to the required format for transcription.
  ///
  /// §5.23 Q2 fast path: consult [AudioPrefetchService] for an
  /// already-decoded sample buffer first. The drain loop calls
  /// `prefetch(nextPath)` while the current file is mid-
  /// transcription, so by the time we reach loadAudioFile for the
  /// next file the decode work has already happened in a worker
  /// isolate. Cache miss falls through to the synchronous FFI
  /// decode below — same behaviour as v0.4 single-file runs.
  Future<AudioData> loadAudioFile(File audioFile) async {
    try {
      // Load with just_audio to get duration and sample rate info.
      // This is also cheap (header-only) and runs in parallel with
      // the prefetch consume below.
      await _player.setFilePath(audioFile.path);
      final duration = _player.duration?.inMilliseconds ?? 0;

      WavData wavData;
      final prefetched = await _prefetch?.consume(audioFile.path);
      if (prefetched != null) {
        Log.instance.d('audio', 'load: served from prefetch',
            fields: {
              'file': path.basename(audioFile.path),
              'samples': prefetched.samples.length,
            });
        wavData = WavData(
          samples: prefetched.samples,
          sampleRate: prefetched.sampleRate,
          channels: 1, // decodeAudioFile always returns mono
        );
      } else {
        // Cache miss or prefetch failed — synchronous decode path.
        wavData = await _convertToWav(audioFile);
      }

      return AudioData(
        samples: wavData.samples,
        sampleRate: wavData.sampleRate,
        duration: Duration(milliseconds: duration),
        channels: wavData.channels,
      );
    } catch (e) {
      throw AudioProcessingException('Failed to load audio file: $e');
    }
  }

  /// Re-decode the audio file preserving stereo channels. Returns an
  /// [AudioData] with [rightChannel] populated when the source is
  /// stereo. Falls back to a mono-only [AudioData] when the stereo
  /// C-ABI symbol isn't available.
  Future<AudioData> loadAudioFileStereo(String filePath) async {
    try {
      final stereo = crispasr.decodeAudioFileStereo(filePath);
      final duration = stereo.left.length / stereo.sampleRate;
      return AudioData(
        samples: stereo.left,
        sampleRate: stereo.sampleRate,
        duration: Duration(milliseconds: (duration * 1000).round()),
        channels: stereo.sourceChannels,
        rightChannel: stereo.isStereo ? stereo.right : null,
      );
    } catch (e) {
      Log.instance.d('audio', 'stereo decode not available, falling back',
          error: e);
      return loadAudioFile(File(filePath));
    }
  }

  /// Download audio from URL
  Future<File> downloadAudioFromUrl(
    String url, {
    void Function(double progress)? onProgress,
  }) async {
    try {
      if (!BuildFlavor.allowModelDownloads) {
        throw const AudioDownloadException(
            'URL downloads are disabled in this Lite build. Open a local file.');
      }
      final response = await http.get(Uri.parse(url));

      if (response.statusCode != 200) {
        throw AudioDownloadException(
            'Failed to download audio: ${response.statusCode}');
      }

      final appDir = await getApplicationDocumentsDirectory();
      final fileName =
          'downloaded_${DateTime.now().millisecondsSinceEpoch}.${_getFileExtension(url)}';
      final file = File(path.join(appDir.path, fileName));

      await file.writeAsBytes(response.bodyBytes);
      return file;
    } catch (e) {
      throw AudioDownloadException('Failed to download audio: $e');
    }
  }

  /// Convert an arbitrary audio file to mono 16 kHz float32 PCM.
  Future<WavData> _convertToWav(File audioFile) async {
    int fileBytes = 0;
    try {
      fileBytes = await audioFile.length();
    } catch (e) {
      Log.instance.d('audio', 'file length probe failed',
          fields: {'file': path.basename(audioFile.path), 'err': e.toString()});
    }
    final done = Log.instance.stopwatch('audio', msg: 'decode done', fields: {
      'file': path.basename(audioFile.path),
      'file_bytes': fileBytes
    });
    try {
      final decoded = crispasr.decodeAudioFile(audioFile.path);
      final seconds = decoded.samples.length / decoded.sampleRate;
      done(extra: {
        'via': 'ffi',
        'samples': decoded.samples.length,
        'sr': decoded.sampleRate,
        'duration_s': seconds.toStringAsFixed(2),
      });
      return WavData(
        samples: decoded.samples,
        sampleRate: decoded.sampleRate,
        channels: 1,
      );
    } on UnsupportedError catch (e) {
      Log.instance.w('audio', 'FFI decoder not available, falling back',
          fields: {'file': path.basename(audioFile.path)}, error: e);
    } catch (e, st) {
      Log.instance.w('audio', 'FFI decoder rejected, falling back',
          error: e,
          stack: st,
          fields: {
            'file': path.basename(audioFile.path),
            'file_bytes': fileBytes
          });
    }

    final ext = path.extension(audioFile.path).toLowerCase();

    // The operating system's decoder for AAC: the app bundles none. Media
    // Foundation on Windows, AudioToolbox on macOS/iOS; Android and Linux
    // have their own fallbacks below.
    if (systemAudioAvailable &&
        const {'.m4a', '.m4b', '.aac', '.mp4', '.wma'}.contains(ext)) {
      try {
        final dec = await systemAudioDecode(audioFile.path);
        done(extra: {
          'via': 'system',
          'samples': dec.mono.length,
          'sr': dec.sampleRate,
          'format': ext,
        });
        return WavData(
          samples: dec.mono,
          sampleRate: dec.sampleRate,
          channels: 1,
        );
      } catch (e, st) {
        Log.instance.w('audio', 'system decode failed, falling back',
            error: e,
            stack: st,
            fields: {'file': path.basename(audioFile.path), 'format': ext});
      }
    }

    // On-device glint decode for compressed formats the miniaudio build
    // may lack (mp3 / opus / ogg) — no external ffmpeg required.
    // Preferred over the ffmpeg/MediaCodec fallbacks below when the
    // bundled libglint is present; on failure we fall through to them.
    if (GlintCodecService.isAvailable &&
        GlintCodecService.canDecodePath(audioFile.path)) {
      try {
        final bytes = await audioFile.readAsBytes();
        final dec = const GlintCodecService().decodeBytes(bytes);
        final mono = _downmixToMono(dec.pcm, dec.channels);
        done(extra: {
          'via': 'glint',
          'samples': mono.length,
          'sr': dec.sampleRate,
          'format': ext,
        });
        return WavData(
          samples: mono,
          sampleRate: dec.sampleRate,
          channels: 1,
        );
      } catch (e, st) {
        Log.instance.w('audio', 'glint decode failed, falling back',
            error: e,
            stack: st,
            fields: {'file': path.basename(audioFile.path), 'format': ext});
      }
    }

    // FFmpeg fallback for formats miniaudio doesn't handle (opus,
    // webm, m4a/aac). Convert to 16 kHz mono WAV via pipe. Falls
    // through to the Android MediaCodec fallback (on Android) or
    // the Dart WAV parser when ffmpeg isn't installed.
    if (const {'.opus', '.webm', '.m4a', '.m4b', '.aac', '.mp4', '.wma'}
        .contains(ext)) {
      try {
        final result = await Process.run('ffmpeg', [
          '-y', '-i', audioFile.path,
          '-f', 'wav', '-ac', '1', '-ar', '16000',
          '-acodec', 'pcm_s16le',
          '${audioFile.path}.tmp.wav',
        ]);
        if (result.exitCode == 0) {
          final tmpWav = File('${audioFile.path}.tmp.wav');
          try {
            final decoded = crispasr.decodeAudioFile(tmpWav.path);
            done(extra: {
              'via': 'ffmpeg+ffi',
              'samples': decoded.samples.length,
              'sr': decoded.sampleRate,
              'format': ext,
            });
            return WavData(
              samples: decoded.samples,
              sampleRate: decoded.sampleRate,
              channels: 1,
            );
          } finally {
            try { await tmpWav.delete(); } catch (_) {}
          }
        }
        Log.instance.w('audio', 'ffmpeg conversion failed',
            fields: {'exit': result.exitCode, 'stderr': '${result.stderr}'.substring(0, 200.clamp(0, '${result.stderr}'.length))});
      } catch (e) {
        Log.instance.d('audio', 'ffmpeg not available', fields: {'err': '$e'});
      }
    }

    // Linux without ffmpeg: many desktops have GStreamer's codecs.
    if (Platform.isLinux &&
        const {'.m4a', '.m4b', '.aac', '.mp4', '.wma'}.contains(ext)) {
      final tmpWav = File('${audioFile.path}.gst.wav');
      // gst-launch parses its arguments itself.
      String quoted(String s) =>
          '"${s.replaceAll(r'\', r'\\').replaceAll('"', r'\"')}"';
      try {
        final result = await Process.run('gst-launch-1.0', [
          '-q',
          'filesrc', 'location=${quoted(audioFile.path)}', '!',
          'decodebin', '!', 'audioconvert', '!', 'audioresample', '!',
          'audio/x-raw,format=S16LE,channels=1,rate=16000', '!',
          'wavenc', '!', 'filesink', 'location=${quoted(tmpWav.path)}',
        ]);
        if (result.exitCode == 0) {
          final wav = await _basicWavProcessing(tmpWav);
          done(extra: {
            'via': 'gstreamer',
            'samples': wav.samples.length,
            'sr': wav.sampleRate,
            'format': ext,
          });
          return wav;
        }
      } catch (e) {
        Log.instance.d('audio', 'GStreamer not available',
            fields: {'err': '$e'});
      } finally {
        try {
          await tmpWav.delete();
        } catch (_) {}
      }
    }

    // Android MediaCodec fallback — Android can decode opus/m4a/aac/webm
    // natively via MediaExtractor + MediaCodec. This covers the case where
    // the CrispASR .so was built without CRISPASR_HAVE_OPUS and ffmpeg is
    // unavailable (i.e. every stock Android device).
    if (Platform.isAndroid &&
        const {'.opus', '.webm', '.m4a', '.m4b', '.aac', '.mp4', '.wma'}
            .contains(ext)) {
      try {
        final wavBytes = await _decodeViaMediaCodec(audioFile.path);
        if (wavBytes != null) {
          final tmpWav = File('${audioFile.path}.mc.wav');
          try {
            await tmpWav.writeAsBytes(wavBytes);
            final decoded = crispasr.decodeAudioFile(tmpWav.path);
            done(extra: {
              'via': 'mediacodec+ffi',
              'samples': decoded.samples.length,
              'sr': decoded.sampleRate,
              'format': ext,
            });
            return WavData(
              samples: decoded.samples,
              sampleRate: decoded.sampleRate,
              channels: 1,
            );
          } finally {
            try { await tmpWav.delete(); } catch (_) {}
          }
        }
      } catch (e) {
        Log.instance.w('audio', 'MediaCodec fallback failed',
            fields: {'err': '$e', 'format': ext});
      }
    }

    final wav = await _basicWavProcessing(audioFile);
    Log.instance.i('audio', 'decoded via Dart WAV parser', fields: {
      'file': path.basename(audioFile.path),
      'samples': wav.samples.length,
      'sr': wav.sampleRate,
      'channels': wav.channels,
    });
    return wav;
  }

  /// Decode an audio file to 16 kHz mono PCM WAV bytes using Android's
  /// MediaExtractor + MediaCodec via a platform channel.  Returns null
  /// if the platform side reports failure (unsupported format, I/O error).
  static const _audioDecodeChannel =
      MethodChannel('crisperweaver/audio_decode');

  Future<Uint8List?> _decodeViaMediaCodec(String filePath) async {
    final result = await _audioDecodeChannel.invokeMethod<Uint8List>(
      'decodeToWav',
      {'path': filePath},
    );
    return result;
  }

  /// Average interleaved [pcm] down to a single channel — the transcription
  /// pipeline (like `decodeAudioFile`) works in mono. Pass-through when the
  /// source is already mono.
  static Float32List _downmixToMono(Float32List pcm, int channels) {
    if (channels <= 1) return pcm;
    final frames = pcm.length ~/ channels;
    final out = Float32List(frames);
    for (var f = 0; f < frames; f++) {
      var sum = 0.0;
      final base = f * channels;
      for (var c = 0; c < channels; c++) {
        sum += pcm[base + c];
      }
      out[f] = sum / channels;
    }
    return out;
  }

  /// Basic WAV file processing fallback
  Future<WavData> _basicWavProcessing(File audioFile) async {
    final bytes = await audioFile.readAsBytes();
    final byteData = ByteData.sublistView(bytes);

    if (bytes.length < 12) {
      throw const AudioProcessingException('Invalid WAV file: too short');
    }

    final riff = String.fromCharCodes(bytes.sublist(0, 4));
    final wave = String.fromCharCodes(bytes.sublist(8, 12));

    if (riff != 'RIFF' || wave != 'WAVE') {
      // We only reach this fallback when both the FFI decoder and all
      // platform fallbacks rejected the file. Since v0.8.7 the FFI
      // decoder handles WAV/MP3/FLAC/OGG/Opus/WebM natively; on Android
      // the MediaCodec fallback covers additional formats. If we're
      // still here, the format is genuinely unsupported.
      throw const AudioProcessingException(
        'Unsupported audio format. CrisperWeaver decodes WAV, MP3, '
        'FLAC, OGG, Opus, and WebM natively, and M4A/AAC/WMA through the '
        'system (on Linux: install ffmpeg). Or convert to WAV or MP3 first.',
      );
    }

    int channels = 0;
    int sampleRate = 0;
    int bitsPerSample = 0;
    int dataOffset = -1;
    int dataSize = 0;

    int offset = 12;
    while (offset + 8 <= bytes.length) {
      final chunkId = String.fromCharCodes(bytes.sublist(offset, offset + 4));
      final chunkSize = byteData.getUint32(offset + 4, Endian.little);
      offset += 8;

      if (chunkId == 'fmt ') {
        if (chunkSize < 16) {
          throw const AudioProcessingException('Invalid fmt chunk size');
        }
        channels = byteData.getUint16(offset + 2, Endian.little);
        sampleRate = byteData.getUint32(offset + 4, Endian.little);
        bitsPerSample = byteData.getUint16(offset + 14, Endian.little);
      } else if (chunkId == 'data') {
        dataOffset = offset;
        dataSize = chunkSize;
        if (channels > 0) break;
      }

      offset += chunkSize;
      if (chunkSize % 2 != 0) offset++;
    }

    if (dataOffset == -1) {
      throw const AudioProcessingException('No data chunk found in WAV file');
    }
    if (channels == 0) {
      throw const AudioProcessingException('No fmt chunk found in WAV file');
    }

    final actualDataSize = (bytes.length - dataOffset);
    final sizeToRead = dataSize < actualDataSize ? dataSize : actualDataSize;

    final samplesCount = sizeToRead ~/ (bitsPerSample ~/ 8);
    final samples = Float32List(samplesCount);

    if (bitsPerSample == 16) {
      for (int i = 0; i < samplesCount; i++) {
        final pos = dataOffset + i * 2;
        if (pos + 1 >= bytes.length) break;
        final raw = byteData.getInt16(pos, Endian.little);
        samples[i] = raw / 32768.0;
      }
    } else if (bitsPerSample == 32) {
      for (int i = 0; i < samplesCount; i++) {
        final pos = dataOffset + i * 4;
        if (pos + 3 >= bytes.length) break;
        samples[i] = byteData.getFloat32(pos, Endian.little);
      }
    } else {
      throw AudioProcessingException(
          'Unsupported bits per sample: $bitsPerSample');
    }

    return WavData(
      samples: samples,
      sampleRate: sampleRate,
      channels: channels,
    );
  }

  /// Play audio file for preview
  Future<void> playAudio(File audioFile) async {
    try {
      await _player.setFilePath(audioFile.path);
      await _player.play();
    } catch (e) {
      throw AudioPlaybackException('Failed to play audio: $e');
    }
  }

  /// Stop audio playback
  Future<void> stopPlayback() async {
    await _player.stop();
  }

  /// Get audio file information
  Future<AudioInfo> getAudioInfo(File audioFile) async {
    try {
      await _player.setFilePath(audioFile.path);

      return AudioInfo(
        duration: _player.duration ?? Duration.zero,
        fileName: path.basename(audioFile.path),
        fileSize: await audioFile.length(),
        filePath: audioFile.path,
      );
    } catch (e) {
      throw AudioProcessingException('Failed to get audio info: $e');
    }
  }

  String _getFileExtension(String url) {
    final uri = Uri.parse(url);
    final pathSegments = uri.pathSegments;
    if (pathSegments.isNotEmpty) {
      final fileName = pathSegments.last;
      final lastDot = fileName.lastIndexOf('.');
      if (lastDot != -1) {
        return fileName.substring(lastDot + 1);
      }
    }
    return 'mp3';
  }

  void dispose() {
    _recorder.dispose();
    _player.dispose();
  }
}

class AudioData {
  /// Mono PCM (or left channel for stereo sources).
  final Float32List samples;
  final int sampleRate;
  final Duration duration;
  final int channels;

  /// Right channel PCM — non-null when the source was stereo and
  /// decoded via [decodeAudioFileStereo]. Null for mono sources or
  /// when the stereo C-ABI wasn't available. When non-null, its
  /// length equals [samples.length].
  final Float32List? rightChannel;

  const AudioData({
    required this.samples,
    required this.sampleRate,
    required this.duration,
    required this.channels,
    this.rightChannel,
  });

  /// True when stereo channel data is available.
  bool get isStereo => rightChannel != null && channels >= 2;

  double get durationInSeconds => duration.inMilliseconds / 1000.0;
  int get totalSamples => samples.length;
}

class WavData {
  final Float32List samples;
  final int sampleRate;
  final int channels;

  const WavData({
    required this.samples,
    required this.sampleRate,
    required this.channels,
  });
}

class AudioInfo {
  final Duration duration;
  final String fileName;
  final int fileSize;
  final String filePath;

  const AudioInfo({
    required this.duration,
    required this.fileName,
    required this.fileSize,
    required this.filePath,
  });

  String get formattedDuration {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedFileSize {
    if (fileSize < 1024) {
      return '$fileSize B';
    } else if (fileSize < 1024 * 1024) {
      return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }
}

class AudioProcessingException implements Exception {
  final String message;
  const AudioProcessingException(this.message);
  @override
  String toString() => 'AudioProcessingException: $message';
}

class AudioDownloadException implements Exception {
  final String message;
  const AudioDownloadException(this.message);
  @override
  String toString() => 'AudioDownloadException: $message';
}

class AudioPlaybackException implements Exception {
  final String message;
  const AudioPlaybackException(this.message);
  @override
  String toString() => 'AudioPlaybackException: $message';
}
