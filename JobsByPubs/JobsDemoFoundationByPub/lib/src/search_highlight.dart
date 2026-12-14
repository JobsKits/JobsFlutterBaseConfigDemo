import 'package:material_ui/material_ui.dart';

// 作用：标记显示文本中匹配搜索词的部分。

/// Marks literal matches without changing the text or its inherited style.
TextSpan jobsSearchHighlight(
  BuildContext context,
  String text,
  String query, {
  TextStyle? style,
}) {
  if (query.isEmpty) {
    return TextSpan(
      text: text,
      style: style,
    );
  }

  final needle = query.toLowerCase();
  final folded = text.toLowerCase();
  var index = folded.indexOf(needle);
  if (index < 0) {
    return TextSpan(
      text: text,
      style: style,
    );
  }

  // Lowercasing can change UTF-16 length on the web. Map those offsets back
  // to the original characters before building the visible spans.
  final offsets = <(int, int)>[];
  if (folded.length != text.length) {
    var start = 0;
    for (final rune in text.runes) {
      final character = String.fromCharCode(rune);
      final end = start + character.length;
      offsets.addAll(
        List.filled(
          character.toLowerCase().length,
          (start, end),
        ),
      );
      start = end;
    }
  }

  final matchStyle = TextStyle(
    color: Colors.white,
    backgroundColor: Theme.of(context).brightness == Brightness.dark
        ? const Color(0xFF616161)
        : const Color(0xFF927000),
  );
  final spans = <TextSpan>[];
  var cursor = 0;
  while (index >= 0) {
    final last = index + needle.length - 1;
    final start = offsets.isEmpty ? index : offsets[index].$1;
    final end = offsets.isEmpty ? last + 1 : offsets[last].$2;
    if (start > cursor) {
      spans.add(
        TextSpan(
          text: text.substring(cursor, start),
        ),
      );
      cursor = start;
    }
    if (end > cursor) {
      spans.add(
        TextSpan(
          text: text.substring(cursor, end),
          style: matchStyle,
        ),
      );
      cursor = end;
    }
    index = folded.indexOf(
      needle,
      index + 1,
    );
  }
  if (cursor < text.length) {
    spans.add(
      TextSpan(
        text: text.substring(cursor),
      ),
    );
  }
  return TextSpan(
    style: style,
    children: spans,
  );
}
