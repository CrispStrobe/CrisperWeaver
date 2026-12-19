// Regression for #55: real filesystem writes by the services that populate
// the portable Windows data folder, plus ModelService's custom override.
import 'dart:io';

import 'package:crisper_weaver/services/batch_persistence_service.dart';
import 'package:crisper_weaver/services/batch_queue_service.dart';
import 'package:crisper_weaver/services/crash_breadcrumb_service.dart';
import 'package:crisper_weaver/services/history_service.dart';
import 'package:crisper_weaver/services/log_service.dart';
import 'package:crisper_weaver/services/model_service.dart';
import 'package:crisper_weaver/services/settings_service.dart';
import 'package:crisper_weaver/utils/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late Directory data;
  late Directory oldDocuments;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('cw-storage-services-');
    final bundle = await Directory(
      p.join(temp.path, 'portable-bundle'),
    ).create();
    final executable = File(p.join(bundle.path, 'crisper_weaver.exe'));
    await executable.writeAsString('fake executable');
    await File(p.join(bundle.path, AppStorage.portableMarker)).create();
    oldDocuments = await Directory(p.join(temp.path, 'Documents')).create();
    // Legacy storage must remain untouched, even if it is from an old release
    // (these common names could also belong to a different application).
    await Directory(p.join(oldDocuments.path, 'history')).create();
    await File(
      p.join(oldDocuments.path, 'history', 'legacy.json'),
    ).writeAsString('old user data');
    data = await AppStorage.resolveRoot(
      isWindows: true,
      executablePath: executable.path,
      documentsDirectory: () async => oldDocuments,
      supportDirectory: () async => Directory(p.join(temp.path, 'support')),
    );
    expect(data.path, p.join(bundle.path, AppStorage.directoryName));
    AppStorage.rootForTest = data;
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() async {
    await Log.instance.enableFileSink(false);
    CrashBreadcrumb.directoryForTest = null;
    AppStorage.rootForTest = null;
    await temp.delete(recursive: true);
  });

  Future<SettingsService> settings() async =>
      SettingsService(await SharedPreferences.getInstance());

  test(
    'startup services write files below the resolved application root',
    () async {
      final history = HistoryService();
      final entry = await history.save(engineId: 'test', segments: const []);
      expect(
        await File(p.join(data.path, 'history', '${entry.id}.json')).exists(),
        isTrue,
      );
      expect((await HistoryService().loadEntry(entry.id))?.id, entry.id);

      final batch = BatchPersistenceService();
      await batch.saveJob(
        BatchJob(
          id: 'one',
          filePath: p.join(temp.path, 'audio.wav'),
          createdAt: DateTime.utc(2026),
        ),
      );
      expect(
        await File(
          p.join(data.path, 'batch', 'default', 'job-one.json'),
        ).exists(),
        isTrue,
      );
      expect((await BatchPersistenceService().loadAllJobs()).single.id, 'one');

      await CrashBreadcrumb.initialize();
      CrashBreadcrumb.record(
        NativeOperationRecord(phase: 'test', startedAtUtc: DateTime.utc(2026)),
      );
      expect(
        await File(
          p.join(data.path, 'diagnostics', CrashBreadcrumb.fileName),
        ).exists(),
        isTrue,
      );
      expect(CrashBreadcrumb.takePending()?.phase, 'test');

      await Log.instance.enableFileSink(true);
      expect(Log.instance.fileSinkEnabled, isTrue);
      await Log.instance.logBootBanner();
      final exported = await Log.instance.exportToFile();
      await Log.instance.enableFileSink(false);
      final sessionLog = File(p.join(data.path, 'logs', 'session.log'));
      expect(await sessionLog.exists(), isTrue);
      expect(await sessionLog.readAsString(), contains('app_data_dir='));
      expect(p.dirname(exported), p.join(data.path, 'logs'));
      expect(await File(exported).exists(), isTrue);

      final models = ModelService(await settings());
      await models.initialize();
      expect(
        models.whisperCppDir(),
        p.join(data.path, 'models', 'whisper_cpp'),
      );
      expect(await Directory(models.whisperCppDir()).exists(), isTrue);
      expect(
        (await oldDocuments.list().toList()).map((e) => p.basename(e.path)),
        ['history'],
      );
      expect(
        await File(
          p.join(oldDocuments.path, 'history', 'legacy.json'),
        ).readAsString(),
        'old user data',
      );
    },
  );

  test(
    'custom models override never creates the unused default library',
    () async {
      final prefs = await settings();
      final customDir = p.join(temp.path, 'custom-models');
      prefs.customModelsDir = customDir;
      final models = ModelService(prefs);
      await models.initialize();
      expect(models.whisperCppDir(), customDir);
      expect(await Directory(customDir).exists(), isTrue);
      expect(await Directory(p.join(data.path, 'models')).exists(), isFalse);

      // Resetting the setting and re-initializing restores the default library.
      prefs.customModelsDir = '';
      await models.initialize();
      expect(
        models.whisperCppDir(),
        p.join(data.path, 'models', 'whisper_cpp'),
      );
      expect(await Directory(models.whisperCppDir()).exists(), isTrue);
      expect(await Directory(customDir).exists(), isTrue);
    },
  );

  test(
    'unusable custom models path falls back to application storage',
    () async {
      final prefs = await settings();
      final blocked = File(p.join(temp.path, 'not-a-directory'));
      await blocked.writeAsString('keep me');
      prefs.customModelsDir = blocked.path;
      final models = ModelService(prefs);
      await models.initialize();
      expect(
        models.whisperCppDir(),
        p.join(data.path, 'models', 'whisper_cpp'),
      );
      expect(await Directory(models.whisperCppDir()).exists(), isTrue);
      expect(await blocked.readAsString(), 'keep me');
    },
  );
}
