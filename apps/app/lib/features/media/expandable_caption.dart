import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';

/// Beschreibung in der Fotoansicht: zugeklappt höchstens [maxLines] Zeilen; ist der Text länger, steht «Mehr»
/// darunter. Aufgeklappt zeigt sie alles (bei sehr langen Texten scrollbar) und «Weniger».
///
/// Eigener Überlauf-Test statt `TextOverflow.ellipsis`: Flutter setzt keine «…», wenn der Text genau an einem
/// Zeilenumbruch abgeschnitten wird – dann sah man nicht, dass noch etwas folgt.
class ExpandableCaption extends StatefulWidget {
  const ExpandableCaption({super.key, required this.text, this.maxLines = 3, this.style});

  final String text;
  final int maxLines;
  final TextStyle? style;

  @override
  State<ExpandableCaption> createState() => _ExpandableCaptionState();
}

class _ExpandableCaptionState extends State<ExpandableCaption> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final style = widget.style ?? const TextStyle(color: Colors.white, fontSize: 15, height: 1.35);
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.text, style: style),
          maxLines: widget.maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final overflows = painter.didExceedMaxLines;
        painter.dispose();

        final toggle = overflows
            ? Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  _expanded ? l10n.mediaCaptionLess : l10n.mediaCaptionMore,
                  style: style.copyWith(fontWeight: FontWeight.w700, color: style.color?.withValues(alpha: 0.8)),
                ),
              )
            : null;

        final body = _expanded
            ? ConstrainedBox(
                // Sehr lange Beschreibungen scrollen, statt das Foto zu verdecken
                constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.4),
                child: SingleChildScrollView(child: Text(widget.text, style: style)),
              )
            : Text(widget.text, style: style, maxLines: widget.maxLines, overflow: TextOverflow.clip);

        return GestureDetector(
          key: const ValueKey('caption-toggle'),
          behavior: HitTestBehavior.opaque,
          onTap: overflows ? () => setState(() => _expanded = !_expanded) : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [body, ?toggle],
          ),
        );
      },
    );
  }
}
