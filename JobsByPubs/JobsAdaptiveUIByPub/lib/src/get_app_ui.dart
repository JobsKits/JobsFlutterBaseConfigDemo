part of 'app_ui.dart';

// 作用：为 GetX 应用壳选择平台样式，并沿用其路由和依赖管理。

extension GetMaterialAppUi on GetMaterialApp {
  /// Adapts the SDK shell while retaining GetX bindings and navigation.
  Widget get ui => useCupertinoUi
      ? _GetAppShell(
          key: key,
          buildSource: build,
          actions: actions,
        )
      : this;
}

extension GetCupertinoAppUi on GetCupertinoApp {
  /// Adapts the SDK shell while retaining GetX bindings and navigation.
  Widget get ui => useMaterialUi
      ? _GetAppShell(
          key: key,
          buildSource: build,
          actions: actions,
          highContrastTheme: highContrastTheme,
          highContrastDarkTheme: highContrastDarkTheme,
        )
      : this;
}

class _GetAppShell extends StatelessWidget {
  const _GetAppShell({
    super.key,
    required this.buildSource,
    this.actions,
    this.highContrastTheme,
    this.highContrastDarkTheme,
  });

  final WidgetBuilder buildSource;
  final Map<Type, Action<Intent>>? actions;
  final sdk_material.ThemeData? highContrastTheme;
  final sdk_material.ThemeData? highContrastDarkTheme;

  @override
  Widget build(BuildContext context) {
    final source = buildSource(context);
    if (source is! GetBuilder<GetMaterialController>) {
      return source;
    }
    // Let GetX own the root controller, lifecycle, route factory, and navigator
    // key. Change the SDK App it produces before that App is mounted.
    return GetBuilder<GetMaterialController>(
      key: source.key,
      init: source.init,
      global: source.global,
      id: source.id,
      tag: source.tag,
      autoRemove: source.autoRemove,
      assignId: source.assignId,
      filter: source.filter,
      initState: source.initState,
      dispose: source.dispose,
      didChangeDependencies: source.didChangeDependencies,
      didUpdateWidget: source.didUpdateWidget,
      // GetBuilder 负责创建应用壳并传入根控制器。这里转换的是它构建的
      // SDK Widget，继续使用 GetX 提供的主题、导航和生命周期回调。
      builder: (controller) => switch (source.builder(controller)) {
        final sdk_material.MaterialApp app => _FlutterCupertinoShell(
          app,
          actions: actions,
        ),
        final sdk_cupertino.CupertinoApp app => _FlutterMaterialShell(
          app,
          scaffoldMessengerKey: controller.scaffoldMessengerKey,
          theme: controller.theme,
          darkTheme: controller.darkTheme,
          themeMode: controller.themeMode,
          highContrastTheme: highContrastTheme,
          highContrastDarkTheme: highContrastDarkTheme,
          actions: actions,
        ),
        final app => app,
      },
    );
  }
}
