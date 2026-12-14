import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@表格等宽列/JobsExcel.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 JobsExcel 使用固定本地数据展示行列标题，配置首列宽度、各区样式和滚动约束。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@表格封装用法/JobsExcel_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsExcel',
    home: JobsExcelTeachingDemo(),
  ),
);

const demoDescription = '演示 JobsExcel 使用固定本地数据展示行列标题，配置首列宽度、各区样式和滚动约束。';

class JobsExcelTeachingDemo extends StatelessWidget {
  const JobsExcelTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    TableSectionStyle cellStyle(Color background, Color foreground) =>
        TableSectionStyle(
          bgColor: background, // 默认单元格背景。
          textColor: foreground, // 单元格文字前景。
          backgroundForTheme: null, // 可直接给单元格回调以解析生效主题。
          fontSize: 13, // 单元格设计字号。
          fontWeight: FontWeight.w500, // 单元格字重。
          padding: const EdgeInsets.all(8), // 单元格设计内边距。
        );
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsExcel'),
        description: demoDescription,
      ),
      body: Padding(
        padding: EdgeInsets.all(scale.width(12)),
        child: JobsExcel(
          key: const ValueKey('local-stats'), // 标识表格实例。
          horizontalTitles: const [
            'City',
            'Morning',
            'Noon',
            'Evening',
          ], // 顶栏表头，第一项是左上角。
          verticalTitles: const ['Osaka', 'Seoul', 'Paris'], // 每行首列的标题。
          rowsData: const [
            ['12°', '17°', '14°'],
            ['10°', '16°', '13°'],
            ['9°', '15°', '11°'],
          ], // 本地数据区，不重复行标题。
          columnWidths: const [
            null,
            90,
            null,
            null,
          ], // 含首列的逐列宽度，空值按策略计算。
          rowHeights: const [40], // 先指定表头高度，其余行交由布局计算。
          firstColumnMode: FirstColumnMode.fixedAndExclude, // 首列独立定宽、不参与其余列等分。
          firstColumnFixedWidth: 76, // 上述模式使用的首列宽度。
          columnModes: const [
            CellLayout.ellipsis,
            CellLayout.ellipsis,
            CellLayout.shrink,
            CellLayout.wrap,
          ], // 自动列宽或内容不足时的布局策略。
          wrapMaxLines: 2, // 单元格换行模式的最大行数。
          headerXStyle: cellStyle(
            colors.primaryContainer,
            colors.onPrimaryContainer,
          ), // 顶部表头样式。
          headerYStyle: cellStyle(
            colors.surfaceContainer,
            colors.onSurface,
          ), // 左侧表头样式。
          cellStyle: cellStyle(colors.surface, colors.onSurface), // 普通数据单元格样式。
          borderColor: colors.outlineVariant, // 网格线与外边框颜色。
          borderWidth: 1, // 网格线宽度。
          borderRadius: 8, // 表格外框圆角。
          placeholder: '—', // 数据缺项时显示的内容。
          minColWidth: 62, // 自动计算列宽的最小值。
          maxColWidth: 128, // 自动计算列宽的可选上限。
          expandToMaxWidth: true, // 列宽之和不足时尝试铺满可用宽度。
          fillColumn: null, // 指定吸收剩余宽度的数据列，留空时使用末列。
          respectFixedOnExpand: true, // 铺满时避免拉伸已固定的列。
          disableInternalVerticalScroll: false, // 是否禁用表格内部纵向滚动。
          disableInternalHorizontalScroll: false, // 是否禁用表格内部横向滚动。
          relayGestureToParentWhenAtEdge: true, // 滚动到边界后是否把同向拖动交给外层。
        ),
      ),
    );
  }
}
