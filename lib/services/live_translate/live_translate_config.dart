import 'package:flutter/material.dart';

export '../../utils/language_code.dart' show normaliseLangCode;

/// How the spoken language of each utterance is decided.
enum LiveLidMode {
  /// One fixed spoken language ([LiveTranslateConfig.fixedSource]).
  fixed,

  /// Pick the best available: an audio LID model if one is downloaded, else
  /// a text LID model, else what the recogniser reports.
  auto,

  /// Audio LID (ECAPA / FireRed / Silero / Whisper encoder) on the first
  /// seconds of every utterance, before it is transcribed — the only mode
  /// that can steer recognisers which need a language hint.
  audio,

  /// Text LID (CLD3 / fastText-176 / GlotLID) on every committed sentence.
  /// Works with any multilingual recogniser that detects the language
  /// itself (Parakeet v3, SenseVoice, Qwen3-ASR, …) and costs ~nothing.
  text,

  /// The language the recogniser reports (Whisper's own detection).
  recognizer,
}

enum LiveLayout {
  /// One block per sentence: the source line, its translations under it.
  stacked,

  /// One column per language, sentences aligned across columns — the
  /// conference-screen layout.
  columns,

  /// Two people across a table: the screen split in two, the top half
  /// turned 180° for the person opposite. Each half shows the
  /// conversation in one of [LiveTranslateConfig.faceA] / [faceB].
  faceToFace,
}

enum LiveAudioSource { microphone, systemAudio }

/// Everything the live transcribe + translate screen needs, persisted as
/// JSON through `SettingsService.liveTranslateConfig`.
///
/// The routing table is the heart of it: for each spoken language, the
/// languages to translate into. `fr → [de, en]` means French speech is
/// transcribed and translated into German AND English. A language with an
/// empty list is transcribed only. Speech in a language that has no rule
/// (auto-detection found something unexpected) goes to [defaultTargets].
@immutable
class LiveTranslateConfig {
  const LiveTranslateConfig({
    this.lidMode = LiveLidMode.auto,
    this.fixedSource = 'de',
    this.routes = const {
      'de': ['en'],
      'en': ['de'],
    },
    this.defaultTargets = const ['en'],
    this.asrModel,
    this.translatorModel,
    this.reviseModel,
    this.lidModel,
    this.audioSource = LiveAudioSource.microphone,
    this.microphoneDeviceId = '',
    this.layout = LiveLayout.stacked,
    this.fontSize = 34,
    this.showSource = true,
    this.showDrafts = true,
    this.darkBackground = true,
    this.hiddenLanguages = const {},
    this.finalSilenceMs = 800,
    this.dubEnabled = false,
    this.dubLanguage = '',
    this.dubPauseCapture = true,
    this.saveSessionAudio = false,
    this.faceA = '',
    this.faceB = '',
  });

  final LiveLidMode lidMode;
  final String fixedSource;
  final Map<String, List<String>> routes;
  final List<String> defaultTargets;

  /// Catalog name of the recogniser; null = the app's default ASR model.
  final String? asrModel;

  /// Catalog name of the translator (m2m100 / madlad / a translation chat
  /// LLM); null = transcription only.
  final String? translatorModel;

  /// Catalog name of a slow translator (a translation LLM such as Hy-MT2)
  /// that re-translates whole paragraphs a few seconds later and replaces
  /// the fast sentence-by-sentence translations; null = off.
  final String? reviseModel;

  /// Catalog name of the LID model to prefer; null = best available.
  final String? lidModel;

  final LiveAudioSource audioSource;
  /// Stable platform device ID; empty uses the system default microphone.
  final String microphoneDeviceId;
  final LiveLayout layout;
  final double fontSize;

  /// Show the transcript of the spoken language, not only translations.
  final bool showSource;

  /// Show the dimmed open sentence and its draft translation.
  final bool showDrafts;
  final bool darkBackground;

  /// Languages hidden from the display (e.g. a German-only screen).
  final Set<String> hiddenLanguages;

  /// Trailing silence that closes an utterance.
  final int finalSilenceMs;

  /// Speak each finished translation aloud (live dubbing) with the app's
  /// text-to-speech models. Off by default.
  final bool dubEnabled;

  /// The target language that is voiced; empty = the first target.
  final String dubLanguage;

  /// While a dub plays, feed silence instead of the captured audio, so
  /// the recogniser does not transcribe the dub coming back through the
  /// microphone (or the system-audio loopback).
  final bool dubPauseCapture;

  /// Keep the session's captured audio (and the dub track) as WAV files
  /// next to its History entry. Costs ~115 MB per hour; off by default.
  final bool saveSessionAudio;

  /// The two languages of the face-to-face layout (bottom half = A,
  /// top half = B); empty = the first two spoken languages.
  final String faceA;
  final String faceB;

  static const minFont = 16.0;
  static const maxFont = 120.0;

  /// The languages the spoken language is expected to be one of. Audio /
  /// text LID results outside this set are only accepted when confident.
  Set<String> get expectedSources =>
      lidMode == LiveLidMode.fixed ? {fixedSource} : routes.keys.toSet();

  /// Translation targets for speech in [lang] (never [lang] itself).
  List<String> targetsFor(String lang) {
    final t = routes[lang] ?? defaultTargets;
    return [
      for (final x in t)
        if (x != lang) x
    ];
  }

  /// Every language that can appear on screen, in a stable order: the
  /// spoken languages first, then the targets. Drives the column layout.
  List<String> get displayLanguages {
    final out = <String>[];
    void add(String l) {
      if (!out.contains(l)) out.add(l);
    }

    if (lidMode == LiveLidMode.fixed) {
      add(fixedSource);
      targetsFor(fixedSource).forEach(add);
    } else {
      routes.keys.forEach(add);
      for (final v in routes.values) {
        v.forEach(add);
      }
      defaultTargets.forEach(add);
    }
    return out;
  }

  /// Every translation target of the routing table, in display order.
  List<String> get allTargets {
    final out = <String>[];
    final srcs = lidMode == LiveLidMode.fixed ? [fixedSource] : routes.keys;
    for (final s in srcs) {
      for (final t in targetsFor(s)) {
        if (!out.contains(t)) out.add(t);
      }
    }
    if (lidMode != LiveLidMode.fixed) {
      for (final t in defaultTargets) {
        if (!out.contains(t)) out.add(t);
      }
    }
    return out;
  }

  /// The language the dub speaks, or null when nothing is translated.
  String? get effectiveDubLanguage {
    final t = allTargets;
    if (t.isEmpty) return null;
    return t.contains(dubLanguage) ? dubLanguage : t.first;
  }

  /// The face-to-face pair (bottom, top) after filling in defaults.
  (String, String) get facePair {
    final langs = displayLanguages;
    final a = faceA.isNotEmpty ? faceA : (langs.firstOrNull ?? 'en');
    final b = faceB.isNotEmpty && faceB != a
        ? faceB
        : langs.firstWhere((x) => x != a, orElse: () => a == 'en' ? 'de' : 'en');
    return (a, b);
  }

  bool get needsTranslator => lidMode == LiveLidMode.fixed
      ? targetsFor(fixedSource).isNotEmpty
      : routes.values.any((v) => v.isNotEmpty) || defaultTargets.isNotEmpty;

  LiveTranslateConfig copyWith({
    LiveLidMode? lidMode,
    String? fixedSource,
    Map<String, List<String>>? routes,
    List<String>? defaultTargets,
    String? asrModel,
    bool clearAsrModel = false,
    String? translatorModel,
    bool clearTranslatorModel = false,
    String? reviseModel,
    bool clearReviseModel = false,
    String? lidModel,
    bool clearLidModel = false,
    LiveAudioSource? audioSource,
    String? microphoneDeviceId,
    LiveLayout? layout,
    double? fontSize,
    bool? showSource,
    bool? showDrafts,
    bool? darkBackground,
    Set<String>? hiddenLanguages,
    int? finalSilenceMs,
    bool? dubEnabled,
    String? dubLanguage,
    bool? dubPauseCapture,
    bool? saveSessionAudio,
    String? faceA,
    String? faceB,
  }) =>
      LiveTranslateConfig(
        lidMode: lidMode ?? this.lidMode,
        fixedSource: fixedSource ?? this.fixedSource,
        routes: routes ?? this.routes,
        defaultTargets: defaultTargets ?? this.defaultTargets,
        asrModel: clearAsrModel ? null : (asrModel ?? this.asrModel),
        translatorModel: clearTranslatorModel
            ? null
            : (translatorModel ?? this.translatorModel),
        reviseModel:
            clearReviseModel ? null : (reviseModel ?? this.reviseModel),
        lidModel: clearLidModel ? null : (lidModel ?? this.lidModel),
        audioSource: audioSource ?? this.audioSource,
        microphoneDeviceId: microphoneDeviceId ?? this.microphoneDeviceId,
        layout: layout ?? this.layout,
        fontSize: (fontSize ?? this.fontSize).clamp(minFont, maxFont),
        showSource: showSource ?? this.showSource,
        showDrafts: showDrafts ?? this.showDrafts,
        darkBackground: darkBackground ?? this.darkBackground,
        hiddenLanguages: hiddenLanguages ?? this.hiddenLanguages,
        finalSilenceMs: finalSilenceMs ?? this.finalSilenceMs,
        dubEnabled: dubEnabled ?? this.dubEnabled,
        dubLanguage: dubLanguage ?? this.dubLanguage,
        dubPauseCapture: dubPauseCapture ?? this.dubPauseCapture,
        saveSessionAudio: saveSessionAudio ?? this.saveSessionAudio,
        faceA: faceA ?? this.faceA,
        faceB: faceB ?? this.faceB,
      );

  Map<String, Object?> toJson() => {
        'lidMode': lidMode.name,
        'fixedSource': fixedSource,
        'routes': routes,
        'defaultTargets': defaultTargets,
        'asrModel': asrModel,
        'translatorModel': translatorModel,
        'reviseModel': reviseModel,
        'lidModel': lidModel,
        'audioSource': audioSource.name,
        'microphoneDeviceId': microphoneDeviceId,
        'layout': layout.name,
        'fontSize': fontSize,
        'showSource': showSource,
        'showDrafts': showDrafts,
        'darkBackground': darkBackground,
        'hiddenLanguages': hiddenLanguages.toList(),
        'finalSilenceMs': finalSilenceMs,
        'dubEnabled': dubEnabled,
        'dubLanguage': dubLanguage,
        'dubPauseCapture': dubPauseCapture,
        'saveSessionAudio': saveSessionAudio,
        'faceA': faceA,
        'faceB': faceB,
      };

  /// Lenient: unknown or malformed fields fall back to the defaults, so a
  /// config saved by a newer build never crashes an older one.
  factory LiveTranslateConfig.fromJson(Map<String, Object?>? j) {
    const d = LiveTranslateConfig();
    if (j == null) return d;
    T pick<T extends Enum>(List<T> values, Object? v, T fallback) =>
        values.firstWhere((e) => e.name == v, orElse: () => fallback);
    List<String> strList(Object? v, List<String> fallback) =>
        v is List ? [for (final x in v) if (x is String) x] : fallback;
    Map<String, List<String>> routes = d.routes;
    final r = j['routes'];
    if (r is Map) {
      routes = {
        for (final e in r.entries)
          if (e.key is String) e.key as String: strList(e.value, const [])
      };
    }
    return LiveTranslateConfig(
      lidMode: pick(LiveLidMode.values, j['lidMode'], d.lidMode),
      fixedSource: j['fixedSource'] as String? ?? d.fixedSource,
      routes: routes,
      defaultTargets: strList(j['defaultTargets'], d.defaultTargets),
      asrModel: j['asrModel'] as String?,
      translatorModel: j['translatorModel'] as String?,
      reviseModel: j['reviseModel'] as String?,
      lidModel: j['lidModel'] as String?,
      audioSource:
          pick(LiveAudioSource.values, j['audioSource'], d.audioSource),
      microphoneDeviceId: j['microphoneDeviceId'] is String
          ? j['microphoneDeviceId'] as String
          : '',
      layout: pick(LiveLayout.values, j['layout'], d.layout),
      fontSize: ((j['fontSize'] as num?)?.toDouble() ?? d.fontSize)
          .clamp(minFont, maxFont),
      showSource: j['showSource'] as bool? ?? d.showSource,
      showDrafts: j['showDrafts'] as bool? ?? d.showDrafts,
      darkBackground: j['darkBackground'] as bool? ?? d.darkBackground,
      hiddenLanguages:
          strList(j['hiddenLanguages'], const []).toSet(),
      finalSilenceMs: (j['finalSilenceMs'] as num?)?.toInt() ?? d.finalSilenceMs,
      dubEnabled: j['dubEnabled'] is bool ? j['dubEnabled'] as bool : false,
      dubLanguage: j['dubLanguage'] is String ? j['dubLanguage'] as String : '',
      dubPauseCapture:
          j['dubPauseCapture'] is bool ? j['dubPauseCapture'] as bool : true,
      saveSessionAudio:
          j['saveSessionAudio'] is bool ? j['saveSessionAudio'] as bool : false,
      faceA: j['faceA'] is String ? j['faceA'] as String : '',
      faceB: j['faceB'] is String ? j['faceB'] as String : '',
    );
  }

  /// One-tap starting points for the routing table.
  static const presets = <String, Map<String, List<String>>>{
    'de ⇄ en': {
      'de': ['en'],
      'en': ['de'],
    },
    'de · en · fr': {
      'de': ['en'],
      'en': ['de'],
      'fr': ['de', 'en'],
    },
    'en ⇄ es': {
      'en': ['es'],
      'es': ['en'],
    },
    'en ⇄ fr': {
      'en': ['fr'],
      'fr': ['en'],
    },
  };
}

/// Stable, distinguishable colours per language, so a viewer learns
/// "blue is English" once and can read a mixed screen at a glance.
///
/// Hues are fixed for the languages most likely to share a screen and
/// hashed for the rest; lightness depends on the background so the same
/// language keeps its hue on dark and light displays.
class LanguageColors {
  static const _hues = <String, double>{
    'de': 42, // amber
    'en': 205, // sky blue
    'fr': 335, // rose
    'es': 22, // orange
    'it': 125, // green
    'pt': 165, // sea green
    'nl': 275, // violet
    'pl': 0, // red
    'ru': 245, // indigo
    'uk': 55, // yellow
    'zh': 12, // vermilion
    'ja': 315, // magenta
    'ko': 225, // blue
    'ar': 150, // emerald
    'tr': 295, // purple
    'cs': 185, // cyan
    'sv': 195,
    'da': 350,
    'hi': 30,
    'el': 215,
  };

  static double hueFor(String lang) {
    final h = _hues[lang];
    if (h != null) return h;
    var x = 0;
    for (final c in lang.codeUnits) {
      x = (x * 31 + c) & 0x7fffffff;
    }
    return (x % 360).toDouble();
  }

  static Color of(String lang, {required bool dark}) => HSLColor.fromAHSL(
        1,
        hueFor(lang),
        dark ? 0.85 : 0.75,
        dark ? 0.70 : 0.33,
      ).toColor();
}

/// The language's own name for itself — what an audience reads fastest
/// next to a caption ("Deutsch", "English", "Français"). Falls back to the
/// upper-cased code.
String languageAutonym(String code) => _autonyms[code] ?? code.toUpperCase();

const _autonyms = {
  'af': 'Afrikaans', 'ar': 'العربية', 'az': 'Azərbaycan', 'be': 'Беларуская',
  'bg': 'Български', 'bn': 'বাংলা', 'bs': 'Bosanski', 'ca': 'Català',
  'cs': 'Čeština', 'cy': 'Cymraeg', 'da': 'Dansk', 'de': 'Deutsch',
  'el': 'Ελληνικά', 'en': 'English', 'es': 'Español', 'et': 'Eesti',
  'fa': 'فارسی', 'fi': 'Suomi', 'fr': 'Français', 'ga': 'Gaeilge',
  'gl': 'Galego', 'gu': 'ગુજરાતી', 'he': 'עברית', 'hi': 'हिन्दी',
  'hr': 'Hrvatski', 'hu': 'Magyar', 'id': 'Bahasa Indonesia',
  'is': 'Íslenska', 'it': 'Italiano', 'ja': '日本語', 'ka': 'ქართული',
  'kk': 'Қазақ', 'km': 'ខ្មែរ', 'kn': 'ಕನ್ನಡ', 'ko': '한국어',
  'lt': 'Lietuvių', 'lv': 'Latviešu', 'mk': 'Македонски', 'ml': 'മലയാളം',
  'mn': 'Монгол', 'mr': 'मराठी', 'ms': 'Bahasa Melayu', 'mt': 'Malti',
  'my': 'မြန်မာ', 'ne': 'नेपाली', 'nl': 'Nederlands', 'no': 'Norsk',
  'pa': 'ਪੰਜਾਬੀ', 'pl': 'Polski', 'ps': 'پښتو', 'pt': 'Português',
  'ro': 'Română', 'ru': 'Русский', 'si': 'සිංහල', 'sk': 'Slovenčina',
  'sl': 'Slovenščina', 'so': 'Soomaali', 'sq': 'Shqip', 'sr': 'Српски',
  'sv': 'Svenska', 'sw': 'Kiswahili', 'ta': 'தமிழ்', 'te': 'తెలుగు',
  'th': 'ไทย', 'tl': 'Tagalog', 'tr': 'Türkçe', 'uk': 'Українська',
  'ur': 'اردو', 'vi': 'Tiếng Việt', 'xh': 'isiXhosa', 'yi': 'ייִדיש',
  'zh': '中文', 'zu': 'isiZulu',
};
