import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_media_grid/jobs_media_grid.dart';
import 'package:material_ui/material_ui.dart';
import '../../../../demo_hub/ui_parity_strings.dart';
import '媒体资源.dart';

// 作用：编辑三列媒体、拖动换位或删除，并在全屏浏览图片、动图和视频。

void main() => runApp(
  const JobsDemoApp(
    home: MediaGridDemo(),
    title: '九宫格',
  ),
);

const demoDescription = '编辑三列媒体、拖动换位或删除，并在全屏浏览图片、动图和视频。';

class MediaGridDemo extends StatefulWidget {
  const MediaGridDemo({super.key});

  @override
  State<MediaGridDemo> createState() => _MediaGridDemoState();
}

class _MediaGridDemoState extends State<MediaGridDemo> {
  var items = buildDemoMedia();
  bool editing = true;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      title: Text(uiTr(context, '九宫格')),
      description: demoDescription,
    ),
    body: ListView(
      padding: EdgeInsets.all(JobsDemoScale.of(context).radius(16)),
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(uiTr(context, '编辑模式')),
          value: editing,
          onChanged: (value) => setState(() => editing = value),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${items.length} / ${JobsMediaGrid.maximumItems}'),
            TextButton(
              onPressed: editing
                  ? () => setState(() => items = buildDemoMedia())
                  : null,
              child: Text(uiTr(context, '恢复示例')),
            ),
          ],
        ),
        JobsMediaGrid(
          items: items,
          editing: editing,
          onChanged: (items) => setState(() => this.items = items),
        ),
      ],
    ),
  );
}
