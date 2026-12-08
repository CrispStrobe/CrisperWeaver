import 'package:flutter/material.dart';

import '../models/segment_tag.dart';

/// §5.25.10 — Material icon for each [SegmentTag], for use in the UI.
///
/// The tag's [SegmentTag.emoji] stays for plain-text exports, but on screen
/// it rendered as a missing-glyph box ("?") wherever no colour-emoji glyph
/// could be drawn — e.g. the History filter chips in the App Store
/// screenshots. Material Icons ship in the app bundle, so these always
/// render. They are const [IconData] from [Icons], so icon tree-shaking
/// keeps them.
extension SegmentTagIcon on SegmentTag {
  IconData get icon => switch (this) {
        SegmentTag.bookmark => Icons.bookmark_outline,
        SegmentTag.actionItem => Icons.task_alt,
        SegmentTag.question => Icons.help_outline,
        SegmentTag.important => Icons.star_outline,
        SegmentTag.highlight => Icons.highlight,
        SegmentTag.decision => Icons.gavel,
        SegmentTag.followUp => Icons.push_pin_outlined,
      };
}
