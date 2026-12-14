import 'dart:ffi';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';

/// Whether [systemAudioDecode] can be tried on this platform.
bool get systemAudioAvailable =>
    Platform.isMacOS || Platform.isIOS || Platform.isWindows;

/// Decodes the file at [path] with the operating system's codecs, mixed down
/// to mono at its own sample rate. Throws a [FormatException] when the system
/// cannot read it. Runs on a separate isolate.
Future<({Float32List mono, int sampleRate})> systemAudioDecode(String path) =>
    Isolate.run(() => Platform.isWindows ? _windows(path) : _apple(path));

const _frames = 8192;

/// Collects interleaved float PCM as mono.
final class _Mono {
  _Mono(this.channels);
  final int channels;
  final _parts = BytesBuilder(copy: false);

  void add(Pointer<Float> pcm, int frames) {
    final source = pcm.asTypedList(frames * channels);
    final out = Float32List(frames);
    for (var f = 0, i = 0; f < frames; f++) {
      var sum = 0.0;
      for (var c = 0; c < channels; c++) {
        sum += source[i++];
      }
      out[f] = sum / channels;
    }
    _parts.add(out.buffer.asUint8List());
  }

  ({Float32List mono, int sampleRate}) finish(int sampleRate) {
    final bytes = _parts.takeBytes();
    if (bytes.isEmpty) throw const FormatException('The file has no audio');
    return (
      mono: bytes.buffer.asFloat32List(
        bytes.offsetInBytes,
        bytes.lengthInBytes ~/ 4,
      ),
      sampleRate: sampleRate,
    );
  }
}

// ---------------------------------------------------------------------------
// macOS / iOS: ExtendedAudioFile, a plain C API of AudioToolbox.

final class _StreamDescription extends Struct {
  @Double()
  external double sampleRate;
  @Uint32()
  external int formatId;
  @Uint32()
  external int formatFlags;
  @Uint32()
  external int bytesPerPacket;
  @Uint32()
  external int framesPerPacket;
  @Uint32()
  external int bytesPerFrame;
  @Uint32()
  external int channelsPerFrame;
  @Uint32()
  external int bitsPerChannel;
  @Uint32()
  external int reserved;
}

/// AudioBufferList with its one buffer.
final class _BufferList extends Struct {
  @Uint32()
  external int count;
  @Uint32()
  external int padding;
  @Uint32()
  external int channels;
  @Uint32()
  external int byteSize;
  external Pointer<Void> data;
}

int _code(String four) =>
    four.codeUnits.fold(0, (value, unit) => value << 8 | unit);

({Float32List mono, int sampleRate}) _apple(String path) {
  DynamicLibrary framework(String name) =>
      DynamicLibrary.open('/System/Library/Frameworks/$name.framework/$name');
  final foundation = framework('CoreFoundation');
  final toolbox = framework('AudioToolbox');
  final createUrl = foundation
      .lookupFunction<
        Pointer<Void> Function(Pointer<Void>, Pointer<Utf8>, Long, Uint8),
        Pointer<Void> Function(Pointer<Void>, Pointer<Utf8>, int, int)
      >('CFURLCreateFromFileSystemRepresentation');
  final release = foundation
      .lookupFunction<
        Void Function(Pointer<Void>),
        void Function(Pointer<Void>)
      >('CFRelease');
  final open = toolbox
      .lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Pointer<Void>>),
        int Function(Pointer<Void>, Pointer<Pointer<Void>>)
      >('ExtAudioFileOpenURL');
  final get = toolbox
      .lookupFunction<
        Int32 Function(Pointer<Void>, Uint32, Pointer<Uint32>, Pointer<Void>),
        int Function(Pointer<Void>, int, Pointer<Uint32>, Pointer<Void>)
      >('ExtAudioFileGetProperty');
  final set = toolbox
      .lookupFunction<
        Int32 Function(Pointer<Void>, Uint32, Uint32, Pointer<Void>),
        int Function(Pointer<Void>, int, int, Pointer<Void>)
      >('ExtAudioFileSetProperty');
  final read = toolbox
      .lookupFunction<
        Int32 Function(Pointer<Void>, Pointer<Uint32>, Pointer<_BufferList>),
        int Function(Pointer<Void>, Pointer<Uint32>, Pointer<_BufferList>)
      >('ExtAudioFileRead');
  final dispose = toolbox
      .lookupFunction<
        Int32 Function(Pointer<Void>),
        int Function(Pointer<Void>)
      >('ExtAudioFileDispose');

  return using((arena) {
    void check(int status) {
      if (status != 0) {
        throw FormatException('AudioToolbox cannot decode this file ($status)');
      }
    }

    final name = path.toNativeUtf8(allocator: arena);
    final url = createUrl(nullptr, name, name.length, 0);
    if (url == nullptr) throw const FormatException('Unusable file name');
    final slot = arena<Pointer<Void>>();
    final int opened;
    try {
      opened = open(url, slot);
    } finally {
      release(url);
    }
    check(opened);
    final file = slot.value;
    try {
      final format = arena<_StreamDescription>();
      final size = arena<Uint32>()..value = sizeOf<_StreamDescription>();
      check(get(file, _code('ffmt'), size, format.cast()));
      final rate = format.ref.sampleRate.round();
      final channels = format.ref.channelsPerFrame;
      if (rate <= 0 || channels < 1 || channels > 32) {
        throw const FormatException('Unusable audio format');
      }
      format.ref
        ..formatId = _code('lpcm')
        ..formatFlags =
            1 |
            8 // float, packed
        ..framesPerPacket = 1
        ..bytesPerFrame = 4 * channels
        ..bytesPerPacket = 4 * channels
        ..bitsPerChannel = 32
        ..reserved = 0;
      check(
        set(file, _code('cfmt'), sizeOf<_StreamDescription>(), format.cast()),
      );
      final pcm = arena<Float>(_frames * channels);
      final list = arena<_BufferList>();
      final count = arena<Uint32>();
      final out = _Mono(channels);
      while (true) {
        count.value = _frames;
        list.ref
          ..count = 1
          ..channels = channels
          ..byteSize = _frames * channels * 4
          ..data = pcm.cast();
        check(read(file, count, list));
        if (count.value == 0) return out.finish(rate);
        out.add(pcm, count.value);
      }
    } finally {
      dispose(file);
    }
  });
}

// ---------------------------------------------------------------------------
// Windows: the Media Foundation source reader. COM objects are called through
// their method tables; the numbers are positions in mfobjects.h/mfreadwrite.h.

typedef _Object = Pointer<Pointer<Pointer<Void>>>;

Pointer<NativeFunction<T>> _method<T extends Function>(_Object o, int index) =>
    o.value[index].cast();

void _releaseObject(_Object o) {
  if (o != nullptr) {
    _method<Uint32 Function(_Object)>(o, 2).asFunction<int Function(_Object)>()(
      o,
    );
  }
}

Pointer<Uint8> _guid(Arena arena, String text) {
  final hex = text.replaceAll('-', '');
  final b = [
    for (var i = 0; i < 32; i += 2)
      int.parse(hex.substring(i, i + 2), radix: 16),
  ];
  // The first three groups are little-endian in memory.
  const order = [3, 2, 1, 0, 5, 4, 7, 6, 8, 9, 10, 11, 12, 13, 14, 15];
  final out = arena<Uint8>(16);
  for (var i = 0; i < 16; i++) {
    out[i] = b[order[i]];
  }
  return out;
}

({Float32List mono, int sampleRate}) _windows(String path) {
  final DynamicLibrary ole, platform, reading;
  try {
    ole = DynamicLibrary.open('ole32.dll');
    platform = DynamicLibrary.open('mfplat.dll');
    reading = DynamicLibrary.open('mfreadwrite.dll');
  } on ArgumentError {
    throw const FormatException(
      'This Windows has no Media Foundation. On Windows N editions, install '
      'the Media Feature Pack',
    );
  }
  final initialize = ole
      .lookupFunction<
        Int32 Function(Pointer<Void>, Uint32),
        int Function(Pointer<Void>, int)
      >('CoInitializeEx');
  final uninitialize = ole.lookupFunction<Void Function(), void Function()>(
    'CoUninitialize',
  );
  final startup = platform
      .lookupFunction<Int32 Function(Uint32, Uint32), int Function(int, int)>(
        'MFStartup',
      );
  final shutdown = platform.lookupFunction<Int32 Function(), int Function()>(
    'MFShutdown',
  );
  final createType = platform
      .lookupFunction<
        Int32 Function(Pointer<_Object>),
        int Function(Pointer<_Object>)
      >('MFCreateMediaType');
  final createReader = reading
      .lookupFunction<
        Int32 Function(Pointer<Utf16>, Pointer<Void>, Pointer<_Object>),
        int Function(Pointer<Utf16>, Pointer<Void>, Pointer<_Object>)
      >('MFCreateSourceReaderFromURL');

  void check(int result) {
    if (result < 0) {
      final code = result.toUnsigned(32).toRadixString(16);
      throw FormatException('Windows cannot decode this file (0x$code)');
    }
  }

  // Everything below runs without a suspension, so on one thread.
  final initialized = initialize(nullptr, 0) >= 0;
  var started = false;
  try {
    check(startup(0x00020070, 1));
    started = true;
    return using((arena) {
      final slot = arena<_Object>();
      _Object take(int result) {
        check(result);
        final object = slot.value;
        arena.using(object, _releaseObject);
        return object;
      }

      final major = _guid(arena, '48eba18e-f8c9-4687-bf11-0a74c9f96a8f');
      final subtype = _guid(arena, 'f7e34c9a-42e8-4714-b74b-cb29d72c35e5');
      final audio = _guid(arena, '73647561-0000-0010-8000-00aa00389b71');
      final float = _guid(arena, '00000003-0000-0010-8000-00aa00389b71');
      final rateKey = _guid(arena, '5faeeae7-0290-4c31-9e8a-c534f68d9dba');
      final channelKey = _guid(arena, '37e48bf5-645e-4c5b-89de-ada9e29b696a');

      final reader = take(
        createReader(path.toNativeUtf16(allocator: arena), nullptr, slot),
      );
      const all = 0xfffffffe, firstAudio = 0xfffffffd;
      final select = _method<Int32 Function(_Object, Uint32, Int32)>(
        reader,
        4,
      ).asFunction<int Function(_Object, int, int)>();
      check(select(reader, all, 0));
      check(select(reader, firstAudio, 1));

      final wanted = take(createType(slot));
      final setGuid =
          _method<Int32 Function(_Object, Pointer<Uint8>, Pointer<Uint8>)>(
            wanted,
            24,
          ).asFunction<
            int Function(_Object, Pointer<Uint8>, Pointer<Uint8>)
          >();
      check(setGuid(wanted, major, audio));
      check(setGuid(wanted, subtype, float));
      check(
        _method<Int32 Function(_Object, Uint32, Pointer<Void>, _Object)>(
          reader,
          7,
        ).asFunction<
          int Function(_Object, int, Pointer<Void>, _Object)
        >()(reader, firstAudio, nullptr, wanted),
      );
      (int, int) format() {
        final type = take(
          _method<Int32 Function(_Object, Uint32, Pointer<_Object>)>(
            reader,
            6,
          ).asFunction<int Function(_Object, int, Pointer<_Object>)>()(
            reader,
            firstAudio,
            slot,
          ),
        );
        final getNumber =
            _method<Int32 Function(_Object, Pointer<Uint8>, Pointer<Uint32>)>(
              type,
              7,
            ).asFunction<
              int Function(_Object, Pointer<Uint8>, Pointer<Uint32>)
            >();
        final number = arena<Uint32>();
        check(getNumber(type, rateKey, number));
        final rate = number.value;
        check(getNumber(type, channelKey, number));
        return (rate, number.value);
      }

      var (rate, channels) = format();
      var out = _Mono(channels);
      final read =
          _method<
                Int32 Function(
                  _Object,
                  Uint32,
                  Uint32,
                  Pointer<Uint32>,
                  Pointer<Uint32>,
                  Pointer<Int64>,
                  Pointer<_Object>,
                )
              >(reader, 9)
              .asFunction<
                int Function(
                  _Object,
                  int,
                  int,
                  Pointer<Uint32>,
                  Pointer<Uint32>,
                  Pointer<Int64>,
                  Pointer<_Object>,
                )
              >();
      final flags = arena<Uint32>(), length = arena<Uint32>();
      final sampleSlot = arena<_Object>(), bufferSlot = arena<_Object>();
      final bytes = arena<Pointer<Float>>();
      var any = false;
      while (true) {
        sampleSlot.value = nullptr;
        check(
          read(reader, firstAudio, 0, nullptr, flags, nullptr, sampleSlot),
        );
        final sample = sampleSlot.value;
        try {
          if (flags.value & 1 != 0) {
            throw const FormatException('Windows cannot decode this file');
          }
          if (flags.value & 0x20 != 0) {
            // HE-AAC shows its real rate only once decoded.
            final next = format();
            if (next != (rate, channels)) {
              if (any) {
                throw const FormatException('The audio format changes midway');
              }
              (rate, channels) = next;
              out = _Mono(channels);
            }
          }
          if (sample != nullptr) {
            check(
              _method<Int32 Function(_Object, Pointer<_Object>)>(
                sample,
                41,
              ).asFunction<int Function(_Object, Pointer<_Object>)>()(
                sample,
                bufferSlot,
              ),
            );
            final buffer = bufferSlot.value;
            try {
              check(
                _method<
                      Int32 Function(
                        _Object,
                        Pointer<Pointer<Float>>,
                        Pointer<Uint32>,
                        Pointer<Uint32>,
                      )
                    >(buffer, 3)
                    .asFunction<
                      int Function(
                        _Object,
                        Pointer<Pointer<Float>>,
                        Pointer<Uint32>,
                        Pointer<Uint32>,
                      )
                    >()(buffer, bytes, nullptr, length),
              );
              out.add(bytes.value, length.value ~/ (4 * channels));
              any = true;
              _method<Int32 Function(_Object)>(
                buffer,
                4,
              ).asFunction<int Function(_Object)>()(buffer);
            } finally {
              _releaseObject(buffer);
            }
          }
        } finally {
          _releaseObject(sample);
        }
        if (flags.value & 2 != 0) return out.finish(rate);
      }
    });
  } finally {
    if (started) shutdown();
    if (initialized) uninitialize();
  }
}
