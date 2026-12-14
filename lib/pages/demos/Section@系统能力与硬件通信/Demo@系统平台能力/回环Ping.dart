import 'dart:async';
import 'package:dart_ping/dart_ping.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import '回环Ping文案.dart';

// 作用：启动回环地址的连通性检测并用界面显示每个阶段。

enum _PingPhase { idle, running, received, noReply, failed, timedOut }

class LoopbackPingControl extends StatefulWidget {
  const LoopbackPingControl({super.key});

  @override
  State<LoopbackPingControl> createState() => _LoopbackPingControlState();
}

class _LoopbackPingControlState extends State<LoopbackPingControl> {
  static const _host = '127.0.0.1';
  static const _attempts = 2;
  static const _maxRunTime = Duration(
    seconds: 6,
  );

  _PingPhase _phase = _PingPhase.idle;
  Ping? _ping;
  StreamSubscription<PingData>? _subscription;
  Timer? _deadline;
  int _generation = 0;
  int _received = 0;
  Duration? _lastLatency;
  String? _error;

  bool get _supported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  void initState() {
    super.initState();
    JobsDemoStrings.registerTranslations(loopbackPingTranslations);
  }

  bool _isRunning(int generation) =>
      mounted && generation == _generation && _phase == _PingPhase.running;

  void _start() {
    if (!_supported || _phase == _PingPhase.running) return;
    final generation = ++_generation;
    setState(() {
      _phase = _PingPhase.running;
      _received = 0;
      _lastLatency = null;
      _error = null;
    });

    // 插件可从异步启动回调抛异常，统一将错误留在本次演示。
    runZonedGuarded(
      () {
        final ping = Ping(
          _host,
          count: _attempts,
          interval: 1,
          timeout: 2,
        );
        _ping = ping;
        _subscription = ping.stream.listen(
          (data) => _record(generation, data),
          onError: (Object error) => _fail(generation, error),
          onDone: () => _complete(generation),
        );
        _deadline = Timer(
          _maxRunTime,
          () => _finish(
            generation,
            _PingPhase.timedOut,
            interrupt: true,
          ),
        );
      },
      (error, _) => _fail(generation, error),
    );
  }

  void _record(int generation, PingData data) {
    if (!_isRunning(generation)) return;
    final error = data.error;
    final response = data.response;
    final summary = data.summary;
    setState(() {
      if (summary != null) _received = summary.received;
      if (error == null && response != null) {
        _received++;
        _lastLatency = response.time;
      }
      final reportedError = error ?? summary?.errors.firstOrNull;
      if (reportedError != null) _error = reportedError.toString();
    });
  }

  void _complete(int generation) => _finish(
    generation,
    _received > 0
        ? _PingPhase.received
        : _error != null
        ? _PingPhase.failed
        : _PingPhase.noReply,
  );

  void _fail(int generation, Object error) {
    if (!_isRunning(generation)) return;
    _error = error.toString();
    _finish(
      generation,
      _PingPhase.failed,
      interrupt: true,
    );
  }

  void _finish(
    int generation,
    _PingPhase phase, {
    bool interrupt = false,
  }) {
    if (!_isRunning(generation)) return;
    setState(() => _phase = phase);
    _release(
      interrupt: interrupt,
    );
  }

  void _release({required bool interrupt}) {
    _deadline?.cancel();
    _deadline = null;
    final subscription = _subscription;
    final ping = _ping;
    _subscription = null;
    _ping = null;
    unawaited(
      _stop(
        subscription,
        interrupt ? ping : null,
      ),
    );
  }

  Future<void> _stop(
    StreamSubscription<PingData>? subscription,
    Ping? ping,
  ) async {
    try {
      try {
        await subscription?.cancel();
      } finally {
        await ping?.stop();
      }
    } catch (error) {
      debugPrint('Loopback Ping cleanup: $error');
    }
  }

  @override
  void dispose() {
    _generation++;
    _release(
      interrupt: true,
    );
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final statusKey = switch (_phase) {
      _PingPhase.idle => null,
      _PingPhase.running => '运行中',
      _PingPhase.received => '收到 Ping 回包',
      _PingPhase.noReply => '未收到 Ping 回包',
      _PingPhase.failed => 'Ping 失败',
      _PingPhase.timedOut => 'Ping 已超时',
    };
    final isFailure =
        _phase == _PingPhase.failed || _phase == _PingPhase.timedOut;
    final latency = _lastLatency;

    return Padding(
      padding: EdgeInsets.symmetric(
        vertical: scale.height(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: scale.height(6),
        children: [
          FilledButton.tonal(
            key: const ValueKey('platform-loopback-ping'),
            onPressed: _supported && _phase != _PingPhase.running
                ? _start
                : null,
            child: Text('${tr(context, '回环 Ping')} · $_host'),
          ),
          if (!_supported)
            Text(
              tr(context, '此演示仅支持 Android 和 iOS'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          if (statusKey != null)
            Semantics(
              liveRegion: true,
              child: Text(
                key: const ValueKey('platform-loopback-ping-status'),
                '${tr(context, statusKey)} · $_received/$_attempts'
                '${latency == null ? '' : ' · ${(latency.inMicroseconds / 1000).toStringAsFixed(2)} ms'}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isFailure ? colors.error : colors.onSurface,
                ),
              ),
            ),
          if (isFailure && _error != null)
            SelectableText(
              _error!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
        ],
      ),
    );
  }
}
