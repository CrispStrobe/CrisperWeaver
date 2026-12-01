import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../native/crispembed_import.dart' show CrispEmbed;

import '../engines/transcription_engine.dart';
import 'audio_fingerprint_service.dart';
import 'log_service.dart';
import 'browser_speech_client.dart';
import '../utils/platform_utils.dart' as plat;

/// A single saved transcription, shown in the history screen.
class HistoryEntry {
  final String id;
  final DateTime createdAt;
  final String? sourcePath;
  final String? sourceUrl;
  final String engineId;
  final String? modelId;
  final String? language;
  final bool diarizationEnabled;
  final Duration processingTime;
  final List<TranscriptionSegment> segments;

  /// User-chosen speaker labels keyed by the diariser's original label
  /// (e.g. "Speaker 1" → "Alice"). Applied at render time so segments
  /// stay portable. Empty when no renames were made.
  final Map<String, String> speakerNames;

  /// §5.25.11 — Audio file fingerprint for deduplication. Computed once
  /// on save; checked by the batch queue to detect re-imports.
  final String? audioFingerprint;

  /// §5.25.2 — Pre-computed embedding vectors for each segment, keyed
  /// by segment index. Persisted alongside the history JSON so search
  /// doesn't have to re-encode on every app launch. Null for entries
  /// saved before this feature was added — the search path falls back
  /// to on-the-fly encoding in that case.
  final Map<int, List<double>>? segmentEmbeddings;

  /// §5.25.2 — Cross-modal audio embedding: a single dense vector
  /// representing the entire audio clip in the same vector space as
  /// text embeddings (e.g. BidirLM-Omni 2048-d shared space). Null
  /// when the embedder model doesn't support audio encoding, when
  /// the audio PCM wasn't available at save time, or for entries
  /// saved before this feature was added.
  final List<double>? audioEmbedding;

  /// Audio files kept with the entry, by role: `input` (what a live
  /// session captured) and `dub` (the spoken translations). Paths live
  /// under [HistoryService.audioDirectory]; absent on older entries.
  final Map<String, String> audioTracks;

  const HistoryEntry({
    required this.id,
    required this.createdAt,
    required this.engineId,
    required this.segments,
    this.sourcePath,
    this.sourceUrl,
    this.modelId,
    this.language,
    this.diarizationEnabled = false,
    this.processingTime = Duration.zero,
    this.speakerNames = const {},
    this.audioFingerprint,
    this.segmentEmbeddings,
    this.audioEmbedding,
    this.audioTracks = const {},
  });

  String get title {
    if (sourcePath != null) return p.basename(sourcePath!);
    if (sourceUrl != null) return sourceUrl!;
    return 'Recording ${createdAt.toIso8601String()}';
  }

  String get fullText => segments.map((s) => s.text).join(' ').trim();

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'sourcePath': sourcePath,
        'sourceUrl': sourceUrl,
        'engineId': engineId,
        'modelId': modelId,
        'language': language,
        'diarizationEnabled': diarizationEnabled,
        'processingTimeMs': processingTime.inMilliseconds,
        // Field added 2026-05; older history files omit it and the
        // loader treats absent as empty so back-compat is automatic.
        'speakerNames': speakerNames,
        if (audioFingerprint != null) 'audioFingerprint': audioFingerprint,
        if (segmentEmbeddings != null && segmentEmbeddings!.isNotEmpty)
          'segmentEmbeddings': segmentEmbeddings!.map(
            (k, v) => MapEntry(k.toString(), v),
          ),
        if (audioEmbedding != null && audioEmbedding!.isNotEmpty)
          'audioEmbedding': audioEmbedding,
        if (audioTracks.isNotEmpty) 'audioTracks': audioTracks,
        'segments': segments.map((s) {
          final md = _jsonSafe(s.metadata);
          return {
            'text': s.text,
            'startTime': s.startTime,
            'endTime': s.endTime,
            'speaker': s.speaker,
            'confidence': s.confidence,
            if (s.tags.isNotEmpty) 'tags': s.tags,
            // EU AI Act Art. 50(2): `metadata` carries the provenance flags
            // every exporter reads — `generated: audio-qa` /
            // `generated: translation` pick the disclosure wording, and
            // `edited` records human intervention. Dropping the map on the
            // way to disk meant a re-export from History described a language
            // model's answer as a transcript, and wrote it to `.txt` with no
            // notice at all. Persisted whole rather than as a named subset: a
            // flag added later must survive without anyone remembering to
            // widen a list here.
            if (md.isNotEmpty) 'metadata': md,
          };
        }).toList(),
      };

  /// [m] reduced to values `jsonEncode` accepts.
  ///
  /// `metadata` is a `Map<String, dynamic>` that any engine can write into,
  /// so persisting it wholesale means one non-encodable value would throw
  /// inside `saveEntry` and lose the whole run — a worse failure than the
  /// one this fixes. Unrepresentable values are dropped; the flags that
  /// matter here are strings, bools, numbers and string lists.
  static Map<String, dynamic> _jsonSafe(Map<String, dynamic> m) {
    bool ok(Object? v) =>
        v == null ||
        v is String ||
        v is num ||
        v is bool ||
        (v is List && v.every(ok)) ||
        (v is Map && v.keys.every((k) => k is String) && v.values.every(ok));
    return {
      for (final e in m.entries)
        if (ok(e.value)) e.key: e.value,
    };
  }

  static HistoryEntry fromJson(Map<String, dynamic> j) => HistoryEntry(
        id: j['id'] as String,
        createdAt: DateTime.parse(j['createdAt'] as String),
        sourcePath: j['sourcePath'] as String?,
        sourceUrl: j['sourceUrl'] as String?,
        engineId: j['engineId'] as String,
        modelId: j['modelId'] as String?,
        language: j['language'] as String?,
        diarizationEnabled: j['diarizationEnabled'] as bool? ?? false,
        processingTime: Duration(
          milliseconds: (j['processingTimeMs'] as num?)?.toInt() ?? 0,
        ),
        speakerNames: ((j['speakerNames'] as Map?) ?? const {})
            .map((k, v) => MapEntry(k.toString(), v.toString())),
        audioFingerprint: j['audioFingerprint'] as String?,
        segmentEmbeddings: _parseSegmentEmbeddings(j['segmentEmbeddings']),
        audioEmbedding: _parseAudioEmbedding(j['audioEmbedding']),
        audioTracks: {
          for (final e in ((j['audioTracks'] as Map?) ?? const {}).entries)
            if (e.value is String) e.key.toString(): e.value as String,
        },
        segments: ((j['segments'] as List?) ?? const [])
            .cast<Map<String, dynamic>>()
            .map((m) => TranscriptionSegment(
                  text: m['text'] as String? ?? '',
                  startTime: (m['startTime'] as num?)?.toDouble() ?? 0.0,
                  endTime: (m['endTime'] as num?)?.toDouble() ?? 0.0,
                  speaker: m['speaker'] as String?,
                  confidence: (m['confidence'] as num?)?.toDouble() ?? 1.0,
                  tags: ((m['tags'] as List?) ?? const []).cast<String>(),
                  // Absent on entries written before 2026-08-02, which is
                  // exactly the back-compat shape `speakerNames` already
                  // uses: missing reads as empty, and such an entry simply
                  // falls back to the transcript wording it had before.
                  metadata: ((m['metadata'] as Map?) ?? const {})
                      .map((k, v) => MapEntry(k.toString(), v)),
                ))
            .toList(),
      );

  /// Parse the persisted segment embeddings map. Keys are stored as
  /// strings in JSON (JSON object keys are always strings); values are
  /// `List<double>`.
  static Map<int, List<double>>? _parseSegmentEmbeddings(dynamic raw) {
    if (raw == null) return null;
    if (raw is! Map) return null;
    final result = <int, List<double>>{};
    for (final entry in raw.entries) {
      final key = int.tryParse(entry.key.toString());
      if (key == null) continue;
      final vec = entry.value;
      if (vec is List) {
        result[key] = vec.map((e) => (e as num).toDouble()).toList();
      }
    }
    return result.isEmpty ? null : result;
  }

  /// Parse the persisted audio embedding vector. Returns null if absent
  /// or not a list.
  static List<double>? _parseAudioEmbedding(dynamic raw) {
    if (raw == null) return null;
    if (raw is! List) return null;
    final vec = raw.map((e) => (e as num).toDouble()).toList();
    return vec.isEmpty ? null : vec;
  }

  /// Return a Float32List for segment [index] from persisted embeddings,
  /// or null if not available. Converts the stored `List<double>` to a
  /// `Float32List` for efficient cosine-similarity computation.
  Float32List? embeddingForSegment(int index) {
    final vec = segmentEmbeddings?[index];
    if (vec == null) return null;
    return Float32List.fromList(vec);
  }

  /// Return a copy of this entry with the given [embeddings] attached.
  HistoryEntry withEmbeddings(Map<int, List<double>> embeddings) {
    return HistoryEntry(
      id: id,
      createdAt: createdAt,
      engineId: engineId,
      segments: segments,
      sourcePath: sourcePath,
      sourceUrl: sourceUrl,
      modelId: modelId,
      language: language,
      diarizationEnabled: diarizationEnabled,
      processingTime: processingTime,
      speakerNames: speakerNames,
      audioFingerprint: audioFingerprint,
      segmentEmbeddings: embeddings,
      audioEmbedding: audioEmbedding,
      audioTracks: audioTracks,
    );
  }

  /// Return a copy of this entry with the given [audioEmb] attached.
  HistoryEntry withAudioEmbedding(List<double> audioEmb) {
    return HistoryEntry(
      id: id,
      createdAt: createdAt,
      engineId: engineId,
      segments: segments,
      sourcePath: sourcePath,
      sourceUrl: sourceUrl,
      modelId: modelId,
      language: language,
      diarizationEnabled: diarizationEnabled,
      processingTime: processingTime,
      speakerNames: speakerNames,
      audioFingerprint: audioFingerprint,
      segmentEmbeddings: segmentEmbeddings,
      audioEmbedding: audioEmb,
      audioTracks: audioTracks,
    );
  }

  /// Whether this entry has pre-computed embeddings for all non-empty
  /// segments.
  bool get hasEmbeddings =>
      segmentEmbeddings != null && segmentEmbeddings!.isNotEmpty;

  HistoryEntry copyWith({
    List<TranscriptionSegment>? segments,
    Map<String, String>? speakerNames,
  }) =>
      HistoryEntry(
        id: id,
        createdAt: createdAt,
        engineId: engineId,
        segments: segments ?? this.segments,
        sourcePath: sourcePath,
        sourceUrl: sourceUrl,
        modelId: modelId,
        language: language,
        diarizationEnabled: diarizationEnabled,
        processingTime: processingTime,
        speakerNames: speakerNames ?? this.speakerNames,
        audioFingerprint: audioFingerprint,
        segmentEmbeddings: segmentEmbeddings,
        audioEmbedding: audioEmbedding,
        audioTracks: audioTracks,
      );
}

/// Persists [HistoryEntry] records as individual JSON files in the app's
/// documents directory so transcriptions survive across launches.
class HistoryService {
  static const _folder = 'history';
  final _uuid = const Uuid();

  Directory? _dir;

  /// Default constructor — uses path_provider to land entries under
  /// `<app-docs>/history/` like the production app.
  HistoryService();

  /// Test-only injection: skip path_provider and write entries
  /// straight into [dir]. Avoids the need for a path_provider mock
  /// in unit tests that just want to exercise save/load round-trips.
  @visibleForTesting
  HistoryService.withDirectory(Directory dir) : _dir = dir;

  Future<Directory> _ensureDir() async {
    if (_dir != null) return _dir!;
    final base = await getApplicationDocumentsDirectory();
    final dir = Directory(p.join(base.path, _folder));
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  /// Where audio kept with entries lives (`<history>/audio`), created on
  /// first use. Inside the history folder, so it moves, backs up and is
  /// cleared together with the entries.
  Future<Directory> audioDirectory() async {
    final dir = Directory(p.join((await _ensureDir()).path, 'audio'));
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  /// Delete [entry]'s kept audio — only files inside [audioDirectory],
  /// never a user's own source file.
  Future<void> _deleteAudioTracks(HistoryEntry? entry) async {
    if (entry == null || entry.audioTracks.isEmpty) return;
    final root = (await audioDirectory()).path;
    for (final path in entry.audioTracks.values) {
      if (!p.isWithin(root, path)) continue;
      try {
        final f = File(path);
        if (await f.exists()) await f.delete();
      } catch (e) {
        Log.instance.w('history', 'audio track delete failed',
            fields: {'err': e.toString()});
      }
    }
  }

  /// §5.25.7 — load a single entry by id for comparison/review.
  /// Returns null if the file doesn't exist or is corrupt.
  Future<HistoryEntry?> loadEntry(String id) async {
    if (plat.isWeb) {
      final raw = await BrowserSpeechClient.history('get', key: id) as String?;
      if (raw == null) return null;
      try {
        return HistoryEntry.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (_) {
        return null;
      }
    }
    final dir = await _ensureDir();
    final file = File(p.join(dir.path, '$id.json'));
    if (!await file.exists()) return null;
    try {
      final raw = await file.readAsString();
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return HistoryEntry.fromJson(json);
    } catch (e) {
      Log.instance.w('history', 'failed to load entry',
          fields: {'id': id, 'err': e.toString()});
      return null;
    }
  }

  /// §5.1.3 — overwrite an existing entry by id. Used when the
  /// user inline-edits a segment text after the entry was first
  /// saved. The entry's `createdAt` / `engineId` / `modelId`
  /// stay untouched; only segments + speakerNames are typically
  /// changed. No-op when the file doesn't exist (we don't
  /// resurrect deleted entries — caller should fall back to
  /// `save(...)` for that case).
  Future<void> update(HistoryEntry entry) async {
    if (plat.isWeb) {
      if (await BrowserSpeechClient.history('get', key: entry.id) != null) {
        await BrowserSpeechClient.history('put',
            key: entry.id, value: jsonEncode(entry.toJson()));
      }
      return;
    }
    final dir = await _ensureDir();
    final file = File(p.join(dir.path, '${entry.id}.json'));
    if (!await file.exists()) return;
    await file.writeAsString(
      const JsonEncoder.withIndent('  ').convert(entry.toJson()),
    );
  }

  Future<HistoryEntry> save({
    required String engineId,
    required List<TranscriptionSegment> segments,
    String? sourcePath,
    String? sourceUrl,
    String? modelId,
    String? language,
    bool diarizationEnabled = false,
    Duration processingTime = Duration.zero,
    Map<String, String> speakerNames = const {},
    String? audioFingerprint,
    CrispEmbed? embedder,
    Float32List? audioData,
    Map<String, String> audioTracks = const {},
  }) async {
    final dir = plat.isWeb ? null : await _ensureDir();
    // §5.25.11 — Compute file fingerprint if a source path is provided
    // and no explicit fingerprint was passed.
    String? fp = audioFingerprint;
    if (!plat.isWeb && fp == null && sourcePath != null) {
      try {
        fp = await AudioFingerprintService.computeFileFingerprint(sourcePath);
      } catch (e) {
        Log.instance.w('history', 'fingerprint compute failed',
            fields: {'path': sourcePath, 'err': e.toString()});
      }
    }
    // §5.25.2 — Pre-compute embeddings at save time so search doesn't
    // have to re-encode on every app launch.
    final embeddings = _computeEmbeddings(segments, embedder);
    // §5.25.2 — Cross-modal audio embedding. Only computed when the
    // embedder model supports audio encoding (e.g. BidirLM-Omni).
    // Text-only models (MiniLM) silently skip this.
    final audioEmb = _computeAudioEmbedding(audioData, embedder);
    final entry = HistoryEntry(
      id: _uuid.v4(),
      createdAt: DateTime.now(),
      engineId: engineId,
      segments: segments,
      sourcePath: sourcePath,
      sourceUrl: sourceUrl,
      modelId: modelId,
      language: language,
      diarizationEnabled: diarizationEnabled,
      processingTime: processingTime,
      speakerNames: speakerNames,
      audioFingerprint: fp,
      segmentEmbeddings: embeddings,
      audioEmbedding: audioEmb,
      audioTracks: audioTracks,
    );
    if (plat.isWeb) {
      await BrowserSpeechClient.history('put',
          key: entry.id, value: jsonEncode(entry.toJson()));
    } else {
      final file = File(p.join(dir!.path, '${entry.id}.json'));
      await file.writeAsString(
          const JsonEncoder.withIndent('  ').convert(entry.toJson()));
    }
    return entry;
  }

  Future<List<HistoryEntry>> list() async {
    if (plat.isWeb) {
      final values = await BrowserSpeechClient.history('list') as List;
      final entries = <HistoryEntry>[];
      for (final value in values) {
        try {
          entries.add(HistoryEntry.fromJson(
              jsonDecode(value as String) as Map<String, dynamic>));
        } catch (_) {/* Ignore corrupt entries as native list() does. */}
      }
      entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return entries;
    }
    final dir = await _ensureDir();
    final entries = <HistoryEntry>[];
    await for (final ent in dir.list()) {
      if (ent is File && ent.path.endsWith('.json')) {
        try {
          final json = jsonDecode(await ent.readAsString());
          entries.add(HistoryEntry.fromJson(json as Map<String, dynamic>));
        } catch (e) {
          Log.instance.w('history', 'skipping corrupt entry file',
              fields: {'file': ent.path, 'err': e.toString()});
        }
      }
    }
    entries.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return entries;
  }

  Future<void> delete(String id) async {
    if (plat.isWeb) {
      await BrowserSpeechClient.history('delete', key: id);
      return;
    }
    final dir = await _ensureDir();
    final file = File(p.join(dir.path, '$id.json'));
    if (await file.exists()) {
      await _deleteAudioTracks(await loadEntry(id));
      await file.delete();
    }
  }

  Future<void> clear() async {
    if (plat.isWeb) {
      await BrowserSpeechClient.history('clear');
      return;
    }
    final dir = await _ensureDir();
    if (await dir.exists()) {
      await for (final ent in dir.list()) {
        if (ent is File) await ent.delete();
      }
      final audio = Directory(p.join(dir.path, 'audio'));
      if (await audio.exists()) await audio.delete(recursive: true);
    }
  }

  /// §5.25.2 — Backfill embeddings for all history entries that don't
  /// already have them. Returns the number of entries enriched.
  /// Useful as a one-time reindex when the user first enables
  /// embeddings, or after upgrading from a version without persistence.
  Future<int> backfillEmbeddings(CrispEmbed embedder) async {
    final entries = await list();
    var count = 0;
    for (final entry in entries) {
      if (entry.hasEmbeddings) continue;
      final embeddings = _computeEmbeddings(entry.segments, embedder);
      if (embeddings == null) continue;
      final enriched = entry.withEmbeddings(embeddings);
      await update(enriched);
      count++;
    }
    return count;
  }

  /// §5.25.2 — Encode the full audio clip into a single dense vector
  /// using the embedder's audio tower (BidirLM-Omni etc.). Returns
  /// null if the embedder is null, audio data is unavailable, or the
  /// model doesn't support audio encoding (e.g. text-only MiniLM).
  static List<double>? _computeAudioEmbedding(
    Float32List? audioData,
    CrispEmbed? embedder,
  ) {
    if (embedder == null || audioData == null || audioData.isEmpty) return null;
    try {
      if (!embedder.hasAudio) return null;
      final vec = embedder.encodeAudio(audioData);
      if (vec.isEmpty) return null;
      return vec.toList();
    } catch (e) {
      Log.instance.w('history', 'audio embedding failed',
          fields: {'err': e.toString()});
      return null;
    }
  }

  /// Encode each non-empty segment's text using the given embedder.
  /// Returns null if the embedder is null or produces no vectors.
  static Map<int, List<double>>? _computeEmbeddings(
    List<TranscriptionSegment> segments,
    CrispEmbed? embedder,
  ) {
    if (embedder == null) return null;
    final result = <int, List<double>>{};
    for (var i = 0; i < segments.length; i++) {
      final text = segments[i].text;
      if (text.trim().isEmpty) continue;
      try {
        final vec = embedder.encode(text);
        if (vec.isNotEmpty) {
          result[i] = vec.toList();
        }
      } catch (e) {
        Log.instance.w('history', 'segment embedding failed',
            fields: {'segment': i, 'err': e.toString()});
      }
    }
    return result.isEmpty ? null : result;
  }
}
