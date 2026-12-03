// HistoryService persistence — drives the actual save/list/delete/clear
// flow against a temp directory via the test-only `withDirectory`
// constructor. Catches regressions in the JSON write path that the
// pure HistoryEntry round-trip tests can't see (e.g. file naming,
// mtime ordering, corrupt-file resilience).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import 'package:crisper_weaver/engines/transcription_engine.dart';
import 'package:crisper_weaver/services/history_service.dart';

void main() {
  late Directory tmp;
  late HistoryService svc;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('crisper_history_test_');
    svc = HistoryService.withDirectory(tmp);
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  const segs = [
    TranscriptionSegment(
        text: 'hello', startTime: 0.0, endTime: 1.0, confidence: 0.9),
    TranscriptionSegment(
        text: 'world', startTime: 1.0, endTime: 2.0, confidence: 0.8),
  ];

  group('HistoryService', () {
    test('save writes a JSON file named by entry id', () async {
      final entry = await svc.save(
        engineId: 'mock',
        segments: segs,
        sourcePath: '/tmp/recording.wav',
      );

      final f = File(p.join(tmp.path, '${entry.id}.json'));
      expect(await f.exists(), isTrue);

      // The body parses as the same shape as toJson.
      final json = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      expect(json['engineId'], 'mock');
      expect(json['sourcePath'], '/tmp/recording.wav');
      expect((json['segments'] as List).length, 2);
    });

    test('save → list round-trips every field', () async {
      final saved = await svc.save(
        engineId: 'crispasr',
        segments: segs,
        modelId: 'whisper-tiny',
        language: 'en',
        diarizationEnabled: true,
        processingTime: const Duration(milliseconds: 4567),
        speakerNames: const {'Speaker 1': 'Alice'},
      );

      final entries = await svc.list();
      expect(entries.length, 1);

      final loaded = entries.first;
      expect(loaded.id, saved.id);
      expect(loaded.engineId, 'crispasr');
      expect(loaded.modelId, 'whisper-tiny');
      expect(loaded.language, 'en');
      expect(loaded.diarizationEnabled, isTrue);
      expect(loaded.processingTime, const Duration(milliseconds: 4567));
      expect(loaded.speakerNames, {'Speaker 1': 'Alice'});
      expect(loaded.segments.length, 2);
    });

    test('list returns entries sorted newest-first', () async {
      final a = await svc.save(engineId: 'a', segments: const []);
      // The HistoryEntry's createdAt is set by save() and uses
      // DateTime.now(), so back-to-back saves can land on the same
      // millisecond. Wait long enough to guarantee distinct
      // timestamps for ordering.
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final b = await svc.save(engineId: 'b', segments: const []);
      await Future<void>.delayed(const Duration(milliseconds: 5));
      final c = await svc.save(engineId: 'c', segments: const []);

      final ids = (await svc.list()).map((e) => e.id).toList();
      expect(ids, [c.id, b.id, a.id]);
    });

    test('skips corrupt JSON files instead of throwing', () async {
      final good = await svc.save(engineId: 'ok', segments: const []);
      // Drop a half-written file in the dir — list() should ignore it
      // rather than failing the whole list.
      await File(p.join(tmp.path, 'corrupt.json'))
          .writeAsString('{ "broken": tru');
      // Also a non-json file (legitimate sibling content).
      await File(p.join(tmp.path, 'README.txt')).writeAsString('hello');

      final entries = await svc.list();
      expect(entries.length, 1);
      expect(entries.first.id, good.id);
    });

    test('delete removes the matching file and leaves siblings alone',
        () async {
      final a = await svc.save(engineId: 'a', segments: const []);
      final b = await svc.save(engineId: 'b', segments: const []);

      await svc.delete(a.id);

      final remaining = await svc.list();
      expect(remaining.length, 1);
      expect(remaining.first.id, b.id);
    });

    test('delete on a missing id is a no-op', () async {
      await svc.save(engineId: 'a', segments: const []);
      await svc.delete('does-not-exist');
      expect((await svc.list()).length, 1);
    });

    test('clear removes every entry but keeps the directory', () async {
      await svc.save(engineId: 'a', segments: const []);
      await svc.save(engineId: 'b', segments: const []);

      await svc.clear();

      expect(await tmp.exists(), isTrue);
      expect((await svc.list()), isEmpty);
    });

    test('update overwrites segments + speakerNames on an existing id (§5.1.3)',
        () async {
      // Initial save — one segment, no speaker rename.
      final entry = await svc.save(
        engineId: 'crispasr',
        modelId: 'whisper-tiny',
        segments: const [
          TranscriptionSegment(
            text: 'orginal text',
            startTime: 0.0,
            endTime: 1.5,
          ),
        ],
        speakerNames: const {},
      );

      // Build an "edited" entry with the SAME id but corrected
      // text + a speaker rename.
      final edited = HistoryEntry(
        id: entry.id,
        createdAt: entry.createdAt,
        engineId: entry.engineId,
        modelId: entry.modelId,
        segments: const [
          TranscriptionSegment(
            text: 'original text',
            startTime: 0.0,
            endTime: 1.5,
            speaker: 'Speaker 1',
          ),
        ],
        speakerNames: const {'Speaker 1': 'Alice'},
      );
      await svc.update(edited);

      // Reload → confirms the on-disk JSON reflects the edit.
      final all = await svc.list();
      expect(all.length, 1);
      expect(all.first.id, entry.id);
      expect(all.first.segments.first.text, 'original text');
      expect(all.first.speakerNames, {'Speaker 1': 'Alice'});
    });

    test('update on a missing id is a no-op (no resurrection)', () async {
      final ghost = HistoryEntry(
        id: 'never-saved',
        createdAt: DateTime.utc(2026, 5, 11),
        engineId: 'crispasr',
        segments: const [],
      );
      await svc.update(ghost);
      // Directory remains empty.
      expect((await svc.list()), isEmpty);
    });
  });

  group('HistoryService session audio', () {
    Future<File> keptAudio(String name) async {
      final f = File(p.join((await svc.audioDirectory()).path, name));
      await f.writeAsBytes(const [0, 1, 2, 3]);
      return f;
    }

    test('audioDirectory lives inside the history folder', () async {
      final dir = await svc.audioDirectory();
      expect(await dir.exists(), isTrue);
      expect(p.isWithin(tmp.path, dir.path), isTrue);
    });

    test('audio tracks round-trip through save and loadEntry', () async {
      final input = await keptAudio('s1-input.wav');
      final dub = await keptAudio('s1-dub.wav');
      final saved = await svc.save(
        engineId: 'crispasr',
        segments: segs,
        audioTracks: {'input': input.path, 'dub': dub.path},
      );
      final loaded = await svc.loadEntry(saved.id);
      expect(loaded!.audioTracks, {'input': input.path, 'dub': dub.path});
    });

    test('older entries without audio load with no tracks', () async {
      final saved = await svc.save(engineId: 'mock', segments: segs);
      final f = File(p.join(tmp.path, '${saved.id}.json'));
      final json = jsonDecode(await f.readAsString()) as Map<String, dynamic>;
      expect(json.containsKey('audioTracks'), isFalse);
      expect((await svc.loadEntry(saved.id))!.audioTracks, isEmpty);
    });

    test('delete removes kept audio but never a file outside it', () async {
      final kept = await keptAudio('s2-input.wav');
      final own = File(p.join(tmp.path, 'users-own-recording.wav'));
      await own.writeAsBytes(const [9, 9]);
      final saved = await svc.save(
        engineId: 'crispasr',
        segments: segs,
        audioTracks: {'input': kept.path, 'source': own.path},
      );

      await svc.delete(saved.id);

      expect(await kept.exists(), isFalse);
      expect(await own.exists(), isTrue,
          reason: 'only files under audioDirectory() belong to History');
      expect(await svc.loadEntry(saved.id), isNull);
    });

    test('delete tolerates a kept file that is already gone', () async {
      final kept = await keptAudio('s3-dub.wav');
      final saved = await svc.save(
          engineId: 'crispasr', segments: segs, audioTracks: {'dub': kept.path});
      await kept.delete();
      await svc.delete(saved.id);
      expect(await svc.loadEntry(saved.id), isNull);
    });

    test('clear removes the audio folder with the entries', () async {
      await keptAudio('s4-input.wav');
      await svc.save(engineId: 'mock', segments: segs);
      await svc.clear();
      expect(await Directory(p.join(tmp.path, 'audio')).exists(), isFalse);
      expect(await svc.list(), isEmpty);
    });
  });
}
