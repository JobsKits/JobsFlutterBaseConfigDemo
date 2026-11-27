import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';

class DemoBlock extends StatelessWidget {
  const DemoBlock({super.key, required this.title, required this.child});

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
              style: TextStyle(
                fontSize: demoScale.font(18),
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: demoScale.height(12)),
            child,
          ],
        ),
      ),
    );
  }
}

class DemoTextBox extends StatelessWidget {
  const DemoTextBox(this.text, {super.key});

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
  const DemoErrorView({super.key, required this.errorText, this.errorBody});

  final String errorText;
  final Object? errorBody;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(demoScale.radius(12)),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(demoScale.radius(12)),
        border: Border.all(color: Colors.red.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LegacyText(errorText),
          if (errorBody != null) ...[
            SizedBox(height: demoScale.height(12)),
            LegacyText(
              '$errorBody',
              style: const TextStyle(fontFamily: 'monospace'),
            ),
          ],
        ],
      ),
    );
  }
}
