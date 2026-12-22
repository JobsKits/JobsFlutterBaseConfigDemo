import 'package:material_ui/material_ui.dart';
import 'package:get/get.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

// 作用：为旧示例提供控制器生命周期和目录宿主兼容支持。

/// 为旧 GetView 提供与页面等长的 Controller 生命周期，不清空其它 Demo 的注册。
class LegacyControllerScope<T extends GetxController> extends StatefulWidget {
  const LegacyControllerScope({
    super.key,
    required this.create,
    required this.builder,
  });
  final T Function() create;
  final WidgetBuilder builder;
  @override
  State<LegacyControllerScope<T>> createState() =>
      _LegacyControllerScopeState<T>();
}

class _LegacyControllerScopeState<T extends GetxController>
    extends State<LegacyControllerScope<T>> {
  T? owned;
  @override
  void initState() {
    super.initState();
    if (!Get.isRegistered<T>()) owned = Get.put<T>(widget.create());
  }

  @override
  void dispose() {
    if (owned != null &&
        Get.isRegistered<T>() &&
        identical(
          Get.find<T>(),
          owned,
        )) {
      Get.delete<T>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}

/// 仅用于需要 Get 导航的独立入口；宿主直接构建页面，不嵌套第二个 App。
class LegacyGetDemoApp extends StatefulWidget {
  const LegacyGetDemoApp({
    super.key,
    required this.title,
    required this.builder,
    this.description,
  });
  final String title;
  final WidgetBuilder builder;
  final String? description;
  @override
  State<LegacyGetDemoApp> createState() => _LegacyGetDemoAppState();
}

class _LegacyGetDemoAppState extends State<LegacyGetDemoApp> {
  final settings = JobsDemoSettings();
  Locale? previousLocale;
  void updateLocale() {
    if (previousLocale == settings.locale) return;
    previousLocale = settings.locale;
    Get.updateLocale(settings.locale);
  }

  @override
  void initState() {
    super.initState();
    settings.addListener(updateLocale);
    settings.init();
  }

  @override
  void dispose() {
    settings.removeListener(updateLocale);
    settings.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => JobsDemoScope(
    settings: settings,
    child: ListenableBuilder(
      listenable: settings,
      builder: (context, _) {
        final scale = JobsDemoScale.of(context);
        final light = jobsDemoTheme(
          Brightness.light,
          scale: scale,
        );
        final dark = jobsDemoTheme(
          Brightness.dark,
          scale: scale,
        );
        return GetMaterialApp(
          debugShowCheckedModeBanner: false,
          title: widget.title,
          theme: jobsLegacyTheme(light),
          darkTheme: jobsLegacyTheme(dark),
          themeMode: jobsLegacyThemeMode(settings.themeMode),
          builder: (context, child) => jobsModernGetBuilder(
            context,
            JobsDemoPlatformTheme(
              child: child ?? const SizedBox.shrink(),
            ),
            light: light,
            dark: dark,
          ),
          locale: settings.locale,
          supportedLocales: jobsDemoLocales,
          localizationsDelegates: jobsDemoLocalizationDelegates,
          home: Builder(
            builder: (context) => Scaffold(
              body: widget.description == null
                  ? widget.builder(context)
                  : JobsDemoDescription(
                      text: widget.description!,
                      child: Builder(
                        builder: widget.builder,
                      ),
                    ),
              bottomNavigationBar: SafeArea(
                top: false,
                child: TextButton(
                  onPressed: () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    builder: (_) => JobsDemoScope(
                      settings: settings,
                      child: const JobsDemoSettingsPanel(),
                    ),
                  ),
                  child: Text(tr(context, '演示设置')),
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}
