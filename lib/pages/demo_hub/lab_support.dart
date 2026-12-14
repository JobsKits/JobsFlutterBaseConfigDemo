import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'lab_strings.dart';

// 作用：提供实验室公共界面目录条目共用的页面容器和文案接入。

String labTr(BuildContext context, String key) {
  JobsDemoStrings.registerTranslations(labTranslations);
  return tr(context, key);
}

class LabFrame extends StatelessWidget {
  const LabFrame({
    super.key,
    required this.title,
    required this.children,
  });
  final String title;
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(labTr(context, title)),
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(20)),
      children: [
        for (final child in children)
          Padding(
            padding: EdgeInsets.only(
              bottom: JobsDemoScale.of(context).height(16),
            ),
            child: child,
          ),
      ],
    ),
  );
}

Widget labAction(
  BuildContext context,
  String title,
  VoidCallback? action,
) => FilledButton(
  onPressed: action,
  child: Text(labTr(context, title)),
);
Widget labOutput(BuildContext context, Object? output) => DecoratedBox(
  decoration: BoxDecoration(
    color: Theme.of(context).colorScheme.surfaceContainerHighest,
    borderRadius: BorderRadius.circular(JobsDemoScale.of(context).radius(8)),
  ),
  child: Padding(
    padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
    child: SelectableText(output?.toString() ?? '—'),
  ),
);
