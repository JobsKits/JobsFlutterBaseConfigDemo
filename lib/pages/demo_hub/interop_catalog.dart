import '../demos/Section@3rd集成@区分设备条件编译/Demo@Flutter调用原生代码/Flutter调用原生代码.dart';
import '../demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/BasicMessageChannel/basic_message_channel.dart';
import '../demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/EventChannel/event_channel.dart';
import '../demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/MethodChannel/method_channel.dart';
import '../demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/native_channel_demo.dart';
import '../demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@原生与Flutter往返/原生与Flutter往返.dart';
import 'legacy_catalog.dart';

// 作用：登记Flutter 与原生交互的目录条目、源码入口和导航目标。

const platformChannelDemoGroup = 'Flutter和原生Native的交互';
const _channelSource = 'lib/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互';

final platformChannelDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'native-basic-message-channel',
    title: 'BasicMessageChannel',
    group: platformChannelDemoGroup,
    sourcePath:
        '$_channelSource/BasicMessageChannel/basic_message_channel.dart',
    description: basicMessageChannelDescription,
    builder: (_) => const BasicMessageChannelDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-event-channel',
    title: 'EventChannel',
    group: platformChannelDemoGroup,
    sourcePath: '$_channelSource/EventChannel/event_channel.dart',
    description: eventChannelDescription,
    builder: (_) => const EventChannelDemo(),
  ),
  LegacyDemoEntry(
    id: 'native-method-channel',
    title: 'MethodChannel',
    group: platformChannelDemoGroup,
    sourcePath: '$_channelSource/MethodChannel/method_channel.dart',
    description: methodChannelDescription,
    builder: (_) => const MethodChannelDemo(),
  ),
];

final interopDemos = <LegacyDemoEntry>[
  LegacyDemoEntry(
    id: 'interop-native-flutter',
    title: '原生与Flutter往返',
    group: '原生能力对齐',
    sourcePath: 'lib/pages/demos/Section@Flutter专属Demo/Section@原生能力对齐/Demo@原生与Flutter往返/原生与Flutter往返.dart',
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
    sourcePath: 'lib/pages/demos/Section@3rd集成@区分设备条件编译/Demo@Flutter调用原生代码/Flutter调用原生代码.dart',
    description: flutterCallsNativeDescription,
    tags: const ['Swift', 'Kotlin', 'Java', 'ArkTS', 'MethodChannel'],
    builder: (_) => const FlutterCallsNativeDemo(),
  ),
];
