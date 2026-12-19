import 'dart:io';

import 'package:crisper_weaver/utils/app_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  late Directory sandbox;
  late Directory executableDirectory;
  late Directory documents;
  late Directory support;
  late File executable;
  late int documentsCalls;
  late int supportCalls;

  setUp(() async {
    sandbox = await Directory.systemTemp.createTemp('cw app storage ');
    executableDirectory = await Directory(
      p.join(sandbox.path, 'portable app'),
    ).create();
    executable = await File(
      p.join(executableDirectory.path, 'crisper_weaver.exe'),
    ).create();
    documents = await Directory(p.join(sandbox.path, 'Documents')).create();
    support = await Directory(p.join(sandbox.path, 'AppData')).create();
    documentsCalls = 0;
    supportCalls = 0;
  });

  tearDown(() async {
    await sandbox.delete(recursive: true);
  });

  Future<Directory> resolve({bool isWindows = true}) => AppStorage.resolveRoot(
    isWindows: isWindows,
    executablePath: executable.path,
    documentsDirectory: () async {
      documentsCalls++;
      return documents;
    },
    supportDirectory: () async {
      supportCalls++;
      return support;
    },
  );

  Future<File> markPortable() => File(
    p.join(executableDirectory.path, AppStorage.portableMarker),
  ).create();

  test(
    'Windows portable marker selects a separate executable-relative root',
    () async {
      await markPortable();
      final assets = await Directory(
        p.join(executableDirectory.path, 'data'),
      ).create();
      final bundled = await File(
        p.join(assets.path, 'icudtl.dat'),
      ).writeAsString('bundled');
      final root = await resolve();

      expect(
        root.path,
        p.join(executableDirectory.path, AppStorage.directoryName),
      );
      expect(await root.exists(), isTrue);
      expect(await root.list().toList(), isEmpty, reason: 'probe cleaned up');
      expect(documentsCalls, 0);
      expect(supportCalls, 0);

      // Independent of the launch directory; don't create anything in the user
      // Documents directory, and don't overwrite bundled Flutter data.
      for (final name in [
        'diagnostics',
        'logs',
        'batch',
        'history',
        'models',
      ]) {
        final dir = await Directory(p.join(root.path, name)).create();
        await File(p.join(dir.path, 'fixture')).writeAsString(name);
      }
      expect(await documents.list().toList(), isEmpty);
      expect(await bundled.readAsString(), 'bundled');
      expect((await resolve()).path, root.path);
      expect(
        await File(p.join(root.path, 'history', 'fixture')).readAsString(),
        'history',
      );
    },
  );

  test(
    'unmarked Windows build uses app support and leaves Documents alone',
    () async {
      final old = await Directory(p.join(documents.path, 'history')).create();
      final oldEntry = await File(
        p.join(old.path, 'old.json'),
      ).writeAsString('old');
      final root = await resolve();
      expect(root.path, p.join(support.path, AppStorage.directoryName));
      expect(await root.exists(), isTrue);
      expect(documentsCalls, 0);
      expect(supportCalls, 1);
      expect(
        await Directory(
          p.join(executableDirectory.path, AppStorage.directoryName),
        ).exists(),
        isFalse,
      );
      expect(await oldEntry.readAsString(), 'old');
    },
  );

  test('portable root cannot be written: fall back to app support', () async {
    await markPortable();
    // A regular file where a directory would be is a deterministic write
    // failure even on test runners with elevated permission.
    final collision = await File(
      p.join(executableDirectory.path, AppStorage.directoryName),
    ).writeAsString('do not touch');
    final root = await resolve();
    expect(root.path, p.join(support.path, AppStorage.directoryName));
    expect(await root.exists(), isTrue);
    expect(await root.list().toList(), isEmpty);
    expect(await collision.readAsString(), 'do not touch');
    expect(documentsCalls, 0);
    expect(supportCalls, 1);
  });

  test('support failure never falls back to Documents', () async {
    await File(
      p.join(support.path, AppStorage.directoryName),
    ).writeAsString('do not touch');
    await expectLater(resolve(), throwsA(isA<FileSystemException>()));
    expect(documentsCalls, 0);
    expect(await documents.list().toList(), isEmpty);
  });

  test('non-Windows retains the platform Documents directory', () async {
    await markPortable(); // Marker must have no effect outside Windows.
    final root = await resolve(isWindows: false);
    expect(root.path, documents.path);
    expect(documentsCalls, 1);
    expect(supportCalls, 0);
    expect(
      await Directory(
        p.join(executableDirectory.path, AppStorage.directoryName),
      ).exists(),
      isFalse,
    );
  });
}
