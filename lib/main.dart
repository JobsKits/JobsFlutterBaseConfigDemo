import 'package:flutter/widgets.dart';
import 'app_bootstrap.dart';
import 'pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/native_channel_demo.dart';
import 'pages/demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@原生与Flutter往返/独立引擎页面.dart';

export 'app.dart' show JobsApp;

// 作用：启动主应用，并提供 iOS 原生宿主启动 Flutter 引擎的入口。

void main() {
  // Binding 连接 Dart 的 Widget 树和 Flutter 引擎。这里先建立连接，
  // 让后面的启动逻辑可以读取原生传入的路由并使用平台通道。
  final binding = WidgetsFlutterBinding.ensureInitialized();
  if (launchNativeChannelFromRoute()) return;

  configureAppErrorReporting(binding);
  // runApp 把根 Widget 挂到当前 Flutter 引擎的视图上。
  runApp(const AppBootstrap());
}

/// 原生宿主启动的第二个 FlutterEngine，保留独立入口避免 release 树摇移除。
@pragma('vm:entry-point')
Future<void> jobsNativeBridgeEntry() => launchNativeBridgeEntry();
