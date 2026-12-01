import 'dart:io';
import 'dart:typed_data';

import 'package:crisper_weaver/utils/streaming_wav_writer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory dir;
  setUp(() => dir = Directory.systemTemp.createTempSync('wav-writer-'));
  tearDown(() => dir.deleteSync(recursive: true));

  test('appends PCM16 and fixes the header on close', () {
    final path = p.join(dir.path, 'sub', 'a.wav');
    final w = StreamingWavWriter.open(path, sampleRate: 16000);
    w.add(Float32List.fromList([0, 0.5, -1, 2]));
    w.addSilence(3);
    expect(w.samples, 7);
    w.close();
    w.close(); // idempotent
    final bytes = File(path).readAsBytesSync();
    expect(bytes.length, 44 + 14);
    final b = ByteData.sublistView(bytes);
    expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF');
    expect(b.getUint32(4, Endian.little), 36 + 14);
    expect(b.getUint32(24, Endian.little), 16000);
    expect(b.getUint32(40, Endian.little), 14);
    expect(b.getInt16(44, Endian.little), 0);
    expect(b.getInt16(46, Endian.little), 16384);
    expect(b.getInt16(48, Endian.little), -32767);
    expect(b.getInt16(50, Endian.little), 32767); // clipped
    expect(b.getInt16(52, Endian.little), 0);
    expect(w.seconds, closeTo(7 / 16000, 1e-9));
  });

  test('writes after close are ignored', () {
    final w = StreamingWavWriter.open(p.join(dir.path, 'b.wav'));
    w.close();
    w.add(Float32List(10));
    expect(w.samples, 0);
  });
}
