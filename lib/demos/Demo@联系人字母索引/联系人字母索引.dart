// 独立运行：flutter run -t "lib/demos/Demo@联系人字母索引/联系人字母索引.dart"

import 'package:jobs_contact_index/jobs_contact_index.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../../demo_hub/ui_parity_strings.dart';

const demoDescription = '拖动字母定位联系人，当前索引随列表滚动并略微放大。';

void main() =>
    runApp(const JobsDemoApp(title: '联系人字母索引', home: ContactIndexDemo()));

class ContactIndexDemo extends StatefulWidget {
  const ContactIndexDemo({super.key, this.onContactTap});

  /// Receives the same contact when the avatar or any part of the row is tapped.
  final ValueChanged<String>? onContactTap;

  @override
  State<ContactIndexDemo> createState() => _ContactIndexDemoState();
}

class _ContactIndexDemoState extends State<ContactIndexDemo> {
  static const _contacts = {
    'A': ['Ada', 'Amir', 'Anya'],
    'C': ['Camille', '陈小雨', 'Clara'],
    'G': ['Gabriel', 'Grace', 'Guo'],
    'J': ['James', 'Jun', 'Jobs'],
    'L': ['Lena', 'Li', 'Luca'],
    'M': ['Maya', 'Mei', 'Mika'],
    'S': ['Sara', 'Sora', 'Sven'],
    'Z': ['Zhang', 'Zoe', 'Zuri'],
    '#': ['👩🏽‍💻 Mia', '007', '7号联系人'],
  };
  static const _headingHeight = 32.0;
  static const _rowHeight = 52.0;
  static const _sectionHeight = _headingHeight + _rowHeight * 3;

  final _controller = ScrollController();
  String _selected = _contacts.keys.first;
  String? _tracking;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_syncSelection);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _syncSelection() {
    final index = ((_controller.offset + 1) / _sectionHeight).floor().clamp(
      0,
      _contacts.length - 1,
    );
    final section = _contacts.keys.elementAt(index);
    if (section != _selected) setState(() => _selected = section);
  }

  void _jumpTo(String section) {
    final index = _contacts.keys.toList().indexOf(section);
    if (index < 0 || !_controller.hasClients) return;
    _controller.jumpTo(
      (index * _sectionHeight).clamp(0, _controller.position.maxScrollExtent),
    );
  }

  void _selectContact(BuildContext context, String name) {
    ScaffoldMessenger.of(context)
      ..removeCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(name), duration: const Duration(seconds: 2)),
      );
    widget.onContactTap?.call(name);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return ScaffoldMessenger(
      child: Scaffold(
        appBar: JobsDemoAppBar(
          title: Text(uiTr(context, '联系人字母索引')),
          description: demoDescription,
        ),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 8),
            child: LayoutBuilder(
              builder: (context, constraints) => Stack(
                children: [
                  ListView(
                    controller: _controller,
                    padding: EdgeInsetsDirectional.only(
                      start: 16,
                      end: 42,
                      bottom: (constraints.maxHeight - _sectionHeight).clamp(
                        0,
                        double.infinity,
                      ),
                    ),
                    children: [
                      for (final group in _contacts.entries) ...[
                        SizedBox(
                          height: _headingHeight,
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(
                              group.key,
                              style: TextStyle(color: colors.primary),
                            ),
                          ),
                        ),
                        for (final name in group.value)
                          SizedBox(
                            height: _rowHeight,
                            child: ListTile(
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              leading: ExcludeSemantics(
                                child: CircleAvatar(
                                  backgroundColor: jobsContactAvatarBackground(
                                    name,
                                  ),
                                  foregroundColor: Colors.white,
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: FittedBox(
                                      fit: BoxFit.scaleDown,
                                      child: Text(jobsContactAvatarGlyph(name)),
                                    ),
                                  ),
                                ),
                              ),
                              title: Text(
                                name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onTap: () => _selectContact(context, name),
                            ),
                          ),
                      ],
                    ],
                  ),
                  if (_tracking case final letter?)
                    PositionedDirectional(
                      end: 50,
                      top: (constraints.maxHeight - 52) / 2,
                      child: IgnorePointer(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: colors.primaryContainer,
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: SizedBox.square(
                            dimension: 52,
                            child: Center(
                              child: Text(
                                letter,
                                style: TextStyle(
                                  color: colors.onPrimaryContainer,
                                  fontSize: 25,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  PositionedDirectional(
                    end: 0,
                    top: 0,
                    bottom: 8,
                    child: JobsContactIndex(
                      sections: JobsContactIndex.alphabet,
                      available: _contacts.keys.toSet(),
                      selected: _selected,
                      activeColor: colors.primary,
                      inactiveColor: colors.onSurfaceVariant,
                      onSelection: _jumpTo,
                      onDragSelection: (section) =>
                          setState(() => _tracking = section),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
