import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@富文本／普通文本处理/Demo@段落富文本与交互/attributed_model.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@富文本／普通文本处理/Demo@段落富文本与交互/attributed_text_view.dart';
import 'package:material_ui/material_ui.dart';

// 作用：演示 AttributedTextView 将本地文字块排列在一段文字中，点按用户标签显示本地交互提示。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@富文本交互块封装用法/AttributedTextView_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'AttributedTextView',
    home: AttributedTextViewTeachingDemo(),
  ),
);

const demoDescription = '演示 AttributedTextView 将本地文字块排列在一段文字中，点按用户标签显示本地交互提示。';

class AttributedTextViewTeachingDemo extends StatelessWidget {
  const AttributedTextViewTeachingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);

    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('AttributedTextView'),
        description: demoDescription,
      ),
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(scale.width(16)),
          child: AttributedTextView(
            key: const ValueKey('mention-text'), // 标识富文本实例。
            blocks: [
              AttributedBlock(
                text: '@Flutter', // 标签文字。
                style: const AttributedStyle(
                  color: null, // 留空时读取当前主题文字颜色。
                  bold: true, // 加粗标签。
                  italic: false, // 是否使用斜体。
                  underline: true, // 显示下划线提醒可点击。
                  fontSize: 18, // 设计字号，由控件内部应用比例尺。
                ), // 当前文字块的样式。
                action: AttributedAction(
                  type: AttributedActionType.mention,
                  value: 'Flutter',
                ), // 点击后触发本地提示。
                isImage: false, // 按文字块解析。
                imageUrl: null, // 本例不需要网络图片。
              ),
              const AttributedBlock(
                text: ' · Widget notes',
              ),
            ], // 按顺序排版的本地文字块。
          ),
        ),
      ),
    );
  }
}
