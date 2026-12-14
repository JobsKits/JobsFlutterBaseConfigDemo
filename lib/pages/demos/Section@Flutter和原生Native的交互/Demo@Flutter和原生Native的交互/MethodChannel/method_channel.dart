import '../native_channel_demo.dart';

// 作用：启动 MethodChannel 示例，按方法名发出原生调用并接收结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter和原生Native的交互/Demo@Flutter和原生Native的交互/MethodChannel/method_channel.dart"

void main() => launchNativeChannelDemo(const MethodChannelDemo());

class MethodChannelDemo extends NativeChannelDemo {
  const MethodChannelDemo({super.key})
    : super(
        kind: NativeChannelKind.method,
      );
}
