import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：按固定列数排列本地数字格。用网格代理调整列数、行距、列距和宽高比，观察列表如何在狭小页面内滚动。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@GridView网格滚动列表/grid_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'GridView',
    home: GridViewTeachingDemo(),
  ),
);

const gridViewDescription = '按固定列数排列本地数字格。用网格代理调整列数、行距、列距和宽高比，观察列表如何在狭小页面内滚动。';

class GridViewTeachingDemo extends StatelessWidget {
  const GridViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('GridView'),
        description: gridViewDescription,
      ),
      body: SafeArea(
        child: GridView(
          key: const ValueKey('grid-view-example'), // 组件身份。
          scrollDirection: Axis.vertical, // 网格沿纵向滚动。
          reverse: false, // 不反转滚动方向。
          controller: null, // 可外接滚动控制器。
          primary: false, // 不占用父级主滚动控制器。
          physics: const ClampingScrollPhysics(), // 滚动到边缘后停止。
          shrinkWrap: false, // 视口沿滚动方向填满可用空间。
          padding: EdgeInsets.all(scale.radius(16)), // 网格外缘到子项的留白。
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            // 决定网格的尺寸及间距。
            crossAxisCount: 3,
            mainAxisSpacing: scale.height(10),
            crossAxisSpacing: scale.width(10),
            childAspectRatio: 1.3,
          ),
          addAutomaticKeepAlives: true, // 允许子项按需在移出视口时保活。
          addRepaintBoundaries: true, // 每个格子独立进行重绘。
          addSemanticIndexes: true, // 为读屏保留项目序号。
          // cacheExtent 已弃用，应通过 scrollCacheExtent 指定缓存区。
          scrollCacheExtent: ScrollCacheExtent.pixels(
            scale.height(100),
          ), // 视口外向前或向后预建区域。
          semanticChildCount: 24, // 供无障碍滚动播报使用的可读项数量。
          dragStartBehavior: DragStartBehavior.start, // 确认拖动后开始计算位移。
          clipBehavior: Clip.hardEdge, // 裁剪越过网格视口的绘制。
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.manual, // 不主动收起键盘。
          restorationId: null, // 可指定系统滚动位置恢复 ID。
          hitTestBehavior: HitTestBehavior.opaque, // 网格空白区域也接收手势。
          children: [
            // 使用本地数字填充网格。
            for (var index = 1; index <= 24; index++)
              ColoredBox(
                color: colors.primaryContainer,
                child: Center(
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: AppTextStyles.text(
                      fontSize: scale.font(18),
                      color: colors.onPrimaryContainer,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
