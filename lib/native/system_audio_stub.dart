import 'dart:typed_data';

/// Web: no system decoder.
bool get systemAudioAvailable => false;

Future<({Float32List mono, int sampleRate})> systemAudioDecode(String path) =>
    throw UnsupportedError('No system audio decoder on this platform');
