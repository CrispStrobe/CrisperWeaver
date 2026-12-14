// The operating system's AAC decoder: AudioToolbox on macOS, Media Foundation
// on Windows. Skipped on Linux, which uses ffmpeg or GStreamer.
import 'dart:io';
import 'dart:math' as math;

import 'package:crisper_weaver/native/system_audio_native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const fixtures = 'test/fixtures/system_audio';
  final skip = systemAudioAvailable ? null : 'no system decoder here';

  for (final name in ['stereo_lc.aac', 'stereo_lc.m4a', 'stereo_he.aac']) {
    test('$name decodes completely, as mono', () async {
      final audio = await systemAudioDecode('$fixtures/$name');
      expect(audio.sampleRate, 44100);
      expect(audio.mono.length / audio.sampleRate, closeTo(4.07, 0.1));
      // Measured on the middle, away from the encoder's fade-in and padding.
      final middle = audio.mono.sublist(44100, 3 * 44100);
      final energy = middle.fold(0.0, (sum, x) => sum + x * x);
      expect(math.sqrt(energy / middle.length), closeTo(0.073, 0.01));
    }, skip: skip);
  }

  test('file names with spaces and umlauts work', () async {
    final folder = await Directory.systemTemp.createTemp('system_audio');
    addTearDown(() => folder.delete(recursive: true));
    final copy = await File('$fixtures/stereo_lc.m4a')
        .copy('${folder.path}/Über uns, 2.m4a');
    expect((await systemAudioDecode(copy.path)).sampleRate, 44100);
  }, skip: skip);

  test('missing and broken files throw', () async {
    final folder = await Directory.systemTemp.createTemp('system_audio');
    addTearDown(() => folder.delete(recursive: true));
    final junk = File('${folder.path}/junk.m4a')..writeAsStringSync('not audio');
    await expectLater(systemAudioDecode(junk.path), throwsFormatException);
    await expectLater(
        systemAudioDecode('${folder.path}/none.m4a'), throwsFormatException);
  }, skip: skip);
}
