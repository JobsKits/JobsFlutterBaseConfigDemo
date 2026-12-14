import 'dart:async';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:cupertino_ui/cupertino_ui.dart';
import '../../../../commons/demo.dart' show JobsDemoColors;
import 'native_channel_transport.dart';

// 作用：绘制原生窗口中的 Flutter 页面或嵌入区域，并收发通道消息。

class NativeChannelSurface extends StatefulWidget {
  const NativeChannelSurface({
    super.key,
    required this.kind,
    required this.embedded,
    required this.chinese,
  });

  final NativeChannelKind kind;
  final bool embedded;
  final bool chinese;

  @override
  State<NativeChannelSurface> createState() => _NativeChannelSurfaceState();
}

class _NativeChannelSurfaceState extends State<NativeChannelSurface> {
  late final _transport = NativeChannelTransport(
    widget.kind,
    hosted: true,
  );
  StreamSubscription<Object?>? _events;
  String? _value;
  String? _error;
  int _sent = 0;
  bool _ready = false;
  bool _busy = false;

  String label(String zh, String en) => widget.chinese ? zh : en;

  @override
  void initState() {
    super.initState();
    // 先接好原生消息或事件监听，再请求初值，避免原生首条更新先于界面到达。
    if (widget.kind == NativeChannelKind.event) {
      _events = _transport.listenEvents(
        onData: _update,
        onError: (error, _) => _showError(error),
      );
    } else {
      _transport.listenMessages(_update);
    }
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final data = await _transport.load();
      if (widget.kind != NativeChannelKind.event) _update(data);
      // 请求完成时宿主可能已经退出。mounted 表示这个 State 仍在组件树上。
      if (mounted) setState(() => _ready = true);
    } catch (error) {
      _showError(error);
    }
  }

  void _update(Object? data) {
    if (mounted && data is Map) {
      setState(() => _value = data['value'] as String?);
    }
  }

  void _showError(Object error) {
    if (mounted) setState(() => _error = '$error');
  }

  Future<void> _send() async {
    setState(() => _busy = true);
    try {
      final next = _sent + 1;
      await _transport.request(
        'send',
        {
          'value': '${label('来自 Flutter', 'From Flutter')} · $next',
        },
      );
      if (mounted) setState(() => _sent = next);
    } catch (error) {
      _showError(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    // 取消事件订阅或消息回调，避免原生继续向已经关闭的 Flutter 界面推送更新。
    if (widget.kind != NativeChannelKind.event) _transport.listenMessages(null);
    unawaited(_events?.cancel());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final title = widget.embedded
        ? label(
            'Flutter 内嵌元素',
            'Embedded Flutter element',
          )
        : label(
            'Flutter 整页',
            'Full Flutter screen',
          );
    final textStyle = CupertinoTheme.of(context).textTheme;
    return CupertinoPageScaffold(
      // CupertinoDynamicColor 配置浅色和深色值。resolve 根据当前主题返回绘制所需的颜色。
      backgroundColor: CupertinoDynamicColor.resolve(
        widget.embedded
            ? CupertinoColors.secondarySystemGroupedBackground
            : CupertinoColors.systemGroupedBackground,
        context,
      ),
      // SafeArea 避开系统栏和屏幕缺口。top、bottom 等开关决定哪些方向需要留出空间。
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.all(demoScale.radius(16)),
          children: [
            Text(
              title,
              style: textStyle.navTitleTextStyle,
            ),
            SizedBox(
              height: demoScale.height(8),
            ),
            Text(
              _value ??
                  label(
                    '等待原生数据…',
                    'Waiting for native data…',
                  ),
            ),
            if (_error case final error?) Text(error),
            SizedBox(
              height: demoScale.height(12),
            ),
            CupertinoButton.filled(
              key: const ValueKey('send-from-flutter'),
              color: JobsDemoColors.analyticsSeed,
              foregroundColor: _ready && !_busy
                  ? CupertinoColors.white
                  : CupertinoDynamicColor.resolve(
                      CupertinoColors.label,
                      context,
                    ),
              pressedOpacity: 0.85,
              onPressed: _ready && !_busy ? _send : null,
              child: Text(
                label(
                  '发送 Flutter 内容',
                  'Send from Flutter',
                ),
              ),
            ),
            if (_sent > 0)
              Padding(
                padding: EdgeInsets.only(
                  top: demoScale.height(8),
                ),
                child: Text('${label('已发送', 'Sent')} · $_sent'),
              ),
          ],
        ),
      ),
    );
  }
}
