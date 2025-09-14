import 'package:flutter/material.dart';
import 'package:flutter/gestures.dart';

import 'package:church_sabbath_school/core/models/highlight.dart';

class HighlightableText extends StatefulWidget {
  final String text;
  final List<Highlight> highlights;
  final Function(String text, int startOffset, int endOffset)? onTextSelected;
  final Function(Highlight highlight)? onHighlightTapped;
  final TextStyle? style;

  const HighlightableText({
    super.key,
    required this.text,
    required this.highlights,
    this.onTextSelected,
    this.onHighlightTapped,
    this.style,
  });

  @override
  State<HighlightableText> createState() => _HighlightableTextState();
}

class _HighlightableTextState extends State<HighlightableText> {

  @override
  Widget build(BuildContext context) {
    return SelectableText.rich(
      _buildTextSpan(),
      style: widget.style ?? Theme.of(context).textTheme.bodyLarge,
      onSelectionChanged: (selection, cause) {
        if (selection.isValid) {
          final selectedText = widget.text.substring(selection.start, selection.end);
          widget.onTextSelected?.call(selectedText, selection.start, selection.end);
        }
      },
    );
  }

  TextSpan _buildTextSpan() {
    final textSpans = <TextSpan>[];
    int currentIndex = 0;

    // Sort highlights by start offset
    final sortedHighlights = List<Highlight>.from(widget.highlights)
      ..sort((a, b) => a.startOffset.compareTo(b.startOffset));

    for (final highlight in sortedHighlights) {
      // Add text before highlight
      if (currentIndex < highlight.startOffset) {
        textSpans.add(TextSpan(
          text: widget.text.substring(currentIndex, highlight.startOffset),
          style: widget.style ?? Theme.of(context).textTheme.bodyLarge,
        ));
      }

      // Add highlighted text
      textSpans.add(TextSpan(
        text: widget.text.substring(highlight.startOffset, highlight.endOffset),
        style: (widget.style ?? Theme.of(context).textTheme.bodyLarge)?.copyWith(
          backgroundColor: _getHighlightColor(highlight.color),
          fontWeight: FontWeight.bold,
        ),
        recognizer: TapGestureRecognizer()
          ..onTap = () {
            widget.onHighlightTapped?.call(highlight);
          },
      ));

      currentIndex = highlight.endOffset;
    }

    // Add remaining text
    if (currentIndex < widget.text.length) {
      textSpans.add(TextSpan(
        text: widget.text.substring(currentIndex),
        style: widget.style ?? Theme.of(context).textTheme.bodyLarge,
      ));
    }

    return TextSpan(children: textSpans);
  }

  Color _getHighlightColor(String colorName) {
    switch (colorName.toLowerCase()) {
      case 'yellow':
        return Colors.yellow.withValues(alpha: 0.3);
      case 'green':
        return Colors.green.withValues(alpha: 0.3);
      case 'blue':
        return Colors.blue.withValues(alpha: 0.3);
      case 'pink':
        return Colors.pink.withValues(alpha: 0.3);
      case 'orange':
        return Colors.orange.withValues(alpha: 0.3);
      case 'purple':
        return Colors.purple.withValues(alpha: 0.3);
      default:
        return Colors.yellow.withValues(alpha: 0.3);
    }
  }
}
