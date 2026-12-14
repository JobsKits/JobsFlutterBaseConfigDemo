import '../native_channel_demo.dart';

// 作用：启动 EventChannel 示例，订阅 iOS 推送的事件，并通过方法通道打开原生场景。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/EventChannel/event_channel.dart"

void main() => launchNativeChannelDemo(const EventChannelDemo());

class EventChannelDemo extends NativeChannelDemo {
  const EventChannelDemo({super.key})
    : super(
        kind: NativeChannelKind.event,
      );
}
