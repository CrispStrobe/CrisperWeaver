/// Translation glossary: forced source → target term pairs.
///
/// Applied the same way on every translation path (live captions, the
/// Translate screen, the translator worker):
///
/// * a translation LLM (Hy-MT2, Index-Translate) gets the pairs as an
///   instruction in its prompt ([promptHint]) — it can inflect the term to
///   fit the sentence;
/// * a sequence-to-sequence translator (M2M-100, MADLAD, Opus-MT) cannot
///   take instructions, so each source term is swapped for an opaque
///   placeholder before translation ([protect]) and the placeholder for the
///   target term afterwards ([GlossaryProtected.restore]). Such models copy
///   an unknown upper-case token through unchanged in practice; a
///   placeholder the model mangled beyond recognition is left as the model
///   wrote it (and logged by the caller), never guessed.
library;

/// One forced pair. [srcLang] / [tgtLang] restrict it to one direction;
/// empty means "any language".
class GlossaryTerm {
  const GlossaryTerm({
    required this.source,
    required this.target,
    this.srcLang = '',
    this.tgtLang = '',
  });

  final String source;
  final String target;
  final String srcLang;
  final String tgtLang;

  bool get isValid => source.trim().isNotEmpty && target.trim().isNotEmpty;

  bool appliesTo(String src, String tgt) =>
      (srcLang.isEmpty || srcLang == src) &&
      (tgtLang.isEmpty || tgtLang == tgt);

  Map<String, Object?> toJson() => {
        'source': source,
        'target': target,
        if (srcLang.isNotEmpty) 'srcLang': srcLang,
        if (tgtLang.isNotEmpty) 'tgtLang': tgtLang,
      };

  static GlossaryTerm? fromJson(Object? j) {
    if (j is! Map) return null;
    final s = j['source'], t = j['target'];
    if (s is! String || t is! String) return null;
    final term = GlossaryTerm(
      source: s,
      target: t,
      srcLang: j['srcLang'] is String ? j['srcLang'] as String : '',
      tgtLang: j['tgtLang'] is String ? j['tgtLang'] as String : '',
    );
    return term.isValid ? term : null;
  }

  @override
  bool operator ==(Object other) =>
      other is GlossaryTerm &&
      other.source == source &&
      other.target == target &&
      other.srcLang == srcLang &&
      other.tgtLang == tgtLang;

  @override
  int get hashCode => Object.hash(source, target, srcLang, tgtLang);
}

/// Text with its glossary terms replaced by placeholders.
class GlossaryProtected {
  const GlossaryProtected(this.text, this._targets);

  /// What goes to the translator.
  final String text;

  /// Placeholder index → target term.
  final List<String> _targets;

  bool get isEmpty => _targets.isEmpty;

  /// Placeholders the translator dropped or mangled, after [restore].
  int missing(String translated) {
    var n = 0;
    for (var i = 0; i < _targets.length; i++) {
      if (!_placeholderPattern(i).hasMatch(translated)) n++;
    }
    return n;
  }

  /// Swap every placeholder in [translated] for its target term. Tolerates
  /// what translators do to an unknown token: changed case and inserted
  /// spaces ("Zxg 0 Qz").
  String restore(String translated) {
    var out = translated;
    for (var i = 0; i < _targets.length; i++) {
      out = out.replaceAll(_placeholderPattern(i), _targets[i]);
    }
    return out;
  }

  static RegExp _placeholderPattern(int i) =>
      RegExp(r'Z\s*X\s*G\s*' + _digits(i) + r'\s*Q\s*Z', caseSensitive: false);

  static String _digits(int i) => i.toString().split('').join(r'\s*');
}

/// Pure functions over a list of [GlossaryTerm]s.
class TranslationGlossary {
  const TranslationGlossary(this.terms);

  final List<GlossaryTerm> terms;

  static const empty = TranslationGlossary([]);

  bool get isEmpty => terms.isEmpty;

  /// Placeholder for term [i]: letters a tokenizer splits into stable
  /// pieces and a translator has no word for.
  static String placeholder(int i) => 'ZXG${i}QZ';

  /// The terms for [src] → [tgt] that occur in [text], longest source
  /// first (so "machine learning" wins over "learning").
  List<GlossaryTerm> relevant(String text, String src, String tgt) {
    final out = [
      for (final t in terms)
        if (t.isValid && t.appliesTo(src, tgt) && _find(text, t.source) != null)
          t
    ]..sort((a, b) => b.source.length.compareTo(a.source.length));
    return out;
  }

  /// Replace every whole-word, case-insensitive occurrence of a relevant
  /// source term with a placeholder.
  GlossaryProtected protect(String text, String src, String tgt) {
    final rel = relevant(text, src, tgt);
    if (rel.isEmpty) return GlossaryProtected(text, const []);
    var out = text;
    final targets = <String>[];
    for (final t in rel) {
      final re = _termPattern(t.source);
      if (!re.hasMatch(out)) continue; // swallowed by a longer term
      out = out.replaceAll(re, placeholder(targets.length));
      targets.add(t.target);
    }
    return GlossaryProtected(out, targets);
  }

  /// An instruction for a translation LLM, or '' when no term applies.
  String promptHint(String text, String src, String tgt) {
    final rel = relevant(text, src, tgt);
    if (rel.isEmpty) return '';
    final pairs = rel.map((t) => '"${t.source}" → "${t.target}"').join('; ');
    return 'Use these fixed term translations: $pairs.';
  }

  /// Wire form for isolate messages: `[[source, target], …]` of the
  /// relevant terms only.
  List<List<String>> toWire(String text, String src, String tgt) => [
        for (final t in relevant(text, src, tgt)) [t.source, t.target]
      ];

  /// Inverse of [toWire]; the pairs were already filtered by language.
  static TranslationGlossary fromWire(Object? wire) {
    if (wire is! List) return empty;
    return TranslationGlossary([
      for (final p in wire)
        if (p is List && p.length == 2 && p[0] is String && p[1] is String)
          GlossaryTerm(source: p[0] as String, target: p[1] as String)
    ]);
  }

  List<Object?> toJson() => [for (final t in terms) t.toJson()];

  static TranslationGlossary fromJson(Object? j) {
    if (j is! List) return empty;
    return TranslationGlossary([
      for (final x in j)
        if (GlossaryTerm.fromJson(x) case final t?) t
    ]);
  }

  static int? _find(String text, String term) =>
      _termPattern(term).firstMatch(text)?.start;

  /// Whole-word where the term starts / ends with a word character; plain
  /// substring otherwise (CJK has no word boundaries).
  static RegExp _termPattern(String term) {
    final t = term.trim();
    final esc = RegExp.escape(t);
    final pre = t.isNotEmpty && _isWordChar(t[0]) ? r'(?<![\p{L}\p{N}_])' : '';
    final post = t.isNotEmpty && _isWordChar(t[t.length - 1])
        ? r'(?![\p{L}\p{N}_])'
        : '';
    return RegExp('$pre$esc$post', caseSensitive: false, unicode: true);
  }

  static final _wordChar = RegExp(r'^[\p{L}\p{N}_]$', unicode: true);
  static final _noSpaceScript = RegExp(
      r'^[\p{Script=Han}\p{Script=Hiragana}\p{Script=Katakana}'
      r'\p{Script=Hangul}\p{Script=Thai}]$',
      unicode: true);

  /// A letter of a script that separates words with spaces.
  static bool _isWordChar(String c) =>
      _wordChar.hasMatch(c) && !_noSpaceScript.hasMatch(c);
}
