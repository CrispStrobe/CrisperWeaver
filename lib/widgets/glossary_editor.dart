import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/app_localizations.dart';
import '../services/settings_service.dart';
import '../services/translation_glossary.dart';

/// Opens the glossary editor and saves the result to settings. Returns
/// true when the user saved.
Future<bool> showGlossaryEditor(BuildContext context, WidgetRef ref) async {
  final settings = ref.read(settingsServiceProvider);
  final result = await showDialog<TranslationGlossary>(
    context: context,
    builder: (_) => GlossaryEditorDialog(initial: settings.translationGlossary),
  );
  if (result == null) return false;
  await settings.setTranslationGlossary(result);
  return true;
}

/// Toolbar / setup button that shows the term count and opens the editor.
class GlossaryButton extends ConsumerStatefulWidget {
  const GlossaryButton({super.key, this.compact = false});

  /// An icon button (app bars) instead of a labelled one.
  final bool compact;

  @override
  ConsumerState<GlossaryButton> createState() => _GlossaryButtonState();
}

class _GlossaryButtonState extends ConsumerState<GlossaryButton> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final n =
        ref.read(settingsServiceProvider).translationGlossary.terms.length;
    Future<void> open() async {
      if (await showGlossaryEditor(context, ref) && mounted) setState(() {});
    }

    if (widget.compact) {
      return IconButton(
        key: const ValueKey('glossary-button'),
        tooltip: l.glossaryTitle,
        icon: Badge(
          isLabelVisible: n > 0,
          label: Text('$n'),
          child: const Icon(Icons.menu_book_outlined),
        ),
        onPressed: open,
      );
    }
    return OutlinedButton.icon(
      key: const ValueKey('glossary-button'),
      icon: const Icon(Icons.menu_book_outlined),
      label: Text(l.glossaryButton(n)),
      onPressed: open,
    );
  }
}

/// Editable list of forced source → target term pairs, optionally limited
/// to one language direction.
class GlossaryEditorDialog extends StatefulWidget {
  const GlossaryEditorDialog({super.key, required this.initial});
  final TranslationGlossary initial;

  @override
  State<GlossaryEditorDialog> createState() => _GlossaryEditorDialogState();
}

class _Row {
  _Row(GlossaryTerm t)
      : source = TextEditingController(text: t.source),
        target = TextEditingController(text: t.target),
        srcLang = TextEditingController(text: t.srcLang),
        tgtLang = TextEditingController(text: t.tgtLang);
  final TextEditingController source, target, srcLang, tgtLang;

  GlossaryTerm get term => GlossaryTerm(
        source: source.text.trim(),
        target: target.text.trim(),
        srcLang: srcLang.text.trim().toLowerCase(),
        tgtLang: tgtLang.text.trim().toLowerCase(),
      );

  void dispose() {
    source.dispose();
    target.dispose();
    srcLang.dispose();
    tgtLang.dispose();
  }
}

class _GlossaryEditorDialogState extends State<GlossaryEditorDialog> {
  late final List<_Row> _rows = [
    for (final t in widget.initial.terms) _Row(t),
  ];

  @override
  void initState() {
    super.initState();
    if (_rows.isEmpty) {
      _rows.add(_Row(const GlossaryTerm(source: '', target: '')));
    }
  }

  @override
  void dispose() {
    for (final r in _rows) {
      r.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    Widget field(TextEditingController c, String label, {double? width}) {
      final f = TextField(
        controller: c,
        decoration: InputDecoration(labelText: label, isDense: true),
      );
      return width == null
          ? Expanded(child: f)
          : SizedBox(width: width, child: f);
    }

    return AlertDialog(
      title: Text(l.glossaryTitle),
      content: SizedBox(
        width: 640,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l.glossaryHelp, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            Flexible(
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (var i = 0; i < _rows.length; i++)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          field(_rows[i].source, l.glossarySource),
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 6),
                            child: Icon(Icons.arrow_forward, size: 18),
                          ),
                          field(_rows[i].target, l.glossaryTarget),
                          const SizedBox(width: 8),
                          field(_rows[i].srcLang, l.glossaryFrom, width: 56),
                          const SizedBox(width: 4),
                          field(_rows[i].tgtLang, l.glossaryTo, width: 56),
                          IconButton(
                            tooltip: l.liveRemove,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => setState(() {
                              _rows.removeAt(i).dispose();
                            }),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            TextButton.icon(
              icon: const Icon(Icons.add),
              label: Text(l.glossaryAdd),
              onPressed: () => setState(() =>
                  _rows.add(_Row(const GlossaryTerm(source: '', target: '')))),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(
            context,
            TranslationGlossary([
              for (final r in _rows)
                if (r.term.isValid) r.term
            ]),
          ),
          child: Text(MaterialLocalizations.of(context).saveButtonLabel),
        ),
      ],
    );
  }
}
