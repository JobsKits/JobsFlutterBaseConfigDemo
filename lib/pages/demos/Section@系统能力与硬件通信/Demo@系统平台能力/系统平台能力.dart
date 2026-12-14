import 'dart:async';
import 'package:dart_ping_ios/dart_ping_ios.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import '../../../demo_hub/platform_support.dart';
import '../../../demo_hub/platform_strings.dart';
import '回环Ping.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：试用剪贴板、系统分享、外部链接、屏幕方向、屏幕常亮、回环 Ping 和设备安全检测，查看各平台能力的反馈。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@系统平台能力/系统平台能力.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() {
  // 初始化 Flutter 绑定。启动前需要访问原生插件或平台通道时，应先调用它。
  WidgetsFlutterBinding.ensureInitialized();
  // 独立运行时同样为 iOS 安装 Ping 的原生工厂。
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
    DartPingIOS.register();
  }
  runApp(
    const JobsDemoApp(
      description: platformSystemDescription,
      home: SystemServicesLabDemo(),
    ),
  );
}

const platformSystemDescription =
    '试用剪贴板、系统分享、外部链接、屏幕方向、屏幕常亮、回环 Ping 和设备安全检测，查看各平台能力的反馈。';

class SystemServicesLabDemo extends StatefulWidget {
  const SystemServicesLabDemo({super.key});
  @override
  State<SystemServicesLabDemo> createState() => _SystemServicesLabDemoState();
}

class _SystemServicesLabDemoState extends State<SystemServicesLabDemo> {
  final state = NativeLabState('system');
  final text = TextEditingController(
    text: 'Jobs Flutter',
  );
  final url = TextEditingController(
    text: 'https://flutter.dev',
  );
  @override
  void dispose() {
    SystemChrome.setPreferredOrientations([]);
    state.dispose();
    text.dispose();
    url.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => NativeLabPanel(
    title: '系统能力实验室',
    state: state,
    children: [
      nativeButton(
        context,
        state,
        '平台能力',
        'capabilities',
      ),
      TextField(
        controller: text,
        onChanged: (_) => setState(() {}),
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          nativeButton(
            context,
            state,
            '复制文本',
            'clipboard.write',
            {
              'text': text.text,
            },
          ),
          nativeButton(
            context,
            state,
            '读取剪贴板',
            'clipboard.read',
          ),
        ],
      ),
      SizedBox(
        height: JobsDemoScale.of(context).height(16),
      ),
      TextField(
        controller: url,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          labelText: 'URL',
        ),
      ),
      nativeButton(
        context,
        state,
        '打开URL',
        'url.open',
        {
          'url': url.text,
        },
      ),
      nativeButton(
        context,
        state,
        '系统分享',
        'system.share',
        {
          'text': text.text,
          'url': url.text,
          'title': platformText(context, '系统分享'),
        },
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          FilledButton.tonal(
            onPressed: () => SystemChrome.setPreferredOrientations([
              DeviceOrientation.portraitUp,
            ]),
            child: Text(platformText(context, '竖屏')),
          ),
          FilledButton.tonal(
            onPressed: () => SystemChrome.setPreferredOrientations([
              DeviceOrientation.landscapeLeft,
              DeviceOrientation.landscapeRight,
            ]),
            child: Text(platformText(context, '横屏')),
          ),
          FilledButton.tonal(
            onPressed: () => SystemChrome.setPreferredOrientations([]),
            child: Text(platformText(context, '跟随系统')),
          ),
        ],
      ),
      const _KeepAwakeControl(),
      const LoopbackPingControl(),
      nativeButton(
        context,
        state,
        '设备安全检测',
        'device.risk',
      ),
    ],
  );
}

class _KeepAwakeControl extends StatefulWidget {
  const _KeepAwakeControl();

  @override
  State<_KeepAwakeControl> createState() => _KeepAwakeControlState();
}

class _KeepAwakeControlState extends State<_KeepAwakeControl> {
  late final AppLifecycleListener _lifecycle;
  Future<void> _operations = Future<void>.value();
  bool _requested = false;
  bool _currentRoute = false;
  bool _foreground = false;
  bool? _previous;
  Object? _error;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);
  bool get _shouldHold => _requested && _currentRoute && _foreground;

  @override
  void initState() {
    super.initState();
    JobsDemoStrings.registerTranslations(_keepAwakeTranslations);
    final lifecycleState = WidgetsBinding.instance.lifecycleState;
    _foreground =
        lifecycleState == null || lifecycleState == AppLifecycleState.resumed;
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        final foreground = state == AppLifecycleState.resumed;
        if (foreground == _foreground) return;
        _foreground = foreground;
        _reconcile();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final current = ModalRoute.isCurrentOf(context) ?? true;
    if (current == _currentRoute) return;
    _currentRoute = current;
    _reconcile();
  }

  void _request(bool value) {
    setState(() {
      _requested = value;
      _error = null;
    });
    _reconcile();
  }

  void _reconcile() {
    if (!_supported) return;
    // 串行恢复以免退后台或退页时覆盖尚未完成的打开请求。
    _operations = _operations.then((_) async {
      try {
        if (_shouldHold && _previous == null) {
          final previous = await WakelockPlus.enabled;
          if (!_shouldHold) return;
          _previous = previous;
          if (!previous) await WakelockPlus.enable();
        } else if (!_shouldHold && _previous != null) {
          if (_previous == false) await WakelockPlus.disable();
          _previous = null;
        }
      } on Object catch (error) {
        final retryRestore = _requested && _previous != null;
        _requested = false;
        if (mounted) setState(() => _error = error);
        if (retryRestore) _reconcile();
      }
    });
  }

  @override
  void dispose() {
    _requested = false;
    _lifecycle.dispose();
    _reconcile();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scale = JobsDemoScale.of(context);
    return SwitchListTile(
      key: const ValueKey('platform-keep-awake'),
      contentPadding: EdgeInsets.symmetric(
        horizontal: scale.width(12),
      ),
      title: Text(tr(context, '保持屏幕常亮')),
      subtitle: Text(
        _error == null
            ? tr(
                context,
                _supported ? '仅本页在前台时生效' : '此演示支持 Android 和 iOS',
              )
            : '${tr(context, '屏幕常亮切换失败')} · $_error',
        style: AppTextStyles.text(
          color: _error == null
              ? theme.colorScheme.onSurfaceVariant
              : theme.colorScheme.error,
          fontSize: scale.font(13),
        ),
      ),
      value: _requested,
      onChanged: _supported ? _request : null,
    );
  }
}

const _keepAwakeTranslations = <String, List<String>>{
  '保持屏幕常亮': [
    '保持屏幕常亮',
    '保持螢幕亮起',
    'བརྙན་ངོས་མི་གཟིམ་པ།',
    'Keep screen awake',
    '画面を点灯したままにする',
    'Garder l’écran allumé',
    'Mantener la pantalla encendida',
    'Bildschirm eingeschaltet lassen',
    'Не выключать экран',
    '화면 켜짐 유지',
  ],
  '仅本页在前台时生效': [
    '仅本页在前台时生效',
    '僅在此頁位於前景時生效',
    'ཤོག་ངོས་འདི་མདུན་ངོས་སུ་ཡོད་དུས་འཆར།',
    'Applies while this page is in the foreground',
    'このページが前面にある間のみ有効',
    'Actif quand cette page est au premier plan',
    'Solo mientras esta página esté en primer plano',
    'Aktiv, solange diese Seite im Vordergrund ist',
    'Действует, пока эта страница на переднем плане',
    '이 페이지가 화면에 표시될 때만 적용',
  ],
  '此演示支持 Android 和 iOS': [
    '此演示支持 Android 和 iOS',
    '此示範支援 Android 和 iOS',
    'དཔེ་སྟོན་འདི་ Android དང་ iOS ལ་འཇུག',
    'This demo supports Android and iOS',
    'このデモは Android と iOS に対応',
    'Cette démo est disponible sur Android et iOS',
    'Esta demo es compatible con Android e iOS',
    'Diese Demo unterstützt Android und iOS',
    'Демо поддерживает Android и iOS',
    '이 데모는 Android 및 iOS를 지원합니다',
  ],
  '屏幕常亮切换失败': [
    '屏幕常亮切换失败',
    '無法切換螢幕常亮',
    'བརྙན་ངོས་མི་གཟིམ་པར་བརྗེ་མ་ཐུབ།',
    'Could not change screen wake lock',
    '画面の常時点灯を変更できませんでした',
    'Impossible de modifier le maintien de l’écran allumé',
    'No se pudo cambiar el bloqueo de pantalla activa',
    'Bildschirmeinstellung konnte nicht geändert werden',
    'Не удалось изменить режим экрана',
    '화면 켜짐 유지 설정을 변경할 수 없습니다',
  ],
};
