import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo_service.dart';

// 作用：通过已配置的友盟 SDK 查看统计和崩溃能力的初始化与事件入口。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '友盟统计与崩溃',
);

const demoDescription = '通过已配置的友盟 SDK 查看统计和崩溃能力的初始化与事件入口。';

/// 独立入口：flutter run -t lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@友盟统计与崩溃/umeng_demo.dart
void legacyOriginalMain() {
  UmengDemoService? service;
  runZonedGuarded(
    () {
      // Binding 与 runApp 始终在同一个 Zone；SDK 在页面授权后再创建。
      WidgetsFlutterBinding.ensureInitialized();
      final demoService = UmengDemoService();
      service = demoService;
      legacyCaptureApp(
        UmengDemoApp(
          service: demoService,
        ),
      );
    },
    (error, stack) {
      service?.handleUnhandled(error, stack);
    },
  );
}

class UmengDemoApp extends StatefulWidget {
  const UmengDemoApp({
    super.key,
    required this.service,
  });
  final UmengDemoService service;

  @override
  State<UmengDemoApp> createState() => _UmengDemoAppState();
}

class _UmengDemoAppState extends State<UmengDemoApp> {
  ThemeMode _themeMode = ThemeMode.system;
  late final _observer = UmengDemoPageObserver(widget.service);

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return LegacyAppBoundary(
      app: MaterialApp(
        title: '友盟统计与崩溃演示',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: JobsDemoColors.analyticsSeed,
          ),
        ),
        darkTheme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: JobsDemoColors.analyticsSeed,
            brightness: Brightness.dark,
          ),
        ),
        themeMode: _themeMode,
        navigatorObservers: [_observer],
        builder: (context, child) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: child!,
            ),
            Material(
              color: Theme.of(context).colorScheme.surface,
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: demoScale.width(16),
                    vertical: demoScale.height(8),
                  ),
                  child: Wrap(
                    spacing: demoScale.width(8),
                    runSpacing: demoScale.height(8),
                    children: [
                      for (final entry in const {
                        ThemeMode.system: '主题：跟随系统',
                        ThemeMode.light: '主题：白天',
                        ThemeMode.dark: '主题：黑夜',
                      }.entries)
                        ChoiceChip(
                          label: LegacyText(entry.value),
                          selected: _themeMode == entry.key,
                          onSelected: (_) {
                            setState(() => _themeMode = entry.key);
                          },
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        home: UmengDemoPage(
          service: widget.service,
        ),
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'umeng_demo',
);
