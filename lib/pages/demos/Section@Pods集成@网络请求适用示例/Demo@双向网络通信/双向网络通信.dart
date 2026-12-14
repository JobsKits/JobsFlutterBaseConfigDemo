import 'dart:async';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../../../demo_hub/lab_support.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：连接 WebSocket 并查看收发日志。
// 独立运行：flutter run -t "lib/pages/demos/Section@Pods集成@网络请求适用示例/Demo@双向网络通信/双向网络通信.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    description: parityWebsocketDescription,
    home: WebSocketLabDemo(),
    title: '双向网络通信',
  ),
);

const parityWebsocketDescription =
    '连接 WebSocket 并查看收发日志。iOS 使用固定局域网地址，首次连接时允许访问本地网络。'
    '连接成功后，在手机与 Mac 终端各发送一条消息，验证双向通信。'
    '其他平台可修改地址，服务离线时可体验本地回显。';

const _iosLanAddress = 'ws://192.168.1.15:8765';
const _experimentalAddress = 'ws://localhost:18080/ws';

class WebSocketLabDemo extends StatefulWidget {
  const WebSocketLabDemo({
    super.key,
    this.initialAddress,
  });

  final String? initialAddress;

  @override
  State<WebSocketLabDemo> createState() => _State();
}

class _State extends State<WebSocketLabDemo> {
  late final usesIOSLan =
      !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;
  late final preferredAddress =
      widget.initialAddress ??
      (usesIOSLan ? _iosLanAddress : _experimentalAddress);
  late final address = TextEditingController(
    text: preferredAddress,
  );
  final message = TextEditingController(
    text: 'Jobs Flutter',
  );
  WebSocketChannel? channel;
  StreamSubscription<dynamic>? subscription;
  int generation = 0;
  bool online = false;
  bool connecting = false;
  final logs = <String>[];

  void log(String value) {
    setState(() {
      logs.insert(0, value);
      if (logs.length > 80) logs.removeLast();
    });
  }

  Future<void> connect() async {
    final token = ++generation;
    releaseConnection();
    setState(() {
      connecting = true;
      online = false;
    });
    try {
      final url = Uri.parse(
        usesIOSLan ? preferredAddress : address.text.trim(),
      );
      if (!{'ws', 'wss'}.contains(url.scheme) ||
          url.host.isEmpty ||
          url.userInfo.isNotEmpty) {
        throw const FormatException('WebSocket URL required');
      }
      final socket = WebSocketChannel.connect(url);
      channel = socket;
      subscription = socket.stream.listen(
        (event) {
          if (generation == token) log('← server: $event');
        },
        onError: (Object error) {
          if (generation == token && !connecting) {
            online = false;
            releaseConnection();
            log('error: $error');
          }
        },
        onDone: () {
          if (generation == token) {
            online = false;
            releaseConnection();
            if (!connecting) log('closed: ${socket.closeCode}');
          }
        },
      );
      await socket.ready.timeout(
        usesIOSLan
            ? const Duration(
                seconds: 10,
              )
            : const Duration(
                milliseconds: 900,
              ),
      );
      if (token != generation) return;
      if (!identical(channel, socket)) {
        log('closed: ${socket.closeCode}');
        return;
      }
      online = true;
      log('connected: ${url.host}');
    } catch (error) {
      if (token == generation) {
        online = false;
        releaseConnection();
        log('offline: $error');
      }
    } finally {
      if (mounted && token == generation) setState(() => connecting = false);
    }
  }

  Future<void> send() async {
    if (!usesIOSLan && !online) await connect();
    if (!mounted) return;
    final value = message.text;
    final socket = channel;
    if (online && socket != null && (!usesIOSLan || value.trim().isNotEmpty)) {
      try {
        socket.sink.add(value);
        log('→ $value');
      } catch (error) {
        disconnect();
        log('error: $error');
      }
    } else if (!usesIOSLan) {
      log('→ $value');
      log('← local demo echo: $value');
    }
  }

  void disconnect() {
    generation++;
    releaseConnection();
    setState(() {
      online = false;
      connecting = false;
    });
  }

  void releaseConnection() {
    final previousSubscription = subscription;
    final previousChannel = channel;
    subscription = null;
    channel = null;
    previousSubscription?.cancel().ignore();
    previousChannel?.sink.close().ignore();
  }

  @override
  void dispose() {
    generation++;
    releaseConnection();
    address.dispose();
    message.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LabFrame(
    title: '双向网络通信',
    children: [
      TextField(
        controller: address,
        readOnly: usesIOSLan,
        decoration: const InputDecoration(
          labelText: 'WebSocket URL',
        ),
      ),
      Wrap(
        spacing: JobsDemoScale.of(context).width(8),
        children: [
          labAction(
            context,
            '连接',
            connecting || (usesIOSLan && online) ? null : connect,
          ),
          labAction(
            context,
            '断开',
            !usesIOSLan || online || connecting ? disconnect : null,
          ),
        ],
      ),
      if (usesIOSLan)
        Text(
          labTr(
            context,
            online ? '已连接' : (connecting ? '连接中' : '未连接'),
          ),
          style: AppTextStyles.colored(
            color: online
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        )
      else
        Text('${online ? '●' : '○'} ${online ? 'server' : 'local demo'}'),
      TextField(
        controller: message,
        decoration: InputDecoration(
          labelText: labTr(context, '内容'),
        ),
        onChanged: usesIOSLan ? (_) => setState(() {}) : null,
      ),
      labAction(
        context,
        '发送',
        connecting || (usesIOSLan && (!online || message.text.trim().isEmpty))
            ? null
            : send,
      ),
      if (logs.isEmpty && !connecting)
        JobsEmptyState(
          title: '无数据',
          onReload: connect,
        )
      else if (usesIOSLan && logs.isNotEmpty)
        labOutput(
          context,
          logs.join('\n'),
        )
      else
        for (final line in logs) SelectableText(line),
    ],
  );
}
