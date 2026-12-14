import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../commons/demo.dart';
import 'native_channel_surface.dart';
import 'native_channel_transport.dart';

export 'native_channel_transport.dart' show NativeChannelKind;

// 作用：组装三种原生通道教学页，并根据启动路由打开独立引擎中的承载页。

const basicMessageChannelDescription = '两端通过 StandardMessageCodec 发送消息并接收回复。';
const eventChannelDescription =
    'UIKit 用 EventChannel 持续发布数据。打开页面和发送指令使用配套 MethodChannel。';
const methodChannelDescription = '两端调用具名的方法并处理返回值。';

void launchNativeChannelDemo(NativeChannelDemo page) {
  if (launchNativeChannelFromRoute()) return;
  runApp(
    JobsDemoApp(
      showSettings: false,
      home: page,
    ),
  );
}

bool launchNativeChannelFromRoute() {
  // 初始化 Flutter 绑定。启动前需要访问原生插件或平台通道时，应先调用它。
  final binding = WidgetsFlutterBinding.ensureInitialized();
  // iOS 创建 FlutterEngine 时设置的初始路由在这里可读。先解析它，再选择当前引擎的根组件。
  final route = Uri.tryParse(binding.platformDispatcher.defaultRouteName);
  final segments = route?.pathSegments ?? const <String>[];
  if (segments.length != 3 || segments.first != 'jobs-native-channel') {
    return false;
  }
  final kind = NativeChannelKind.values.asNameMap()[segments[1]];
  final scenario = NativeChannelScenario.values.asNameMap()[segments[2]];
  if (kind == null ||
      (scenario != NativeChannelScenario.embedded &&
          scenario != NativeChannelScenario.flutterPage)) {
    return false;
  }
  final query = route!.queryParameters;
  final brightness = switch (query['theme']) {
    'light' => Brightness.light,
    'dark' => Brightness.dark,
    _ => null,
  };
  runApp(
    CupertinoApp(
      debugShowCheckedModeBanner: false,
      theme: CupertinoThemeData(
        brightness: brightness,
      ),
      builder: (context, _) => NativeChannelSurface(
        kind: kind,
        embedded: scenario == NativeChannelScenario.embedded,
        chinese: query['locale']?.startsWith('zh') ?? true,
      ),
    ),
  );
  return true;
}

class NativeChannelDemo extends StatefulWidget {
  const NativeChannelDemo({
    super.key,
    required this.kind,
  });

  final NativeChannelKind kind;

  @override
  State<NativeChannelDemo> createState() => _NativeChannelDemoState();
}

class _NativeChannelDemoState extends State<NativeChannelDemo> {
  late final _transport = NativeChannelTransport(
    widget.kind,
    hosted: false,
  );
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final _input = TextEditingController(
    text: 'Hello from Flutter',
  );
  StreamSubscription<Object?>? _events;
  String? _live;
  String? _result;
  String? _error;
  bool _busy = false;

  bool get _supported => !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

  @override
  void initState() {
    super.initState();
    if (_supported && widget.kind == NativeChannelKind.event) {
      _events = _transport.listenEvents(
        onData: (event) {
          if (!mounted || event is! Map) return;
          setState(() => _live = event['value']?.toString());
        },
        onError: (error, _) {
          if (mounted) setState(() => _error = '$error');
        },
      );
    }
  }

  @override
  void dispose() {
    // 订阅和输入控制器都由当前页面持有，离页时分别撤销监听和释放文本状态。
    unawaited(_events?.cancel());
    _input.dispose();
    super.dispose();
  }

  Future<void> _open(NativeChannelScenario scenario) async {
    if (_busy) return;
    final settings = JobsDemoScope.of(context);
    // 打开原生控制器前交出输入焦点，让 Flutter 的软件键盘先收起。
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _live = null;
      _result = null;
      _error = null;
    });
    try {
      final result = await _transport.request(
        'open',
        {
          'scenario': scenario.name,
          'text': _input.text,
          'theme': settings.themeMode.name,
          'locale': settings.locale.toLanguageTag(),
        },
      );
      if (mounted) setState(() => _result = result['value'] as String?);
    } catch (error) {
      if (mounted) setState(() => _error = '$error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final chinese = JobsDemoScope.of(context).locale.languageCode == 'zh';
    String label(String zh, String en) => chinese ? zh : en;

    final description = switch (widget.kind) {
      NativeChannelKind.basic => label(
        basicMessageChannelDescription,
        'Both sides send and reply to messages with StandardMessageCodec.',
      ),
      NativeChannelKind.event => label(
        eventChannelDescription,
        'UIKit streams updates through EventChannel. A separate MethodChannel handles navigation and commands.',
      ),
      NativeChannelKind.method => label(
        methodChannelDescription,
        'Both sides call named methods and handle their results.',
      ),
    };
    final actions = <NativeChannelScenario, String>{
      NativeChannelScenario.nativePage: label(
        'Flutter 打开 iOS 原生页',
        'Flutter opens a native iOS screen',
      ),
      NativeChannelScenario.flutterPage: label(
        'iOS 原生推入整页 Flutter',
        'iOS pushes a full Flutter screen',
      ),
      NativeChannelScenario.embedded: label(
        'iOS 原生页内嵌 Flutter 元素',
        'iOS embeds a Flutter element',
      ),
    };
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(widget.kind.label),
        description: description,
      ),
      body: ListView(
        padding: EdgeInsets.all(demoScale.radius(20)),
        children: [
          Text(description),
          SizedBox(
            height: demoScale.height(20),
          ),
          if (_supported)
            CupertinoTextField(
              key: const ValueKey('channel-input'),
              controller: _input,
              placeholder: label('发送给 iOS 的内容', 'Message for iOS'),
              maxLength: 120,
            )
          else
            Text(
              label(
                '此示例需要 iOS 真机或模拟器。',
                'Run this demo on an iOS device or simulator.',
              ),
            ),
          for (final MapEntry(
                :key,
                :value,
              )
              in actions.entries)
            Padding(
              padding: EdgeInsets.only(
                top: demoScale.height(12),
              ),
              child: _supported
                  ? CupertinoButton.filled(
                      key: ValueKey('channel-${key.name}'),
                      color: JobsDemoColors.analyticsSeed,
                      foregroundColor: _busy
                          ? CupertinoDynamicColor.resolve(
                              CupertinoColors.label,
                              context,
                            )
                          : CupertinoColors.white,
                      pressedOpacity: 0.85,
                      onPressed: _busy ? null : () => _open(key),
                      child: Text(
                        value,
                        textAlign: TextAlign.center,
                      ),
                    )
                  : FilledButton(
                      onPressed: null,
                      child: Text(value),
                    ),
            ),
          if (_busy)
            Padding(
              padding: EdgeInsets.all(demoScale.radius(12)),
              child: CupertinoActivityIndicator(),
            ),
          if (_live case final value?)
            SelectableText('${label('收到原生事件', 'Native event')}\n$value'),
          if (_result case final value?)
            SelectableText('${label('原生返回', 'Native response')}\n$value'),
          if (_error case final error?)
            SelectableText(
              error,
              style: AppTextStyles.colored(
                color: colors.error,
              ),
            ),
        ],
      ),
    );
  }
}
