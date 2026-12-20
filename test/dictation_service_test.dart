import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crisper_weaver/services/baked_catalog_loader.dart';
import 'package:crisper_weaver/services/dictation_service.dart';
import 'package:crisper_weaver/services/memory_estimator.dart';
import 'package:crisper_weaver/services/transcription_worker.dart';
import 'package:crisper_weaver/utils/app_storage.dart';
import 'package:flutter/services.dart'
    show MethodCall, MissingPluginException, PlatformException;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

const _nano = 'cohere-transcribe-2-nano-q5_k';

// Exercise the real worker pool, replacing only the native session. Record
// the request at shutdown so the test also checks that cleanup was awaited.
Future<void> _worker(TranscriptionWorkerArgs args, {bool fail = false}) async {
  final commands = ReceivePort();
  args.readySendPort.send(commands.sendPort);
  args.readySendPort.send({'type': 'ready'});
  final request = <String, Object?>{'backend': args.backend};
  await for (final Object? message in commands) {
    final job = message as Map<String, Object?>;
    if (job['type'] == 'shutdown') {
      File('${args.modelPath}.closed').writeAsStringSync(jsonEncode(request));
      commands.close();
      return;
    }
    request['language'] = job['language'];
    request['samples'] = job['samples'] as Float32List;
    final reply = job['replyPort'] as SendPort;
    reply.send(fail
        ? {'type': 'error', 'message': 'sensitive details: ${args.modelPath}'}
        : {
            'type': 'done',
            'segments': [
              {'text': '  Bonjour,'},
              {'text': ' '},
              {'text': ' ça va ? '},
            ],
          });
  }
}

Future<void> _failedWorker(TranscriptionWorkerArgs args) =>
    _worker(args, fail: true);

Matcher _throwsCode(String code) => throwsA(isA<PlatformException>()
    .having((e) => e.code, 'code', code)
    .having((e) => e.message, 'message', isNull)
    .having((e) => e.details, 'details', isNull));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory root;
  late File model;
  late MemoryEstimator memory;
  late DictationService service;
  // Include a non-zero byte offset and both limits of signed PCM16.
  final pcm = Uint8List.sublistView(
      Uint8List.fromList([42, 0, 128, 0, 0, 255, 127]), 1);
  final call = MethodCall('transcribe', pcm);

  setUp(() async {
    root = await Directory.systemTemp.createTemp('cw_dictation_');
    AppStorage.rootForTest = root;
    model = File(p.join(root.path, '$_nano.gguf'));
    SharedPreferences.setMockInitialValues({
      'custom_models_dir': root.path,
      'default_model': _nano,
      'default_language': 'fr',
      'hf_user_repos': '[{"repoId":"test/repo","backend":"whisper"}]',
    });
    memory = MemoryEstimator()
      ..physicalMemoryBytesForTest = 4 * 1024 * 1024 * 1024;
    service = DictationService(workerEntry: _worker, memory: memory);
  });

  tearDown(() async {
    AppStorage.rootForTest = null;
    BakedCatalogLoader.reset();
    await root.delete(recursive: true);
  });

  Map<String, dynamic> closedRequest() =>
      jsonDecode(File('${model.path}.closed').readAsStringSync())
          as Map<String, dynamic>;

  test('baked Cohere Q5 uses French and signed PCM without network probes',
      () async {
    await model.writeAsBytes(Uint8List(512));
    var httpClients = 0;
    final text = await HttpOverrides.runZoned<Future<String>>(
      () => service.handle(call),
      createHttpClient: (_) {
        httpClients++;
        throw StateError('Network access during dictation');
      },
    );
    expect(httpClients, 0);
    expect(text, 'Bonjour, ça va ?');
    expect(closedRequest(), {
      'backend': 'cohere_v2',
      'language': 'fr',
      'samples': [-1.0, 0.0, 32767 / 32768],
    });
  });

  test('auto is explicit for Cohere 2 and omitted for Whisper', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('default_language', 'auto');
    await model.writeAsBytes(Uint8List(512));
    await service.handle(call);
    expect(closedRequest()['language'], 'auto');

    await prefs.setString('default_model', 'tiny');
    await prefs.remove('custom_models_dir');
    model = File(p.join(root.path, 'models', 'whisper_cpp', 'ggml-tiny.bin'));
    await model.create(recursive: true);
    await model.writeAsBytes(Uint8List(512));
    await service.handle(call);
    expect(closedRequest()['backend'], 'whisper');
    expect(closedRequest()['language'], isNull);
  });

  test('invalid input fails before invoking the worker and silence is empty',
      () async {
    for (final invalid in [
      null,
      'path',
      Uint8List(0),
      Uint8List(3),
      Uint8List(960002),
    ]) {
      await expectLater(
        service.handle(MethodCall('transcribe', invalid)),
        _throwsCode('audio'),
      );
    }
    final silence = MethodCall('transcribe', Uint8List(960000));
    expect(await service.handle(silence), '');
    await expectLater(service.handle(const MethodCall('unknown')),
        throwsA(isA<MissingPluginException>()));
  });

  test('missing, incomplete and unknown models fail closed', () async {
    await expectLater(service.handle(call), _throwsCode('model'));
    await model.writeAsBytes(Uint8List(10));
    await expectLater(service.handle(call), _throwsCode('model'));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('default_model', 'missing-model');
    await expectLater(service.handle(call), _throwsCode('model'));
  });

  test('a companion model or a model requiring one cannot run alone', () async {
    final prefs = await SharedPreferences.getInstance();
    for (final id in ['mimo-tokenizer-q4_k', 'mimo-asr-q4_k']) {
      await prefs.setString('default_model', id);
      await File(p.join(root.path, '$id.gguf')).writeAsBytes(Uint8List(512));
      await expectLater(service.handle(call), _throwsCode('model'));
    }
  });

  test('preflight rejects a model before allocating a session', () async {
    await model.writeAsBytes(Uint8List(512));
    memory.physicalMemoryBytesForTest = 256 * 1024 * 1024;
    await expectLater(service.handle(call), _throwsCode('memory'));
    expect(File('${model.path}.closed').existsSync(), isFalse);
  });

  test('decode errors are sanitized and the worker is closed', () async {
    await model.writeAsBytes(Uint8List(512));
    service = DictationService(workerEntry: _failedWorker, memory: memory);
    await expectLater(service.handle(call), _throwsCode('transcription'));
    expect(closedRequest()['backend'], 'cohere_v2');
  });
}
