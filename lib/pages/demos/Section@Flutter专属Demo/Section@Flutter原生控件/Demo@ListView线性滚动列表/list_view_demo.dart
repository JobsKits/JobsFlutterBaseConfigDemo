import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：滚动十二个本地数字项，观察间距、固定行高、可见范围和缓存。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@ListView线性滚动列表/list_view_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'ListView',
    home: ListViewTeachingDemo(),
  ),
);

const listViewDescription =
    '滚动十二个本地数字项，观察间距、固定行高、可见范围和缓存。构造器适合一次给出少量已知子项，长列表可改用 builder。';

class ListViewTeachingDemo extends StatelessWidget {
  const ListViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('ListView'),
        description: listViewDescription,
      ),
      body: SafeArea(
        child: ListView(
          key: const ValueKey('list-view-example'), // 组件身份。
          scrollDirection: Axis.vertical, // 纵向滚动。
          reverse: false, // 从正常起点开始布局。
          controller: null, // 可外接控制器读取或修改滚动位置。
          primary: false, // 不占用父级的主滚动控制器。
          physics: const ClampingScrollPhysics(), // 边界处停止。
          shrinkWrap: false, // 视口在滚动方向占满父级空间。
          padding: EdgeInsets.all(scale.radius(16)), // 列表内边距。
          itemExtent: scale.height(62), // 为每一行指定固定主轴长度。
          itemExtentBuilder: null, // 可为每个索引返回不同长度，与 itemExtent 二选一。
          prototypeItem: null, // 可测量样板项的长度，与前两项互斥。
          addAutomaticKeepAlives: true, // 允许子项按需保活。
          addRepaintBoundaries: true, // 将每项绘制隔离到自己的边界。
          addSemanticIndexes: true, // 为可读项添加无障碍索引。
          // cacheExtent 已弃用，应通过 scrollCacheExtent 指定缓存区。
          scrollCacheExtent: ScrollCacheExtent.pixels(
            scale.height(120),
          ), // 视口外预建的范围。
          semanticChildCount: 12, // 读屏播报的子项数量。
          dragStartBehavior: DragStartBehavior.start, // 确认拖动后开始计算位移。
          keyboardDismissBehavior:
              ScrollViewKeyboardDismissBehavior.onDrag, // 拖动时收起键盘。
          restorationId: null, // 可指定用于恢复滚动位置的系统 ID。
          clipBehavior: Clip.hardEdge, // 裁剪视口外内容。
          hitTestBehavior: HitTestBehavior.opaque, // 空白区域仍能接收滚动手势。
          children: [
            // 全部来自本页的本地子项。
            for (var index = 1; index <= 12; index++)
              Center(
                child: Text(
                  index.toString().padLeft(2, '0'),
                  style: AppTextStyles.text(
                    fontSize: scale.font(24),
                    color: colors.onSurface,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
