import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:material_ui/material_ui.dart';
import 'demo_app.dart';
import 'demo_description.dart';
import 'demo_scale.dart';
import 'demo_strings.dart';

// 作用：为 Demo 提供平台导航栏和常用的风格、说明、主题操作。

/// Demo 导航统一提供说明与主题切换，业务操作排在它们左侧。
class JobsDemoAppBar extends AppBar {
  JobsDemoAppBar({
    super.key,
    super.leading,
    super.automaticallyImplyLeading,
    super.title,
    List<Widget>? actions,
    String? description,
    bool actionHost = false,
    super.automaticallyImplyActions,
    super.flexibleSpace,
    super.bottom,
    super.elevation,
    super.scrolledUnderElevation,
    super.notificationPredicate,
    super.shadowColor,
    super.surfaceTintColor,
    super.shape,
    super.backgroundColor,
    super.foregroundColor,
    super.iconTheme,
    super.actionsIconTheme,
    super.primary,
    super.centerTitle,
    super.excludeHeaderSemantics,
    super.titleSpacing,
    super.toolbarOpacity,
    super.bottomOpacity,
    super.toolbarHeight,
    super.leadingWidth,
    super.toolbarTextStyle,
    super.titleTextStyle,
    super.systemOverlayStyle,
    super.forceMaterialTransparency,
    super.useDefaultSemanticsOrder,
    super.clipBehavior,
    super.actionsPadding,
    super.animateColor,
  }) : super(
         actions: [
           JobsDemoActions(
             actions: actions ?? const [],
             description: description,
             actionHost: actionHost,
           ),
         ],
       );

  @override
  State<AppBar> createState() => _DemoBarState();
}

// 保持 AppBar 的公开参数和 preferredSize，切换时只替换导航栏内部。
class _DemoBarState extends State<AppBar> {
  @override
  Widget build(BuildContext context) {
    final bar = widget;
    if (JobsDemoScope.uiPlatformOf(context) == TargetPlatform.iOS &&
        bar.flexibleSpace == null &&
        bar.primary) {
      final scaffold = Scaffold.maybeOf(context);
      final hasDrawer = scaffold?.hasDrawer ?? false;
      return Material(
        color: bar.backgroundColor ?? Theme.of(context).colorScheme.surface,
        child: cupertino.CupertinoNavigationBar(
          // 嵌套演示可能同时存在多个导航栏，不能共享同一个 Hero。
          transitionBetweenRoutes: false,
          automaticallyImplyLeading: bar.automaticallyImplyLeading,
          leading:
              bar.leading ??
              (hasDrawer && bar.automaticallyImplyLeading
                  ? const DrawerButton()
                  : null),
          automaticallyImplyMiddle: false,
          middle: bar.title == null
              ? null
              : DefaultTextStyle.merge(
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.ellipsis,
                  child: bar.title!,
                ),
          trailing: bar.actions!.single,
          bottom: bar.bottom,
          backgroundColor: bar.backgroundColor,
          brightness: bar.systemOverlayStyle?.statusBarBrightness,
        ),
      );
    }
    return AppBar(
      leading: bar.leading,
      automaticallyImplyLeading: bar.automaticallyImplyLeading,
      title: bar.title,
      actions: bar.actions,
      automaticallyImplyActions: bar.automaticallyImplyActions,
      flexibleSpace: bar.flexibleSpace,
      bottom: bar.bottom,
      elevation: bar.elevation,
      scrolledUnderElevation: bar.scrolledUnderElevation,
      notificationPredicate: bar.notificationPredicate,
      shadowColor: bar.shadowColor,
      surfaceTintColor: bar.surfaceTintColor,
      shape: bar.shape,
      backgroundColor: bar.backgroundColor,
      foregroundColor: bar.foregroundColor,
      iconTheme: bar.iconTheme,
      actionsIconTheme: bar.actionsIconTheme,
      primary: bar.primary,
      centerTitle: bar.centerTitle,
      excludeHeaderSemantics: bar.excludeHeaderSemantics,
      titleSpacing: bar.titleSpacing,
      toolbarOpacity: bar.toolbarOpacity,
      bottomOpacity: bar.bottomOpacity,
      toolbarHeight: bar.toolbarHeight,
      leadingWidth: bar.leadingWidth,
      toolbarTextStyle: bar.toolbarTextStyle,
      titleTextStyle: bar.titleTextStyle,
      systemOverlayStyle: bar.systemOverlayStyle,
      forceMaterialTransparency: bar.forceMaterialTransparency,
      useDefaultSemanticsOrder: bar.useDefaultSemanticsOrder,
      clipBehavior: bar.clipBehavior,
      actionsPadding: bar.actionsPadding,
      animateColor: bar.animateColor,
    );
  }
}

/// 旧入口捕获壳已有导航时，内层Demo把动作交给该壳，避免两排右按钮。
class JobsDemoActionHost extends StatefulWidget {
  const JobsDemoActionHost({
    super.key,
    required this.child,
  });
  final Widget child;

  @override
  State<JobsDemoActionHost> createState() => _JobsDemoActionHostState();
}

class _JobsDemoActionHostState extends State<JobsDemoActionHost> {
  final registry = _ActionRegistry();

  @override
  void dispose() {
    registry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _ActionScope(
    registry: registry,
    child: widget.child,
  );
}

class _ActionRegistry extends ChangeNotifier {
  final entries = <Object, _DemoActionContent>{};
  bool disposed = false;
  _DemoActionContent? get active => entries.values.lastOrNull;

  void put(Object owner, _DemoActionContent? content) {
    if (disposed) return;
    entries.remove(owner);
    if (content != null) entries[owner] = content;
    notifyListeners();
  }

  @override
  void dispose() {
    disposed = true;
    entries.clear();
    super.dispose();
  }
}

typedef _DemoActionContent = ({
  List<Widget> actions,
  String? description,
});

class _ActionScope extends InheritedWidget {
  const _ActionScope({
    required this.registry,
    required super.child,
  });
  final _ActionRegistry registry;

  @override
  bool updateShouldNotify(_ActionScope oldWidget) =>
      registry != oldWidget.registry;
}

/// Cupertino导航也可直接复用，所有业务动作保留回调和禁用状态。
class JobsDemoActions extends StatefulWidget {
  const JobsDemoActions({
    super.key,
    this.actions = const [],
    this.description,
    this.actionHost = false,
  });
  final List<Widget> actions;
  final String? description;
  final bool actionHost;

  @override
  State<JobsDemoActions> createState() => _JobsDemoActionsState();
}

class _JobsDemoActionsState extends State<JobsDemoActions> {
  _ActionRegistry? registry;
  int revision = 0;
  bool opened = false;
  bool current = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = context
        .dependOnInheritedWidgetOfExactType<_ActionScope>()
        ?.registry;
    if (registry != next) {
      final previous = registry;
      if (previous != null) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => previous.put(
            this,
            null,
          ),
        );
      }
      registry = next;
    }
    current = ModalRoute.of(context)?.isCurrent ?? true;
    publish();
  }

  @override
  void didUpdateWidget(JobsDemoActions oldWidget) {
    super.didUpdateWidget(oldWidget);
    publish();
  }

  void publish() {
    final target = registry;
    if (target == null || widget.actionHost) return;
    final request = ++revision;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && request == revision && current) {
        // Popup覆盖同一路由时保留注册；新页面自行置顶，返回时旧页再接回。
        target.put(
          this,
          (
            actions: widget.actions,
            description: widget.description,
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    revision++;
    final target = registry;
    if (target != null && !widget.actionHost) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => target.put(
          this,
          null,
        ),
      );
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (registry != null && !widget.actionHost) return const SizedBox.shrink();
    if (widget.actionHost && registry != null) {
      return ListenableBuilder(
        listenable: registry!,
        builder: (context, _) {
          final active = registry!.active;
          return buttons(
            [
              ...widget.actions,
              ...?active?.actions,
            ],
            active?.description ?? widget.description,
          );
        },
      );
    }
    return buttons(
      widget.actions,
      widget.description,
    );
  }

  Widget buttons(List<Widget> original, String? description) {
    JobsDemoStrings.registerTranslations(_actionTranslations);
    final scale = JobsDemoScale.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final label = tr(
      context,
      dark ? '切换到白天' : '切换到黑夜',
    );
    final entries = menuEntries(original, scale);
    final help = description ?? JobsDemoDescription.maybeOf(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      // The main actions stay at the physical right edge in every locale.
      textDirection: TextDirection.ltr,
      children: [
        if (entries.isNotEmpty) actionMenu(entries, scale),
        const JobsDemoPlatformAction(),
        IconButton(
          key: const ValueKey('demo-description-action'),
          tooltip: tr(context, 'Demo 说明'),
          icon: Icon(
            Icons.help_outline,
            size: scale.radius(24),
          ),
          onPressed: () => Navigator.of(context).push<void>(
            MaterialPageRoute<void>(
              builder: (_) => _DemoDescriptionPage(
                description: help,
              ),
            ),
          ),
        ),
        IconButton(
          key: const ValueKey('demo-theme-action'),
          tooltip: label,
          onPressed: () => JobsDemoScope.maybeOf(
            context,
          )?.setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
          icon: Icon(
            dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            size: scale.radius(24),
          ),
        ),
      ],
    );
  }

  Widget actionMenu(
    List<PopupMenuEntry<VoidCallback>> entries,
    JobsDemoScale scale,
  ) {
    return PopupMenuButton<VoidCallback>(
      key: const ValueKey('demo-actions-menu'),
      tooltip: tr(context, '更多'),
      position: PopupMenuPosition.under,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(scale.radius(8)),
      ),
      icon: Icon(opened ? Icons.more_horiz : Icons.more_horiz_outlined),
      onOpened: () => setState(() => opened = true),
      onCanceled: () => setState(() => opened = false),
      onSelected: (action) {
        setState(() => opened = false);
        action();
      },
      itemBuilder: (_) => entries,
    );
  }

  List<PopupMenuEntry<VoidCallback>> menuEntries(
    List<Widget> actions,
    JobsDemoScale scale,
  ) {
    final entries = <PopupMenuEntry<VoidCallback>>[];
    for (final action in actions) {
      if (action is IconButton) {
        final label = action.tooltip ?? iconLabel(action.icon);
        entries.add(
          PopupMenuItem<VoidCallback>(
            key: action.key,
            enabled: action.onPressed != null,
            value: action.onPressed,
            child: Row(
              children: [
                action.icon,
                SizedBox(
                  width: scale.width(12),
                ),
                Flexible(
                  child: Text(label),
                ),
              ],
            ),
          ),
        );
      } else if (action is ButtonStyleButton) {
        entries.add(
          PopupMenuItem<VoidCallback>(
            key: action.key,
            enabled: action.onPressed != null,
            value: action.onPressed,
            child: action.child ?? Text(tr(context, '页面操作')),
          ),
        );
      } else if (action is PopupMenuButton) {
        for (final item in action.itemBuilder(context)) {
          if (item is PopupMenuItem) {
            void select() {
              item.onTap?.call();
              // 泛型菜单的回调保留原类型，不能降为(dynamic)函数后读取。
              final Function? callback = (action as dynamic).onSelected;
              if (item.value != null && callback != null) {
                Function.apply(
                  callback,
                  [item.value],
                );
              }
            }

            entries.add(
              PopupMenuItem<VoidCallback>(
                key: item.key,
                enabled: action.enabled && item.enabled,
                height: item.height,
                padding: item.padding,
                value: select,
                child: item is CheckedPopupMenuItem
                    ? Row(
                        children: [
                          Icon(item.checked ? Icons.check : null),
                          SizedBox(
                            width: scale.width(12),
                          ),
                          Flexible(
                            child: item.child!,
                          ),
                        ],
                      )
                    : item.child,
              ),
            );
          } else if (item is PopupMenuDivider) {
            entries.add(
              PopupMenuDivider(
                height: item.height,
              ),
            );
          }
        }
      } else if (action is! SizedBox) {
        // 自定义工具维持原Widget，不猜测或模拟其业务事件。
        entries.add(
          PopupMenuItem<VoidCallback>(
            enabled: false,
            child: action,
          ),
        );
      }
    }
    return entries;
  }

  String iconLabel(Widget widget) {
    if (widget is Icon) {
      if (widget.icon == Icons.language) return tr(context, '语言');
      if (widget.icon == Icons.brightness_6) return tr(context, '主题示例');
    }
    return tr(context, '页面操作');
  }
}

/// 自定义导航栏也可直接使用这个入口。
class JobsDemoPlatformAction extends StatelessWidget {
  const JobsDemoPlatformAction({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = JobsDemoScope.maybeOf(context);
    final platform = JobsDemoScope.uiPlatformOf(context);
    final ios = platform == TargetPlatform.iOS;
    return IconButton(
      key: const ValueKey('demo-platform-action'),
      tooltip:
          '${tr(context, '切换界面风格')} · ${tr(context, ios ? 'iOS风格' : 'Android风格')}',
      icon: Icon(
        ios ? Icons.phone_iphone : Icons.phone_android,
        size: JobsDemoScale.of(context).radius(24),
      ),
      onPressed: settings == null
          ? null
          : () async {
              final choice = await showJobsDemoPlatformSheet(
                context,
                selected: platform,
              );
              // 取消、系统返回或点击遮罩都没有选择结果。
              if (context.mounted && choice != null) {
                settings.setUiPlatform(choice);
              }
            },
    );
  }
}

/// 两种风格同组，取消单独成组。返回值交给调用方，弹层不持有设置。
Future<TargetPlatform?> showJobsDemoPlatformSheet(
  BuildContext context, {
  required TargetPlatform selected,
}) {
  final colors = Theme.of(context).colorScheme;
  return cupertino.showCupertinoModalPopup<TargetPlatform>(
    context: context,
    semanticsDismissible: true,
    builder: (sheetContext) {
      final scale = JobsDemoScale.of(sheetContext);
      Widget option(TargetPlatform platform, String label) {
        final checked = platform == selected;
        return cupertino.CupertinoActionSheetAction(
          onPressed: () => Navigator.of(sheetContext).pop(platform),
          child: Semantics(
            selected: checked,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(width: scale.width(28)),
                Flexible(
                  child: Text(tr(sheetContext, label)),
                ),
                SizedBox(
                  width: scale.width(28),
                  child: checked
                      ? Icon(
                          Icons.check,
                          size: scale.radius(20),
                          color: colors.primary,
                        )
                      : null,
                ),
              ],
            ),
          ),
        );
      }

      return cupertino.CupertinoTheme(
        data: cupertino.CupertinoTheme.of(sheetContext).copyWith(
          brightness: colors.brightness,
          primaryColor: colors.primary,
        ),
        child: cupertino.CupertinoActionSheet(
          actions: [
            option(TargetPlatform.android, 'Android风格'),
            option(TargetPlatform.iOS, 'iOS风格'),
          ],
          cancelButton: cupertino.CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(sheetContext).pop(),
            child: Text(tr(sheetContext, '取消')),
          ),
        ),
      );
    },
  );
}

class _DemoDescriptionPage extends StatelessWidget {
  const _DemoDescriptionPage({required this.description});

  final String? description;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      key: const ValueKey('demo-description-page'),
      appBar: AppBar(
        title: Text(tr(context, 'Demo 说明')),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(scale.width(20)),
          child: SelectionArea(
            child: Text(
              tr(
                context,
                description ?? '请返回演示页操作控件，观察交互和状态变化。',
              ),
              style: TextStyle(
                fontSize: scale.font(16),
                color: colors.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

const _actionTranslations = <String, List<String>>{
  'Demo 说明': [
    'Demo 说明',
    'Demo 說明',
    'དཔེ་སྟོན་གསལ་བཤད།',
    'About this demo',
    'デモの説明',
    'À propos de la démo',
    'Acerca de la demo',
    'Über diese Demo',
    'О демонстрации',
    '데모 설명',
  ],
  '请返回演示页操作控件，观察交互和状态变化。': [
    '请返回演示页操作控件，观察交互和状态变化。',
    '請返回示範頁操作控制項，觀察互動和狀態變化。',
    'དཔེ་སྟོན་ལ་ལོག་ནས་བེད་སྤྱོད་དང་གནས་སྟངས་ཀྱི་འགྱུར་བ་ལ་ལྟོས།',
    'Return to the demo to try its controls and observe state changes.',
    'デモに戻り、操作と状態の変化を確認してください。',
    'Revenez à la démo pour essayer ses commandes et observer les changements d’état.',
    'Vuelve a la demo para probar los controles y observar cambios de estado.',
    'Kehre zur Demo zurück und beobachte, wie sich der Zustand beim Bedienen ändert.',
    'Вернитесь к демонстрации, чтобы попробовать элементы управления и увидеть изменения состояния.',
    '데모로 돌아가 조작하고 상태 변화를 확인하세요.',
  ],
  '切换到白天': [
    '切换到白天',
    '切換到白天',
    'ཉིན་མོའི་རྣམ་པར་བརྗེ་བ།',
    'Switch to light',
    'ライトに切り替え',
    'Passer au thème clair',
    'Cambiar a claro',
    'Zum hellen Design',
    'Светлая тема',
    '밝은 테마로 전환',
  ],
  '切换到黑夜': [
    '切换到黑夜',
    '切換到黑夜',
    'མཚན་མོའི་རྣམ་པར་བརྗེ་བ།',
    'Switch to dark',
    'ダークに切り替え',
    'Passer au thème sombre',
    'Cambiar a oscuro',
    'Zum dunklen Design',
    'Тёмная тема',
    '어두운 테마로 전환',
  ],
  '页面操作': [
    '页面操作',
    '頁面操作',
    'ཤོག་ངོས་ཀྱི་བྱ་བ།',
    'Page action',
    'ページ操作',
    'Action de la page',
    'Acción de página',
    'Seitenaktion',
    'Действие страницы',
    '페이지 작업',
  ],
  '主题示例': [
    '主题示例',
    '主題範例',
    'བརྗོད་བྱའི་དཔེ།',
    'Theme example',
    'テーマの例',
    'Exemple de thème',
    'Ejemplo de tema',
    'Designbeispiel',
    'Пример темы',
    '테마 예제',
  ],
};
