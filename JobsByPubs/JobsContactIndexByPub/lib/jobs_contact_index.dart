import 'dart:convert';
import 'package:flutter/widgets.dart';
import 'package:unorm_dart/unorm_dart.dart' as unorm;

// 作用：整理联系人分组与字母索引，提供列表定位和显示。

const _avatarPalette = [
  Color(0xFFA33549),
  Color(0xFFA45225),
  Color(0xFF8B6416),
  Color(0xFF397348),
  Color(0xFF216F6D),
  Color(0xFF236B9B),
  Color(0xFF4859A4),
  Color(0xFF6A4B94),
  Color(0xFF8D4779),
  Color(0xFF546580),
];

/// Matches the native apps' stable username colors in every theme.
Color jobsContactAvatarBackground(String name) {
  final normalized = _lowercaseName(unorm.nfkc(name.trim()));
  if (normalized.isEmpty) return _avatarPalette.last;

  var hash = 0x811c9dc5;
  for (final byte in utf8.encode(normalized)) {
    final value = hash ^ byte;
    // Split the FNV prime so the full calculation stays exact on Flutter Web.
    hash = ((value & 0xff) * 0x1000000 + value * 0x193).toUnsigned(32);
  }
  return _avatarPalette[hash % _avatarPalette.length];
}

final _caseIgnorable = RegExp(
  r'\p{Case_Ignorable}',
  unicode: true,
);
final _cased = RegExp(
  r'\p{Cased}',
  unicode: true,
);

String _lowercaseName(String name) {
  // Dart VM uses simple mappings for dotted I and Greek final sigma.
  final expanded = name.replaceAll('İ', 'i\u0307');
  if (!expanded.contains('Σ')) return expanded.toLowerCase();

  final characters = expanded.runes.map(String.fromCharCode).toList();
  bool nearestIsCased(int index, int step) {
    while (index >= 0 && index < characters.length) {
      final character = characters[index];
      if (!_caseIgnorable.hasMatch(character)) {
        return _cased.hasMatch(character);
      }
      index += step;
    }
    return false;
  }

  for (var index = 0; index < characters.length; index++) {
    if (characters[index] == 'Σ' &&
        nearestIsCased(
          index - 1,
          -1,
        ) &&
        !nearestIsCased(
          index + 1,
          1,
        )) {
      characters[index] = 'ς';
    }
  }
  return characters.join().toLowerCase();
}

/// Uses the first visible character without splitting composed emoji.
String jobsContactAvatarGlyph(String name) {
  final initial = name.trim().characters.firstOrNull ?? '#';
  final uppercase = initial.toUpperCase();
  return uppercase.characters.length == 1 ? uppercase : initial;
}

/// An index controlled by the contact list's current visible section.
class JobsContactIndex extends StatefulWidget {
  const JobsContactIndex({
    super.key,
    required this.sections,
    required this.available,
    required this.selected,
    required this.onSelection,
    required this.activeColor,
    required this.inactiveColor,
    this.onDragSelection,
    this.width = 36,
  });

  static const alphabet = [
    'A',
    'B',
    'C',
    'D',
    'E',
    'F',
    'G',
    'H',
    'I',
    'J',
    'K',
    'L',
    'M',
    'N',
    'O',
    'P',
    'Q',
    'R',
    'S',
    'T',
    'U',
    'V',
    'W',
    'X',
    'Y',
    'Z',
    '#',
  ];

  final List<String> sections;
  final Set<String> available;
  final String? selected;
  final ValueChanged<String> onSelection;
  final ValueChanged<String?>? onDragSelection;
  final Color activeColor;
  final Color inactiveColor;
  final double width;

  @override
  State<JobsContactIndex> createState() => _JobsContactIndexState();
}

class _JobsContactIndexState extends State<JobsContactIndex> {
  int? _pointer;
  String? _last;

  void _track(PointerEvent event, double rowHeight) {
    if (_pointer != event.pointer) return;
    final index = (event.localPosition.dy / rowHeight).floor();
    if (index < 0 || index >= widget.sections.length) return;
    final section = widget.sections[index];
    if (!widget.available.contains(section) || section == _last) return;
    _last = section;
    widget.onSelection(section);
    widget.onDragSelection?.call(section);
  }

  void _end(PointerEvent event) {
    if (_pointer != event.pointer) return;
    _pointer = null;
    _last = null;
    widget.onDragSelection?.call(null);
  }

  @override
  Widget build(BuildContext context) {
    if (widget.sections.isEmpty) return const SizedBox.shrink();
    return SizedBox(
      width: widget.width,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final rowHeight = (constraints.maxHeight / widget.sections.length)
              .clamp(0.0, 16.0)
              .toDouble();
          if (rowHeight <= 0) return const SizedBox.shrink();
          final reduceMotion =
              MediaQuery.maybeOf(context)?.disableAnimations ?? false;
          return Align(
            heightFactor: 1,
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: (event) {
                if (_pointer != null) return;
                _pointer = event.pointer;
                _track(event, rowHeight);
              },
              onPointerMove: (event) => _track(event, rowHeight),
              onPointerUp: _end,
              onPointerCancel: _end,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (final section in widget.sections)
                    Semantics(
                      label: section,
                      button: true,
                      enabled: widget.available.contains(section),
                      selected: widget.selected == section,
                      onTap: widget.available.contains(section)
                          ? () => widget.onSelection(section)
                          : null,
                      child: ExcludeSemantics(
                        child: SizedBox(
                          height: rowHeight,
                          width: widget.width,
                          child: Center(
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: AnimatedScale(
                                key: ValueKey('contactIndex.$section'),
                                scale: widget.selected == section ? 1.15 : 1,
                                duration: reduceMotion
                                    ? Duration.zero
                                    : const Duration(
                                        milliseconds: 120,
                                      ),
                                child: Text(
                                  section,
                                  maxLines: 1,
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1,
                                    fontWeight: widget.selected == section
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    color: widget.available.contains(section)
                                        ? widget.activeColor
                                        : widget.inactiveColor,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
