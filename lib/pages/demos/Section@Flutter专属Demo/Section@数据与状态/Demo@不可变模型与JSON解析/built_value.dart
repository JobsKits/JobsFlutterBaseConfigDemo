import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'dart:convert';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@不可变模型与JSON解析/video_item.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@不可变模型与JSON解析/serializers.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show jobsImageFrameBuilder;

// 作用：用 built_value 表达不可变模型，并在样例 JSON 与对象之间转换。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@不可变模型与JSON解析/built_value.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '不可变模型与JSON解析',
);

const demoDescription = '用 built_value 表达不可变模型，并在样例 JSON 与对象之间转换。';

// dependencies:
// # 数据处理
//   built_value: # 用于序列化/反序列化数据
//   built_value_generator: # 用于生成序列化/反序列化代码

void legacyOriginalMain() {
  legacyCaptureApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return LegacyAppBoundary(
      app: MaterialApp(
        title: 'Built Value JSON Parsing Demo',
        theme: ThemeData(
          primarySwatch: Colors.blue,
        ),
        home: const MyHomePage(),
      ),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  List<VideoItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      String jsonString = await AppJson.teachingData.load();
      final parsed = json.decode(jsonString);
      final videoList = serializers.deserializeWith(
        VideoList.serializer,
        parsed,
      );
      if (!mounted) return;
      setState(() {
        _items = videoList?.list.toList() ?? [];
      });
    } catch (e) {
      legacyDebugPrint('Error loading local JSON: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: JobsDemoAppBar(
        description: demoDescription,
        title: const LegacyText('Built Value JSON Parsing Demo'),
      ),
      // 列表按需构建可见条目。itemCount 是数量，itemBuilder 按索引提供每行。
      body: ListView.builder(
        itemCount: _items.length,
        itemBuilder: (context, index) {
          final item = _items[index];
          final avatarUrl = item.head;
          return ListTile(
            leading: CircleAvatar(
              backgroundImage: AppImages.flower,
              child: avatarUrl == null || avatarUrl.isEmpty
                  ? null
                  : ClipOval(
                      child: SizedBox.expand(
                        child: Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          frameBuilder: jobsImageFrameBuilder,
                          errorBuilder: (
                            _,
                            _,
                            _,
                          ) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
            ),
            title: LegacyText(item.title ?? 'No Title'),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LegacyText('昵称: ${item.nick_name ?? 'Unknown'}'),
                LegacyText('播放次数: ${item.play_count ?? '0'}'),
                LegacyText('点赞次数: ${item.agree_num ?? '0'}'),
              ],
            ),
            trailing: IconButton(
              icon: const Icon(Icons.play_circle_fill),
              onPressed: () {
                // 播放视频的逻辑，例如跳转到视频播放页面
              },
            ),
          );
        },
      ),
    );
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'built_value',
);
