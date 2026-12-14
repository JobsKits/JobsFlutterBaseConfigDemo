import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/extra_support.dart';
import 'package:lunar/lunar.dart';

// 作用：选择公历日期并查看对应农历、干支生肖、节日和下一节气。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@其他外源框架使用示例/Demo@农历与节气/农历与节气.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: extraLunarDescription,
    home: LunarCalendarLabDemo(),
  ),
);

const extraLunarDescription = '选择公历日期并查看对应农历、干支生肖、节日和下一节气。';

class LunarCalendarLabDemo extends StatefulWidget {
  const LunarCalendarLabDemo({super.key});
  @override
  State<LunarCalendarLabDemo> createState() => _State();
}

class _State extends State<LunarCalendarLabDemo> {
  DateTime date = DateTime.now();
  @override
  Widget build(BuildContext context) {
    final solar = Solar.fromDate(date), lunar = solar.getLunar();
    return ExtraFrame(
      title: '农历与节气',
      children: [
        LayoutBuilder(
          builder: (context, constraints) => Center(
            // A whole logical-pixel page width keeps month offsets exact
            // across the long PageView range.
            child: SizedBox(
              width: constraints.maxWidth.floorToDouble(),
              child: CalendarDatePicker(
                initialDate: date,
                firstDate: DateTime(1901),
                lastDate: DateTime(2099, 12, 31),
                onDateChanged: (v) => setState(() => date = v),
              ),
            ),
          ),
        ),
        Text('${extraTr(context, '公历')}：${solar.toYmd()}'),
        Text(
          '${extraTr(context, '农历')}：${lunar.getYearInChinese()} ${lunar.getMonthInChinese()} ${lunar.getDayInChinese()}',
        ),
        Text(
          '${extraTr(context, '干支生肖')}：${lunar.getYearInGanZhi()} ${lunar.getYearShengXiao()}',
        ),
        Text(
          '${extraTr(context, '节日节气')}：${[...lunar.getFestivals(), ...solar.getFestivals(), lunar.getJieQi()].where((s) => s.isNotEmpty).join(' · ')}',
        ),
        Text(
          '${extraTr(context, '下一节气')}：${lunar.getNextJieQi().getName()} ${lunar.getNextJieQi().getSolar().toYmdHms()}',
        ),
      ],
    );
  }
}
