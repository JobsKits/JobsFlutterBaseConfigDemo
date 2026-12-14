import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'extra_strings.dart';

// 作用：提供补充示例目录条目共用的页面容器和文案接入。

String extraTr(BuildContext context, String key) {
  JobsDemoStrings.registerTranslations(extraTranslations);
  return tr(context, key);
}

class ExtraFrame extends StatelessWidget {
  const ExtraFrame({
    super.key,
    required this.title,
    required this.children,
  });
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(extraTr(context, title)),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
      children: [
        for (final child in children)
          Padding(
            padding: EdgeInsets.only(
              bottom: JobsDemoScale.of(context).height(12),
            ),
            child: child,
          ),
      ],
    ),
  );
}
