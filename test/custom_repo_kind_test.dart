// Issue #48: a model added from a Hugging Face repo must land in its own
// category (Translate, TTS, …), not always in ASR, and stay there after the
// download and after a restart.
import 'dart:io';

import 'package:crisper_weaver/l10n/generated/app_localizations.dart';
import 'package:crisper_weaver/main.dart' show modelServiceProvider;
import 'package:crisper_weaver/screens/model_management_screen.dart';
import 'package:crisper_weaver/services/baked_catalog_loader.dart';
import 'package:crisper_weaver/services/model_service.dart';
import 'package:crisper_weaver/services/settings_service.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Repo implements HttpClientAdapter {
  _Repo(this.arch);
  final String? arch;

  @override
  Future<ResponseBody> fetch(RequestOptions options,
          Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async =>
      ResponseBody.fromString(
        '{"siblings": [{"rfilename": "model-q4_k.gguf", "size": 300}]'
        '${arch == null ? '' : ', "gguf": {"architecture": "$arch"}'}}',
        200,
        headers: {
          Headers.contentTypeHeader: [Headers.jsonContentType],
        },
      );

  @override
  void close({bool force = false}) {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory models;
  late SettingsService settings;

  setUp(() async {
    BakedCatalogLoader.loadFromString('[]');
    models = Directory.systemTemp.createTempSync('custom_kind_');
    SharedPreferences.setMockInitialValues({'custom_models_dir': models.path});
    settings = SettingsService(await SharedPreferences.getInstance());
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (_) async => models.path);
  });
  tearDown(() => models.deleteSync(recursive: true));

  ModelService service({String? arch, String? detected}) => ModelService(
        settings,
        dio: Dio()..httpClientAdapter = _Repo(arch),
        detectBackend: (_) => detected,
      );

  Future<ModelDefinition> add(ModelService svc, String backend,
          {ModelKind? kind}) async =>
      (await svc.probeHfRepoForBackend(
              repoId: 'me/mt', backend: backend, kind: kind))
          .single;

  Future<ModelInfo> listed(ModelService svc) async =>
      (await svc.getWhisperCppModels())
          .singleWhere((m) => m.name == 'me__mt--model-q4_k');

  test('a translation backend puts the model in Translate', () async {
    final svc = service();
    for (final b in ['m2m100', 'madlad', 'marian']) {
      expect((await add(svc, b)).kind, ModelKind.translate, reason: b);
    }
    expect((await listed(svc)).kind, ModelKind.translate);
  });

  test('auto reads the architecture Hugging Face reports', () async {
    for (final (arch, kind, backend, expected) in [
      ('m2m100', null, 'm2m100', ModelKind.translate),
      ('t5', null, 'madlad', ModelKind.translate),
      ('marian', ModelKind.translate, 'marian', ModelKind.translate),
      // Not a CrispASR translator: a translation LLM.
      (
        'hunyuan-dense',
        ModelKind.translate,
        'llm-translate',
        ModelKind.translate
      ),
      ('llama', ModelKind.chatLlm, 'chat', ModelKind.chatLlm),
      ('whatever', null, 'whisper', ModelKind.asr),
      (null, ModelKind.tts, 'whisper', ModelKind.tts),
    ]) {
      final def = await add(service(arch: arch), 'auto', kind: kind);
      expect((def.backend, def.kind), (backend, expected), reason: '$arch');
    }
  });

  test('the file corrects backend and category, also after a restart',
      () async {
    final first = service(detected: 'm2m100');
    await first.initialize();
    final def = await add(first, 'auto');
    expect(def.kind, ModelKind.asr, reason: 'nothing known yet');
    first.overrideBackend(def.name, 'm2m100');
    expect((await listed(first)).kind, ModelKind.translate);

    File('${models.path}/model-q4_k.gguf').writeAsBytesSync(Uint8List(300));
    final row = await listed(service(detected: 'm2m100'));
    expect((row.backend, row.kind, row.isDownloaded),
        ('m2m100', ModelKind.translate, true));
  });

  test('a chosen category survives the correction and a restart', () async {
    final first = service();
    final def = await add(first, 'gemma4-e2b', kind: ModelKind.translate);
    first.overrideBackend(def.name, 'qwen3');
    expect(first.lookupDefinition(def.name)!.kind, ModelKind.translate);
    expect((await listed(service())).kind, ModelKind.translate);
  });

  test('a repo can be forgotten after its backend was corrected', () async {
    final svc = service();
    final def = await add(svc, 'auto');
    svc.overrideBackend(def.name, 'm2m100');
    svc.removeUserHfRepo(repoId: 'me/mt', backend: 'auto');
    expect(svc.lookupDefinition(def.name), isNull);
    expect(settings.hfUserRepos, isEmpty);
  });

  test('every catalogued main model agrees with kindForBackend', () {
    for (final b in ['piper', 'zonos', 'melotts', 'arktts']) {
      expect(ModelCatalog.kindForBackend(b), ModelKind.tts, reason: b);
    }
    expect(ModelCatalog.kindForBackend('pcs'), ModelKind.punc);
    expect(ModelCatalog.kindForBackend('mt3'), ModelKind.music);
    expect(ModelCatalog.kindForBackend('opus-mt'), ModelKind.translate);
  });

  testWidgets('the dialog offers a category and filters the backends',
      (tester) async {
    tester.view.physicalSize = const Size(1200, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    settings.experimentalFeatures = true; // shows the button
    final svc = service(arch: 'hunyuan-dense');
    // The screen's automatic refresh would keep the button disabled.
    await tester.runAsync(() => svc.refreshAvailableQuants());
    await tester.runAsync(() => svc.getWhisperCppModels());
    await tester.pumpWidget(ProviderScope(
      overrides: [
        settingsServiceProvider.overrideWithValue(settings),
        modelServiceProvider.overrideWithValue(svc),
      ],
      child: const MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: ModelManagementScreen(),
      ),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 5; i++) {
        await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await settle();
    await tester.tap(find.byTooltip('Add from HuggingFace repo…'));
    await settle();
    await tester.enterText(find.byType(TextField).last, 'me/mt');
    await tester.tap(find.text('Detect from the model'));
    await settle();
    await tester.tap(find.text('Translate').last);
    await settle();
    await tester.tap(find.text('auto'));
    await settle();
    expect(find.text('madlad'), findsWidgets);
    expect(find.text('llm-translate'), findsWidgets);
    expect(find.text('parakeet'), findsNothing);
    await tester.tap(find.text('auto').last);
    await settle();
    await tester.tap(find.text('Probe'));
    await settle();

    final def = svc.lookupDefinition('me__mt--model-q4_k');
    expect((def?.backend, def?.kind), ('llm-translate', ModelKind.translate));
    expect(settings.hfUserRepos.single['kind'], 'translate');
  });
}
