import 'live_translate_controller.dart' show LiveUnit;

/// One caption line on one half of the face-to-face board.
class FaceLine {
  const FaceLine(this.text, {this.own = false, this.pending = false});

  final String text;

  /// The reader's own words (their side's language was spoken).
  final bool own;

  /// The translation into this side's language is still on its way.
  final bool pending;
}

/// What the half of the face-to-face board that reads [side] shows for
/// [unit], or null when it shows nothing.
///
/// The sentence's detected language routes it: spoken in [side], it is the
/// reader's own speech (shown dimmed when [showOwn]); spoken in another
/// language, the reader gets its translation into [side]. Sentences
/// translated as part of a later paragraph revision show nothing here;
/// the revision appears under the last sentence of the paragraph.
FaceLine? faceToFaceLine(LiveUnit unit, String side, {bool showOwn = true}) {
  if (unit.lang == side) {
    return showOwn ? FaceLine(unit.text, own: true) : null;
  }
  if (!unit.targets.contains(side)) return null;
  final tr = unit.visibleTranslation(side);
  if (tr != null) return FaceLine(tr);
  if (unit.merged.contains(side)) return null;
  return unit.isPending(side) ? const FaceLine('…', pending: true) : null;
}
