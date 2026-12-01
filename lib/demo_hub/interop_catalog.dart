import '../demos/Demo@Flutter调用原生代码/Flutter调用原生代码.dart';
import '../demos/Demo@原生与Flutter往返/原生与Flutter往返.dart';
import 'legacy_catalog.dart';

final interopDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'interop-native-flutter',
    title: '原生与Flutter往返',
    group: '原生能力对齐',
    sourcePath: 'lib/demos/Demo@原生与Flutter往返/原生与Flutter往返.dart',
    description: interopNativeFlutterDescription,
    tags: const [
      'FlutterDemoVC',
      'Native',
      'FlutterEngine',
      'MethodChannel',
      '双向传值',
    ],
    builder: (_) => const NativeFlutterRoundTripDemo(),
  ),
  LegacyDemoEntry(
    id: 'interop-flutter-calls-native',
    title: flutterCallsNativeTitle,
    group: '原生能力对齐',
    sourcePath: 'lib/demos/Demo@Flutter调用原生代码/Flutter调用原生代码.dart',
    description: flutterCallsNativeDescription,
    tags: const ['Swift', 'Kotlin', 'Java', 'ArkTS', 'MethodChannel'],
    builder: (_) => const FlutterCallsNativeDemo(),
  ),
];
