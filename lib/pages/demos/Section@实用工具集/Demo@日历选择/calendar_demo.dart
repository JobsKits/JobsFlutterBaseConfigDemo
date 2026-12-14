import 'package:material_ui/material_ui.dart';
import '../../../demo_hub/extra_support.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换月份并试用单选、多选与日期范围，查看选中结果并可回到今天。
// 独立运行：flutter run -t "lib/pages/demos/Section@实用工具集/Demo@日历选择/calendar_demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: CalendarDemo(),
  ),
);

const calendarDescription = '切换月份并试用单选、多选与日期范围，查看选中结果并可回到今天。';

class CalendarDemo extends StatefulWidget {
  const CalendarDemo({super.key});

  @override
  State<CalendarDemo> createState() => _CalendarDemoState();
}

class _CalendarDemoState extends State<CalendarDemo> {
  late DateTime _month;
  final _selected = <DateTime>{};
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  String _mode = '1';
  final _painted = <DateTime>{};
  DateTime? _paintStart;
  static const holidays = <String, String>{
    '1/1': '新年',
    '4/5': '清明节',
    '5/1': '劳动节',
    '6/4': '端午节',
    '10/1': '国庆节',
    '9/13': '中秋节',
    '12/25': '圣诞节',
    '11/30': '博尼法西奥日',
    '6/12': '独立日',
    '4/9': '勇士日',
    '11/1': '万灵节',
    '12/30': '黎刹日',
  };
  void _paintDay(int index, int leading, int days) {
    final number = index - leading + 1;
    if (number < 1 || number > days) return;
    final day = DateTime(
      _month.year,
      _month.month,
      number,
    );
    if (!_painted.add(day)) return;
    _paintStart ??= day;
    if (_mode == 'range') {
      setState(() {
        _rangeStart = day.isBefore(_paintStart!) ? day : _paintStart;
        _rangeEnd = day.isBefore(_paintStart!) ? _paintStart : day;
      });
    } else {
      _select(day);
    }
  }

  @override
  void initState() {
    super.initState();
    final today = DateTime.now();
    _month = DateTime(today.year, today.month);
    _selected.add(DateUtils.dateOnly(today));
  }

  String _date(DateTime value) =>
      '${value.year}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';

  void _select(DateTime day) => setState(() {
    if (_mode == 'range') {
      if (_rangeStart == null || _rangeEnd != null) {
        _rangeStart = day;
        _rangeEnd = null;
      } else if (day.isBefore(_rangeStart!)) {
        _rangeEnd = _rangeStart;
        _rangeStart = day;
      } else {
        _rangeEnd = day;
      }
    } else if (_mode == 'many') {
      if (!_selected.remove(day)) _selected.add(day);
    } else {
      _selected
        ..clear()
        ..add(day);
    }
  });

  bool _isSelected(DateTime day) {
    if (_mode != 'range') return _selected.contains(day);
    if (_rangeStart == null) return false;
    return !day.isBefore(_rangeStart!) &&
        !day.isAfter(_rangeEnd ?? _rangeStart!);
  }

  void _changeMonth(int amount) => setState(() {
    _month = DateTime(
      _month.year,
      _month.month + amount,
    );
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    final material = MaterialLocalizations.of(context);
    final today = DateUtils.dateOnly(DateTime.now());
    final leadingDays = (_month.weekday - material.firstDayOfWeekIndex) % 7;
    final days = DateUtils.getDaysInMonth(_month.year, _month.month);
    final cellCount = ((leadingDays + days) / 7).ceil() * 7;
    final selected = _selected.toList()..sort();
    final summary = _mode == 'range'
        ? [_rangeStart, _rangeEnd].whereType<DateTime>().map(_date).join(' → ')
        : selected.map(_date).join(' · ');
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: calendarDescription,
        title: Text(tr(context, '日历')),
      ),
      body: ListView(
        padding: EdgeInsets.all(demoScale.radius(20)),
        children: [
          Wrap(
            spacing: demoScale.width(8),
            runSpacing: demoScale.height(8),
            children: [
              ChoiceChip(
                label: const Text('1'),
                selected: _mode == '1',
                onSelected: (_) => setState(() {
                  _mode = '1';
                  if (_selected.length > 1) {
                    final first = _selected.reduce(
                      (a, b) => a.isBefore(b) ? a : b,
                    );
                    _selected
                      ..clear()
                      ..add(first);
                  }
                }),
              ),
              ChoiceChip(
                label: Text(tr(context, '多选')),
                selected: _mode == 'many',
                onSelected: (_) => setState(() => _mode = 'many'),
              ),
              ChoiceChip(
                label: Text(tr(context, '日期范围')),
                selected: _mode == 'range',
                onSelected: (_) => setState(() => _mode = 'range'),
              ),
              TextButton(
                onPressed: () => setState(() {
                  _month = DateTime(today.year, today.month);
                  _selected
                    ..clear()
                    ..add(today);
                  _rangeStart = today;
                  _rangeEnd = null;
                }),
                child: Text(tr(context, '今天')),
              ),
            ],
          ),
          SizedBox(
            height: demoScale.height(16),
          ),
          Row(
            children: [
              IconButton(
                onPressed: _month.year > 2000 || _month.month > 1
                    ? () => _changeMonth(-1)
                    : null,
                tooltip: tr(context, '上一月'),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  material.formatMonthYear(_month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                onPressed: _month.year < 2100 || _month.month < 12
                    ? () => _changeMonth(1)
                    : null,
                tooltip: tr(context, '下一月'),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          SizedBox(
            height: demoScale.height(16),
          ),
          Row(
            children: List.generate(
              7,
              (index) => Expanded(
                child: Text(
                  material.narrowWeekdays[(index +
                          material.firstDayOfWeekIndex) %
                      7],
                  textAlign: TextAlign.center,
                  style: AppTextStyles.colored(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            height: demoScale.height(8),
          ),
          LayoutBuilder(
            // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
            builder: (context, constraints) {
              const columns = 7;
              final gridWidth = constraints.maxWidth;
              final rowHeight = (gridWidth / columns).clamp(
                demoScale.height(44),
                demoScale.height(64),
              );
              final rowSpacing = demoScale.height(4);
              final columnSpacing = demoScale.width(4).clamp(
                0.0,
                gridWidth / (columns - 1),
              );
              final rowStride = rowHeight + rowSpacing;
              final columnStride = (gridWidth + columnSpacing) / columns;
              final isRtl = Directionality.of(context) == TextDirection.rtl;

              void paintDay(Offset offset) {
                if (offset.dx < 0 || offset.dx >= gridWidth || offset.dy < 0) {
                  return;
                }
                final row = (offset.dy / rowStride).floor();
                final visualColumn = (offset.dx / columnStride).floor();
                final column = isRtl ? columns - 1 - visualColumn : visualColumn;
                _paintDay(row * columns + column, leadingDays, days);
              }

              return GestureDetector(
                onPanStart: (event) {
                  _painted.clear();
                  _paintStart = null;
                  paintDay(event.localPosition);
                },
                onPanUpdate: (event) => paintDay(event.localPosition),
                onPanEnd: (_) {
                  _painted.clear();
                  _paintStart = null;
                },
                // 网格在滚动中按需构建可见格子。布局由 gridDelegate 控制，内容由 itemBuilder 提供。
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: EdgeInsets.zero,
                  itemCount: cellCount,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: rowSpacing,
                    crossAxisSpacing: columnSpacing,
                    mainAxisExtent: rowHeight,
                  ),
                  itemBuilder: (context, index) {
                    final number = index - leadingDays + 1;
                    if (number < 1 || number > days) {
                      return const SizedBox.shrink();
                    }
                    final day = DateTime(
                      _month.year,
                      _month.month,
                      number,
                    );
                    final selected = _isSelected(day);
                    final holiday = holidays['${day.month}/${day.day}'];
                    return Semantics(
                      selected: selected,
                      button: true,
                      label: material.formatFullDate(day),
                      child: Material(
                        color: selected
                            ? (holiday == null ? colors.primary : colors.tertiary)
                            : colors.surfaceContainerLow,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            demoScale.radius(12),
                          ),
                          side: day == today
                              ? BorderSide(
                                  color: colors.primary,
                                  width: demoScale.width(2),
                                )
                              : BorderSide.none,
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          key: ValueKey('calendar-day-${_date(day)}'),
                          onTap: () => _select(day),
                          child: Center(
                            child: FittedBox(
                              child: Padding(
                                padding: EdgeInsets.all(demoScale.radius(4)),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '$number',
                                      style: AppTextStyles.colored(
                                        color: selected
                                            ? colors.onPrimary
                                            : colors.onSurface,
                                      ),
                                    ),
                                    if (holiday != null) ...[
                                      Text(
                                        extraTr(context, holiday),
                                        style: AppTextStyles.text(
                                          fontSize: demoScale.font(10),
                                          color: selected
                                              ? colors.onPrimary
                                              : colors.tertiary,
                                        ),
                                      ),
                                      Container(
                                        width: demoScale.width(4),
                                        height: demoScale.height(4),
                                        decoration: DemoDecorations.circle(
                                          color: selected
                                              ? colors.onPrimary
                                              : colors.tertiary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
          SizedBox(
            height: demoScale.height(24),
          ),
          Text(
            tr(context, '已选择'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          SizedBox(
            height: demoScale.height(8),
          ),
          if (summary.isEmpty)
            JobsEmptyState(
              title: '无数据',
              onReload: () => setState(() {
                _selected.add(today);
                _rangeStart = today;
              }),
            )
          else
            SelectableText(summary),
          SizedBox(
            height: demoScale.height(12),
          ),
          OutlinedButton(
            onPressed: () => setState(() {
              _selected.clear();
              _rangeStart = null;
              _rangeEnd = null;
            }),
            child: Text(tr(context, '清空')),
          ),
        ],
      ),
    );
  }
}
