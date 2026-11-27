import 'legacy_catalog.dart';
import '../demos/Demo@离线文字识别/离线文字识别.dart';
import '../demos/Demo@PDF文档浏览/PDF文档浏览.dart';
import '../demos/Demo@Unity引擎容器/Unity引擎容器.dart';
import '../demos/Demo@蓝牙实验室/蓝牙实验室.dart';
import '../demos/Demo@体感传感器/体感传感器.dart';
import '../demos/Demo@录音音频管理/录音音频管理.dart';
import '../demos/Demo@AR空间实验室/AR空间实验室.dart';
import '../demos/Demo@屏幕截图保护/屏幕截图保护.dart';
import '../demos/Demo@系统平台能力/系统平台能力.dart';
import '../demos/Demo@动态应用图标/动态应用图标.dart';
import '../demos/Demo@多窗口会话/多窗口会话.dart';
import '../demos/Demo@桌面小组件/桌面小组件.dart';
import '../demos/Demo@视频录制直播/视频录制直播.dart';
import '../demos/Demo@运行时类检查/运行时类检查.dart';

final platformDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'rust-ocr',
    title: '离线文字识别',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@离线文字识别/离线文字识别.dart',
    description: rustOcrDescription,
    tags: ['Rust', 'OCR', 'Indra', '离线', '文字识别'],
    builder: (_) => const RustOCRDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-runtime',
    title: '运行时类检查',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@运行时类检查/运行时类检查.dart',
    description: platformRuntimeDescription,
    tags: [
      'Objective-C runtime',
      'class_addMethod',
      'Reflection',
      'IMP',
      '热更新',
      'HotRefresh',
      'Runtime Patch',
      '回滚',
    ],
    builder: (_) => const RuntimeClassLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-pdf',
    title: 'PDF文档浏览',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@PDF文档浏览/PDF文档浏览.dart',
    description: platformPdfDescription,
    tags: ['PDFKit', 'PdfRenderer'],
    builder: (_) => const PDFDocumentLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-unity',
    title: 'Unity引擎容器',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@Unity引擎容器/Unity引擎容器.dart',
    description: platformUnityDescription,
    tags: ['Unity', 'Engine', 'Message'],
    builder: (_) => const UnityEngineLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-bluetooth',
    title: '蓝牙实验室',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@蓝牙实验室/蓝牙实验室.dart',
    description: platformBluetoothDescription,
    tags: ['CoreBluetooth', 'BLE', 'Read Write Notify', 'MTU'],
    builder: (_) => const BluetoothLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-motion',
    title: '传感器实验室',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@体感传感器/体感传感器.dart',
    description: platformMotionDescription,
    tags: ['CoreMotion', 'Accelerometer', 'Gyroscope'],
    builder: (_) => const MotionLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-audio',
    title: '录音与音频管理',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@录音音频管理/录音音频管理.dart',
    description: platformAudioDescription,
    tags: ['AVAudioRecorder', 'AVAudioPlayer'],
    builder: (_) => const AudioRecorderLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-ar',
    title: 'AR空间实验室',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@AR空间实验室/AR空间实验室.dart',
    description: platformArDescription,
    tags: ['ARKit', 'SceneKit', 'raycast'],
    builder: (_) => const ARSpaceLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-screen',
    title: '屏幕保护与截图',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@屏幕截图保护/屏幕截图保护.dart',
    description: platformScreenDescription,
    tags: ['Screenshot', 'Capture', 'Privacy'],
    builder: (_) => const ScreenProtectionLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-system',
    title: '系统能力实验室',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@系统平台能力/系统平台能力.dart',
    description: platformSystemDescription,
    tags: [
      'Clipboard',
      'URL',
      'Security',
      'Orientation',
      'WakelockPlus',
      'Ping',
      'ShareLink',
      '系统分享',
      '屏幕常亮',
    ],
    builder: (_) => const SystemServicesLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-icons',
    title: '动态应用图标',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@动态应用图标/动态应用图标.dart',
    description: platformIconsDescription,
    tags: ['Alternate app icon'],
    builder: (_) => const AlternateIconLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-scenes',
    title: '多窗口会话',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@多窗口会话/多窗口会话.dart',
    description: platformScenesDescription,
    tags: ['UIScene', 'Window'],
    builder: (_) => const MultipleSceneLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-widget',
    title: '小组件共享数据',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@桌面小组件/桌面小组件.dart',
    description: platformWidgetDescription,
    tags: ['WidgetKit', 'App Group'],
    builder: (_) => const WidgetDataLabDemo(),
  ),
  LegacyDemoEntry(
    id: 'platform-video',
    title: '视频录制与直播',
    group: '媒体与设备',
    sourcePath: 'lib/demos/Demo@视频录制直播/视频录制直播.dart',
    description: platformVideoDescription,
    tags: [
      'Video',
      'Photos',
      'RTMP H264 AAC',
      '长按录制',
      '滤镜成片',
      'JobsOCVideoRecorderVC',
      'HKLocalRecordVC',
    ],
    builder: (_) => const VideoCaptureLabDemo(),
  ),
];
