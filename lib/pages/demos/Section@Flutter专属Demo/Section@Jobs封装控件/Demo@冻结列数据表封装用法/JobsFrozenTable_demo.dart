import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：演示 JobsFrozenTable 冻结首列、横向查看其余列，并通过单元格选择回调得到行列坐标。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@冻结列数据表封装用法/JobsFrozenTable_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsFrozenTable',
    home: JobsFrozenTableTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsFrozenTable 冻结首列、横向查看其余列，并通过单元格选择回调得到行列坐标。';

class JobsFrozenTableTeachingDemo extends StatefulWidget {
  const JobsFrozenTableTeachingDemo({super.key});

  @override
  State<JobsFrozenTableTeachingDemo> createState() =>
      _JobsFrozenTableTeachingDemoState();
}

class _JobsFrozenTableTeachingDemoState
    extends State<JobsFrozenTableTeachingDemo> {
  String _selection = '—';

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsFrozenTable'),
        description: demoDescription,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(scale.width(12)),
            child: Text(
              _selection,
              style: AppTextStyles.sized(
                fontSize: scale.font(16),
              ),
            ),
          ),
          Expanded(
            child: JobsFrozenTable(
              key: const ValueKey('weather-table'), // 标识表格实例。
              headers: const [
                'City',
                'Morning',
                'Noon',
                'Evening',
                'Night',
              ], // 列头，顺序决定行数据的索引。
              rows: const [
                ['Osaka', '12°', '17°', '14°', '10°'],
                ['Seoul', '10°', '16°', '13°', '8°'],
                ['Paris', '9°', '15°', '11°', '7°'],
              ], // 本地数据行，每行与列头逐项对应。
              frozenColumns: 1, // 横向滚动时留在前方的列数。
              textMode: 0, // 0 省略，1 换行，2 缩小，3 横向滚动文字。
              onCellSelected: (row, column) => setState(
                () => _selection = 'R${row + 1} · C${column + 1}',
              ), // 点击数据单元格后返回从零开始的坐标。
            ),
          ),
        ],
      ),
    );
  }
}
