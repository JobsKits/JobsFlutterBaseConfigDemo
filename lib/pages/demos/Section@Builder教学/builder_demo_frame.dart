import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：提供统一的页面外壳，让每个示例文件只关注正在学习的 Builder。

class BuilderDemoFrame extends StatelessWidget {
  const BuilderDemoFrame({
    super.key,
    required this.title,
    required this.description,
    required this.child,
  });

  final String title;
  final String description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: Text(title),
        description: description,
      ),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: scale.width(16)),
          child: child,
        ),
      ),
    );
  }
}

class BuilderDemoControls extends StatelessWidget {
  const BuilderDemoControls({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return SingleChildScrollView(
      padding: EdgeInsets.symmetric(vertical: scale.height(24)),
      child: Column(
        spacing: scale.height(12),
        children: children,
      ),
    );
  }
}
