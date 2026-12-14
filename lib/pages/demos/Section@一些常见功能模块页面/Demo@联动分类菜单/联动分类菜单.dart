import 'dart:async';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import '../../../demo_hub/ui_parity_strings.dart';
import '../../../demo_hub/ui_parity_support.dart';

// 作用：选择菜单分类并观察内容联动，比较固定菜单宽、固定内容宽和比例宽度三种布局。
// 独立运行：flutter run -t "lib/pages/demos/Section@一些常见功能模块页面/Demo@联动分类菜单/联动分类菜单.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: LinkedMenuDemo(),
    title: '联动分类菜单',
  ),
);

const demoDescription = '选择菜单分类并观察内容联动，比较固定菜单宽、固定内容宽和比例宽度三种布局。';

class LinkedMenuDemo extends StatefulWidget {
  const LinkedMenuDemo({super.key});
  @override
  State<LinkedMenuDemo> createState() => _LinkedMenuState();
}

class _LinkedMenuState extends State<LinkedMenuDemo> {
  final scroll = ScrollController(), menuScroll = ScrollController();
  final sections = List.generate(
        8,
        (_) => GlobalKey(),
      ),
      menuKeys = List.generate(
        8,
        (_) => GlobalKey(),
      );
  final viewport = GlobalKey();
  int selected = 0, widthMode = 0;
  bool jumping = false, allGroups = true;
  String? callback;
  List<String> groups = List.generate(
    8,
    (i) => 'Flutter ${i + 1}',
  );
  @override
  void initState() {
    super.initState();
    scroll.addListener(observe);
    reload();
  }

  Future<void> reload() async {
    final value = await UiDemoStore.read('linked-menu', groups);
    if (mounted && value is List)
      setState(() {
        groups = value.take(8).cast<String>().toList();
        selected = selected.clamp(
          0,
          math.max(
            0,
            groups.length - 1,
          ),
        );
      });
  }

  void observe() {
    if (jumping || !allGroups) return;
    final root = viewport.currentContext?.findRenderObject() as RenderBox?;
    final threshold = (root?.localToGlobal(Offset.zero).dy ?? 0) + 8;
    var next = selected;
    for (var i = 0; i < groups.length; i++) {
      final box = sections[i].currentContext?.findRenderObject() as RenderBox?;
      if (box != null &&
          box.attached &&
          box.localToGlobal(Offset.zero).dy <= threshold)
        next = i;
    }
    if (next != selected) {
      setState(() => selected = next);
      final context = menuKeys[next].currentContext;
      if (context != null)
        unawaited(
          Scrollable.ensureVisible(
            context,
            duration: const Duration(
              milliseconds: 180,
            ),
            alignment: .5,
          ),
        );
    }
  }

  Future<void> jump(int i) async {
    setState(() {
      selected = i;
      callback = null;
    });
    unawaited(
      UiDemoStore.write(
        'linked-selection',
        {
          'index': i,
        },
      ),
    );
    if (!allGroups) return;
    jumping = true;
    final target = sections[i].currentContext;
    if (target != null)
      await Scrollable.ensureVisible(
        target,
        duration: const Duration(
          milliseconds: 300,
        ),
        alignment: 0,
      );
    jumping = false;
  }

  Widget section(int index) => Column(
    key: allGroups ? sections[index] : ValueKey('selected-$index'),
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Padding(
        padding: EdgeInsets.all(16.dr),
        child: Text(
          groups[index],
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      for (var row = 0; row < 5; row++)
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.surfaceContainerHigh,
          child: ListTile(
            contentPadding: EdgeInsets.symmetric(
              horizontal: 10.dw,
            ),
            horizontalTitleGap: 8.dw,
            minLeadingWidth: 18.dw,
            leading: Icon(
              Icons.mail_outline,
              size: 18.dr,
            ),
            iconColor: Theme.of(context).colorScheme.primary,
            title: Text(
              'Dart ${index + 1}.${row + 1}',
              softWrap: true,
            ),
            subtitle: Text(
              uiTr(context, '条目'),
              softWrap: true,
            ),
            onTap: () => uiNotice(context, '已选择'),
          ),
        ),
    ],
  );

  Widget menuTile({
    required Key key,
    required String title,
    required double height,
    required VoidCallback onTap,
    bool active = false,
    IconData? icon,
  }) {
    final scale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return ListTile(
      key: key,
      minTileHeight: scale.height(height),
      minVerticalPadding: scale.height(8),
      contentPadding: EdgeInsets.symmetric(
        horizontal: scale.width(6),
      ),
      selected: active,
      textColor: colors.onSurface,
      selectedColor: colors.onPrimary,
      selectedTileColor: colors.primary,
      titleTextStyle: theme.textTheme.bodyMedium,
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null)
            Icon(
              icon,
              size: scale.radius(18),
              color: colors.primary,
            ),
          Text(
            title,
            textAlign: TextAlign.center,
            softWrap: true,
          ),
        ],
      ),
      onTap: onTap,
    );
  }

  @override
  void dispose() {
    scroll.dispose();
    menuScroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: demoDescription,
      title: Text(uiTr(context, '联动分类菜单')),
    ),
    body: groups.isEmpty
        ? uiEmpty(context, reload)
        : Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Padding(
                  padding: EdgeInsets.all(JobsDemoScale.of(context).radius(8)),
                  child: Wrap(
                    spacing: JobsDemoScale.of(context).width(6),
                    children: [
                      for (var index = 0; index < 3; index++)
                        ChoiceChip(
                          label: Text(
                            uiTr(
                              context,
                              ['菜单固定宽', '内容固定宽', '比例宽度'][index],
                            ),
                          ),
                          selected: widthMode == index,
                          onSelected: (_) => setState(() => widthMode = index),
                        ),
                    ],
                  ),
                ),
              ),
              SwitchListTile(
                title: Text(uiTr(context, '全部分组')),
                value: allGroups,
                onChanged: (value) => setState(() => allGroups = value),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: JobsDemoScale.of(context).width(16),
                  vertical: JobsDemoScale.of(context).height(4),
                ),
                child: Text(
                  callback == null
                      ? '${uiTr(context, '当前菜单')}: ${groups[selected]}'
                      : uiTr(
                          context,
                          callback!,
                        ),
                ),
              ),
              Expanded(
                // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final scale = JobsDemoScale.of(context);
                    final left = switch (widthMode) {
                      0 => scale.width(96),
                      1 => math.max(
                        scale.width(72),
                        constraints.maxWidth - scale.width(260),
                      ),
                      _ => constraints.maxWidth * .26,
                    };
                    final maxMenuWidth = math.max(
                      0.0,
                      constraints.maxWidth - scale.width(100),
                    );
                    return Row(
                      children: [
                        SizedBox(
                          width: left.clamp(
                            math.min(scale.width(64), maxMenuWidth),
                            maxMenuWidth,
                          ),
                          child: Material(
                            color: Theme.of(context)
                                .colorScheme
                                .surfaceContainerLow,
                            child: ListView(
                              controller: menuScroll,
                              children: [
                                for (
                                  var index = 0;
                                  index < groups.length;
                                  index++
                                )
                                  menuTile(
                                    key: menuKeys[index],
                                    height: index == 4 ? 96 : 78,
                                    active: index == selected,
                                    title: groups[index],
                                    onTap: () => jump(index),
                                  ),
                                menuTile(
                                  key: const ValueKey('menu-no-content'),
                                  height: 56,
                                  icon: Icons.link,
                                  title: uiTr(context, '无内容菜单'),
                                  onTap: () =>
                                      setState(() => callback = '无内容菜单已点击'),
                                ),
                              ],
                            ),
                          ),
                        ),
                        Expanded(
                          key: viewport,
                          child: JobsAdaptiveRefresh(
                            historyKey: 'demo.linked-categories',
                            onRefresh: reload,
                            child: SingleChildScrollView(
                              controller: scroll,
                              physics: const AlwaysScrollableScrollPhysics(),
                              child: allGroups
                                  ? Column(
                                      children: [
                                        for (
                                          var index = 0;
                                          index < groups.length;
                                          index++
                                        )
                                          section(index),
                                      ],
                                    )
                                  : AnimatedSwitcher(
                                      duration: const Duration(
                                        milliseconds: 220,
                                      ),
                                      child: section(selected),
                                    ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
  );
}
