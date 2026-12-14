import 'package:jobs_flutter_base_config/commons/index.dart' show AppFonts;
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供网络示例的响应面板、标题等共用组件。

class DemoBlock extends StatelessWidget {
  const DemoBlock({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Card(
      child: Padding(
        padding: EdgeInsets.all(demoScale.radius(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            LegacyText(
              title,
              style: AppTextStyles.text(
                fontSize: demoScale.font(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: demoScale.height(12),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

class DemoTextBox extends StatelessWidget {
  const DemoTextBox(
    this.text, {
    super.key,
  });

  final String text;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(demoScale.radius(12)),
      color: Colors.black12,
      child: LegacyText(text),
    );
  }
}

class DemoErrorView extends StatelessWidget {
  const DemoErrorView({
    super.key,
    required this.errorText,
    this.errorBody,
  });

  final String errorText;
  final Object? errorBody;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(demoScale.radius(12)),
      decoration: DemoDecorations.networkError(demoScale),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LegacyText(errorText),
          if (errorBody != null) ...[
            SizedBox(
              height: demoScale.height(12),
            ),
            LegacyText(
              '$errorBody',
              style: AppFonts.monospace,
            ),
          ],
        ],
      ),
    );
  }
}
