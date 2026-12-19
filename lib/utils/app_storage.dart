import 'dart:io';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'platform_utils.dart' as plat;

/// Root for CrisperWeaver-owned persistent files, not user-selected exports.
///
/// Windows' Documents known folder is shared with the user and other apps.
/// Portable ZIPs ship a marker next to the executable; their persistent data
/// belongs in a dedicated sibling directory, not in Flutter's bundled
/// `data/` assets directory. Installed builds and read-only portable media
/// use app-specific Application Support instead.
///
/// Keep the historical Documents location on other platforms (including the
/// mobile app sandbox). On Windows, old unnamespaced Documents subdirectories
/// are deliberately left untouched: they might contain unrelated user files.
class AppStorage {
  AppStorage._();

  static const portableMarker = 'crisper_weaver.portable';
  static const directoryName = 'crisper-weaver-data';

  static Future<Directory>? _windowsRoot;

  /// Filesystem integration tests can bypass the platform lookup.
  @visibleForTesting
  static Directory? rootForTest;

  /// Resolves one stable Windows root per run. A failed initialization can
  /// be retried (e.g. from the startup recovery screen).
  static Future<Directory> root() async {
    final testRoot = rootForTest;
    if (testRoot != null) return testRoot;
    if (plat.isWeb) {
      throw UnsupportedError('Persistent file storage is unavailable on web');
    }
    if (!plat.isWindows) return getApplicationDocumentsDirectory();

    final pending = _windowsRoot ??= resolveRoot(
      isWindows: true,
      executablePath: Platform.resolvedExecutable,
      documentsDirectory: getApplicationDocumentsDirectory,
      supportDirectory: getApplicationSupportDirectory,
    );
    try {
      return await pending;
    } catch (_) {
      if (identical(_windowsRoot, pending)) _windowsRoot = null;
      rethrow;
    }
  }

  /// Real filesystem resolution with injectable platform/path inputs, so
  /// tests can exercise Windows portable and installed layouts on any host.
  @visibleForTesting
  static Future<Directory> resolveRoot({
    required bool isWindows,
    required String executablePath,
    required Future<Directory> Function() documentsDirectory,
    required Future<Directory> Function() supportDirectory,
  }) async {
    if (!isWindows) return documentsDirectory();

    // Do not infer this from the working directory: Explorer, shortcuts and
    // file associations can launch the same executable from different CWDs.
    final executableDirectory = p.dirname(executablePath);
    try {
      final marker = File(p.join(executableDirectory, portableMarker));
      if (await marker.exists()) {
        final portableRoot = Directory(
          p.join(executableDirectory, directoryName),
        );
        await _ensureWritable(portableRoot);
        return portableRoot;
      }
    } on FileSystemException {
      // ZIP extracted to Program Files, read-only media, or a name collision.
      // Do not fall back to the user's Documents folder.
    }

    final support = await supportDirectory();
    final root = Directory(p.join(support.path, directoryName));
    await _ensureWritable(root);
    return root;
  }

  /// An existing directory is not proof of write access (notably for
  /// unpacked archives on read-only media). Probe with a uniquely named
  /// temporary directory + file and clean it up without touching user data.
  static Future<void> _ensureWritable(Directory directory) async {
    await directory.create(recursive: true);
    final probe = await directory.createTemp('.cw-write-test-');
    try {
      await File(p.join(probe.path, 'probe')).writeAsString('ok', flush: true);
    } finally {
      await probe.delete(recursive: true);
    }
  }
}
