import 'dart:io';

import 'package:crisper_weaver/services/model_service.dart';
import 'package:crisper_weaver/services/settings_service.dart';
import 'package:crisper_weaver/utils/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late Directory source;
  late Directory target;
  late SettingsService settings;
  late ModelService service;

  setUp(() async {
    temp = await Directory.systemTemp.createTemp('crisper_model_move_');
    AppStorage.rootForTest = temp;
    source = await Directory(p.join(temp.path, 'source')).create();
    target = await Directory(p.join(temp.path, 'target')).create();
    SharedPreferences.setMockInitialValues({'custom_models_dir': source.path});
    settings = SettingsService(await SharedPreferences.getInstance());
    service = ModelService(settings);
  });

  tearDown(() async {
    AppStorage.rootForTest = null;
    await temp.delete(recursive: true);
  });

  Future<File> put(Directory dir, String name, List<int> bytes) async {
    final file = File(p.join(dir.path, name));
    await file.parent.create(recursive: true);
    return file.writeAsBytes(bytes);
  }

  test(
    'move rejects an existing destination with different same-size bytes',
    () async {
      final old = await put(source, 'model.gguf', [1, 2, 3]);
      final other = await put(target, 'model.gguf', [3, 2, 1]);

      await expectLater(
        service.moveModelsTo(target.path),
        throwsA(isA<ModelException>()),
      );

      expect(settings.customModelsDir, source.path);
      expect(await old.readAsBytes(), [1, 2, 3]);
      expect(await other.readAsBytes(), [3, 2, 1]);
    },
  );

  test(
    'move verifies new and existing identical copies before switching',
    () async {
      final old = await put(source, 'model.gguf', [1, 2, 3]);
      await put(target, 'model.gguf', [1, 2, 3]);
      final nested = await put(source, p.join('sub', 'voice.gguf'), [4, 5]);

      final result = await service.moveModelsTo(target.path);

      expect(result.fileCount, 2);
      expect(result.bytes, 5);
      expect(settings.customModelsDir, target.path);
      expect(await old.exists(), isTrue);
      expect(await nested.exists(), isTrue);
      expect(
        await File(p.join(target.path, 'sub', 'voice.gguf')).readAsBytes(),
        [4, 5],
      );
      final removed = await service.removeVerifiedOldModelCopy(
        result.sourceDirectory,
        result.targetDirectory,
      );
      expect(removed, 5);
      expect(await old.exists(), isFalse);
      expect(await nested.exists(), isFalse);
      expect(await File(p.join(target.path, 'model.gguf')).readAsBytes(), [
        1,
        2,
        3,
      ]);
    },
  );

  test('cleanup preserves a same-size source if destination changed', () async {
    final old = await put(source, 'model.gguf', [1, 2, 3]);
    final unchanged = await put(source, 'voice.gguf', [4, 5]);

    final result = await service.moveModelsTo(target.path);
    await put(target, 'model.gguf', [3, 2, 1]);
    final removed = await service.removeVerifiedOldModelCopy(
      result.sourceDirectory,
      result.targetDirectory,
    );

    expect(removed, 2);
    expect(await old.readAsBytes(), [1, 2, 3]);
    expect(await unchanged.exists(), isFalse);
    expect(await File(p.join(target.path, 'model.gguf')).readAsBytes(), [
      3,
      2,
      1,
    ]);
  });

  test(
    'move rejects a directory alias to the same library',
    () async {
      final old = await put(source, 'model.gguf', [1, 2, 3]);
      final alias = Link(p.join(temp.path, 'alias'));
      await alias.create(source.path);

      await expectLater(
        service.moveModelsTo(alias.path),
        throwsA(isA<ModelException>()),
      );

      expect(settings.customModelsDir, source.path);
      expect(await old.readAsBytes(), [1, 2, 3]);
    },
    skip: Platform.isWindows ? 'Windows CI may not permit symlinks' : false,
  );

  test(
    'cleanup never deletes the active library through a directory alias',
    () async {
      final old = await put(source, 'model.gguf', [1, 2, 3]);
      final alias = Link(p.join(temp.path, 'alias'));
      await alias.create(source.path);
      await service.initialize();

      await expectLater(
        service.removeVerifiedOldModelCopy(alias.path, source.path),
        throwsA(isA<ModelException>()),
      );

      expect(await old.readAsBytes(), [1, 2, 3]);
    },
    skip: Platform.isWindows ? 'Windows CI may not permit symlinks' : false,
  );
}
