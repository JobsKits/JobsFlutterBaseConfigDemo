import '../native_channel_demo.dart';

// 作用：启动 BasicMessageChannel 示例，用消息和回复演示 Flutter 与 iOS 的双向通信。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/BasicMessageChannel/basic_message_channel.dart"

void main() => launchNativeChannelDemo(const BasicMessageChannelDemo());

class BasicMessageChannelDemo extends NativeChannelDemo {
  const BasicMessageChannelDemo({super.key})
    : super(
        kind: NativeChannelKind.basic,
      );
}
