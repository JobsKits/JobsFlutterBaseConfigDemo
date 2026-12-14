import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';

// 作用：用本地模拟响应演示 JobsIconfontImage。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Jobs封装控件/Demo@图标图片封装用法/JobsIconfontImage_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'JobsIconfontImage',
    home: JobsIconfontImageDemo(),
  ),
);

const iconfontImageDescription =
    '用本地模拟响应演示 JobsIconfontImage。加载失败后保留随应用打包的图标，点击重试可以再次执行加载。';

class JobsIconfontImageDemo extends StatefulWidget {
  const JobsIconfontImageDemo({super.key});

  @override
  State<JobsIconfontImageDemo> createState() => _JobsIconfontImageDemoState();
}

class _JobsIconfontImageDemoState extends State<JobsIconfontImageDemo> {
  final _offlineCache = JobsIconfontCache(
    clientFactory: () => MockClient((_) async => http.Response('', 503)),
  );
  int _request = 1;
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('JobsIconfontImage'),
        description: iconfontImageDescription,
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            JobsIconfontImage(
              key: const ValueKey('iconfont-preview'), // 保留图片控件的身份。
              asset: JobsIconfontAsset.logo, // 指定图片及其随包本地资源。
              cache: _offlineCache, // 注入始终返回本地模拟响应的缓存实例。
              width: scale.width(112), // 设置图片显示区域的宽度。
              height: scale.height(112), // 设置图片显示区域的高度。
              fit: BoxFit.contain, // 以原宽高比完整显示图片。
              onResult: (_) => setState(() => _failed = false), // 加载成功时通知调用方。
              onError: () => setState(() => _failed = true), // 加载失败时通知调用方。
              refreshToken: _request, // 值变化时重试，正值直接执行加载。
            ),
            SizedBox(
              height: scale.height(16),
            ),
            if (_failed)
              OutlinedButton(
                onPressed: () => setState(() {
                  _request++;
                  _failed = false;
                }),
                child: Text(tr(context, '重新加载')),
              ),
          ],
        ),
      ),
    );
  }
}
