import 'dart:io';
import 'dart:typed_data';

/// Appends mono float PCM to a 16-bit WAV file as it arrives, so a long
/// live session never holds its audio in memory. The header carries the
/// final sizes once [close] runs; a file left by a crash still opens in
/// most players (sizes 0 = "read to the end").
class StreamingWavWriter {
  StreamingWavWriter._(this.path, this._raf, this.sampleRate);

  /// Creates (or truncates) [path], parent directories included.
  factory StreamingWavWriter.open(String path, {int sampleRate = 16000}) {
    File(path).parent.createSync(recursive: true);
    final raf = File(path).openSync(mode: FileMode.write);
    raf.writeFromSync(header(sampleRate, 0));
    return StreamingWavWriter._(path, raf, sampleRate);
  }

  final String path;
  final int sampleRate;
  final RandomAccessFile _raf;
  int _samples = 0;
  bool _closed = false;

  int get samples => _samples;
  double get seconds => _samples / sampleRate;
  bool get isClosed => _closed;

  /// Append [pcm] (−1…1, clipped).
  void add(Float32List pcm) {
    if (_closed || pcm.isEmpty) return;
    final b = ByteData(pcm.length * 2);
    for (var i = 0; i < pcm.length; i++) {
      final v = (pcm[i].clamp(-1.0, 1.0) * 32767).round();
      b.setInt16(i * 2, v, Endian.little);
    }
    _raf.writeFromSync(b.buffer.asUint8List());
    _samples += pcm.length;
  }

  /// Append [n] samples of silence.
  void addSilence(int n) {
    if (_closed || n <= 0) return;
    _raf.writeFromSync(Uint8List(n * 2));
    _samples += n;
  }

  /// Write the final header and close. Idempotent.
  void close() {
    if (_closed) return;
    _closed = true;
    _raf.setPositionSync(0);
    _raf.writeFromSync(header(sampleRate, _samples));
    _raf.closeSync();
  }

  /// A 44-byte PCM16 mono WAV header for [samples] samples.
  static Uint8List header(int sampleRate, int samples) {
    final dataBytes = samples * 2;
    final b = ByteData(44);
    void tag(int at, String s) {
      for (var i = 0; i < 4; i++) {
        b.setUint8(at + i, s.codeUnitAt(i));
      }
    }

    tag(0, 'RIFF');
    b.setUint32(4, 36 + dataBytes, Endian.little);
    tag(8, 'WAVE');
    tag(12, 'fmt ');
    b.setUint32(16, 16, Endian.little);
    b.setUint16(20, 1, Endian.little); // PCM
    b.setUint16(22, 1, Endian.little); // mono
    b.setUint32(24, sampleRate, Endian.little);
    b.setUint32(28, sampleRate * 2, Endian.little);
    b.setUint16(32, 2, Endian.little);
    b.setUint16(34, 16, Endian.little);
    tag(36, 'data');
    b.setUint32(40, dataBytes, Endian.little);
    return b.buffer.asUint8List();
  }
}
