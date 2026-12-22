import 'dart:io' show Platform;
import 'package:flutter/foundation.dart';
import 'legacy_catalog.dart';
import '../demos/Section@数据库/Section@原生数据库/Demo@跨端数据库JobsMobileDB/jobs_mobile_db.dart';
import '../demos/Section@数据库/Section@原生数据库/Demo@原生数据库/原生数据库.dart';
import '../demos/Section@实用工具集/Demo@Toast提示/Toast提示.dart' as toast;
import '../demos/Section@实用工具集/Demo@统一打开外部地址/统一打开外部地址.dart' as open;
import '../demos/Section@实用工具集/Demo@身份证校验/身份证校验.dart';
import '../demos/Section@实用工具集/Demo@二维码条形码/二维码条形码.dart';
import '../demos/Section@富文本／普通文本处理/Demo@字符串压缩/字符串压缩.dart';
import '../demos/Section@实用工具集/Demo@图片加盐存储/图片加盐存储.dart';
import '../demos/Section@Flutter专属Demo/Section@网络与存储/Demo@对象数据存储/对象数据存储.dart';
import '../demos/Section@其他/Demo@安全模型解码/安全模型解码.dart';
import '../demos/Section@实用工具集/Demo@随机数实验/随机数实验.dart';
import '../demos/Section@实用工具集/Demo@运行时配置热更新/运行时配置热更新.dart';
import '../demos/Section@其他/Demo@协议扩展与模块化/协议扩展与模块化.dart';
import '../demos/Section@JobsSwiftTimer系列衍生产品/Demo@多任务计时器/多任务计时器.dart';
import '../demos/Section@Pods集成@网络请求适用示例/Demo@双向网络通信/双向网络通信.dart';
import '../demos/Section@实用工具集/Demo@调试环境面板/调试环境面板.dart';
import '../demos/Section@微应用与容器技术学习/Demo@微应用白名单桥接/微应用白名单桥接.dart';
import '../demos/Section@微应用与容器技术学习/Demo@微应用沙箱/微应用沙箱.dart';
import '../demos/Section@微应用与容器技术学习/Demo@微应用平台容器/微应用平台容器.dart';
import '../demos/Section@微应用与容器技术学习/Demo@PWA离线容器/PWA离线容器.dart';
import '../demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/jobs_remote_kits.dart';

// 作用：登记数据与工作流对照的目录条目、源码入口和导航目标。

final dataParityDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'parity-toast',
    title: 'Toast',
    group: '实用工具集',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@Toast提示/Toast提示.dart',
    description: toast.toastDemoDescription,
    tags: const ['Toast', '撤销', '提示'],
    builder: (_) => const toast.ToastExamplesDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-open-url',
    title: open.openAddressTitle,
    group: '实用工具集',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@统一打开外部地址/统一打开外部地址.dart',
    description: open.openAddressDescription,
    tags: const ['JobsOpen', 'URL', '浏览器'],
    builder: (_) => const open.ExternalAddressDemo(),
  ),
  if (kIsWeb ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.android)
    LegacyDemoEntry(
      id: 'jobs-mobile-db',
      title: 'JobsMobileDB',
      group: '数据库',
      sourcePath: 'lib/pages/demos/Section@数据库/Section@原生数据库/Demo@跨端数据库JobsMobileDB/jobs_mobile_db.dart',
      description: 'JobsMobileDB · SQLite · FFI / WebAssembly',
      tags: const ['JobsMobileDB', 'SQLite', 'OPFS'],
      builder: (_) => const JobsMobileDBDemo(),
    ),
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS)
    LegacyDemoEntry(
      id: 'platform-core-data',
      title: 'Core Data 本地数据库示例',
      group: '数据库',
      sourcePath: 'lib/pages/demos/Section@数据库/Section@原生数据库/Demo@原生数据库/原生数据库.dart',
      description: '通过 Flutter 调用 iOS Swift Core Data，新增、编辑、查询和删除本地记录。',
      tags: const ['iOS', 'Core Data', 'Swift', 'CRUD'],
      builder: (_) => const NativeDatabaseDemo(
        engine: NativeDatabaseEngine.coreData,
      ),
    ),
  if (!kIsWeb && const {'ohos', 'harmonyos'}.contains(Platform.operatingSystem))
    LegacyDemoEntry(
      id: 'platform-harmony-rdb',
      title: '鸿蒙关系型数据库',
      group: '数据库',
      sourcePath: 'lib/pages/demos/Section@数据库/Section@原生数据库/Demo@原生数据库/原生数据库.dart',
      description: '通过 Flutter 调用鸿蒙 ArkTS relationalStore，新增、编辑、查询和删除本地记录。',
      tags: const ['HarmonyOS', 'ArkTS', 'relationalStore', 'CRUD'],
      builder: (_) => const NativeDatabaseDemo(
        engine: NativeDatabaseEngine.harmonyRdb,
      ),
    ),
  LegacyDemoEntry(
    id: 'parity-micro-bridge',
    title: '微应用白名单桥接',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@微应用白名单桥接/微应用白名单桥接.dart',
    description: parityMicroBridgeDescription,
    tags: const ['Bridge', 'JavaScript', 'capabilities'],
    builder: (_) => const MicroBridgeDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-sandbox',
    title: '微应用沙箱',
    group: '网络与存储',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@微应用沙箱/微应用沙箱.dart',
    description: paritySandboxDescription,
    tags: const ['Sandbox', 'namespace', 'traversal'],
    builder: (_) => const MicroSandboxDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-mpaas',
    title: '微应用平台容器',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@微应用平台容器/微应用平台容器.dart',
    description: parityMpaasDescription,
    tags: const ['mPaaS', 'manifest', 'registry'],
    builder: (_) => const MiniPlatformDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-pwa',
    title: 'PWA离线容器',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@PWA离线容器/PWA离线容器.dart',
    description: parityPwaDescription,
    tags: const ['PWA', 'ServiceWorker', 'offline'],
    builder: (_) => const PWALabDemo(),
  ),
  LegacyDemoEntry(
    id: 'jobs-remote-kits',
    title: 'JobsRemoteKits',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@微应用与容器技术学习/Demo@JobsRemoteKits远程协作/jobs_remote_kits.dart',
    description: remoteDescription,
    tags: const ['Rust', 'C++', 'WebAssembly', '远控', '屏幕共享'],
    builder: (_) => const JobsRemoteKitsDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-cnid',
    title: '身份证校验',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@身份证校验/身份证校验.dart',
    description: parityCnidDescription,
    tags: const ['CNID', 'GB11643', 'checksum'],
    builder: (_) => const CNIDDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-barcode',
    title: '二维码条形码',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@二维码条形码/二维码条形码.dart',
    description: parityBarcodeDescription,
    tags: const ['QR', 'Code128', 'DataMatrix'],
    builder: (_) => const BarcodeDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-compression',
    title: '字符串压缩',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@富文本／普通文本处理/Demo@字符串压缩/字符串压缩.dart',
    description: parityCompressionDescription,
    tags: const ['gzip', 'base64'],
    builder: (_) => const CompressionDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-image-store',
    title: '图片加盐存储',
    group: '网络与存储',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@图片加盐存储/图片加盐存储.dart',
    description: parityImageStoreDescription,
    tags: const ['AES-GCM', 'salt', 'image'],
    builder: (_) => const SaltedImageDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-object-store',
    title: '对象数据存储',
    group: '网络与存储',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@对象数据存储/对象数据存储.dart',
    description: parityObjectStoreDescription,
    tags: const ['ORM', 'CRUD', 'ObjectBox', 'Realm', 'WCDB'],
    builder: (_) => const ObjectStoreDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-safe-decode',
    title: '安全模型解码',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@其他/Demo@安全模型解码/安全模型解码.dart',
    description: paritySafeDecodeDescription,
    tags: const ['SafeCodable', 'JSON'],
    builder: (_) => const SafeDecodeDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-random',
    title: '随机数实验',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@随机数实验/随机数实验.dart',
    description: parityRandomDescription,
    tags: const ['Random', 'seed', 'secure'],
    builder: (_) => const RandomLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-patch',
    title: '运行时配置热更新',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@运行时配置热更新/运行时配置热更新.dart',
    description: parityPatchDescription,
    tags: const ['Patch', 'rollback', 'runtime'],
    builder: (_) => const RuntimePatchDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-protocols',
    title: '协议扩展与模块化',
    group: '数据与状态',
    sourcePath: 'lib/pages/demos/Section@其他/Demo@协议扩展与模块化/协议扩展与模块化.dart',
    description: parityProtocolsDescription,
    tags: const ['SPM', 'Pub', 'ProtocolKit', 'PromiseKit', 'Future'],
    builder: (_) => const ProtocolModulesDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-multi-timer',
    title: '多任务计时器',
    group: '交互与动画',
    sourcePath: 'lib/pages/demos/Section@JobsSwiftTimer系列衍生产品/Demo@多任务计时器/多任务计时器.dart',
    description: parityMultiTimerDescription,
    tags: const ['TimerMgr', 'Stopwatch'],
    builder: (_) => const MultiTimerDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-websocket',
    title: '双向网络通信',
    group: '网络与存储',
    sourcePath: 'lib/pages/demos/Section@Pods集成@网络请求适用示例/Demo@双向网络通信/双向网络通信.dart',
    description: parityWebsocketDescription,
    tags: const ['WebSocket', 'echo'],
    builder: (_) => const WebSocketLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'parity-debug',
    title: '调试环境面板',
    group: '媒体与设备',
    sourcePath: 'lib/pages/demos/Section@实用工具集/Demo@调试环境面板/调试环境面板.dart',
    description: parityDebugDescription,
    tags: const ['debug', 'FPS', 'environment'],
    builder: (_) => const DebugEnvironmentDemo(),
  ),
];
