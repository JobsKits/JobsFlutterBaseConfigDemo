import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/method_demo_item.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/method_type.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/delete_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/download_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/get_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/patch_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/post_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/put_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/upload_demo_page.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/demo_dio.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/demo_helpers.dart';

// 作用：列出可打开的 Dio 请求练习。

class DioDemoPage extends StatefulWidget {
  const DioDemoPage({super.key});

  @override
  State<DioDemoPage> createState() => _DioDemoPageState();
}

class _DioDemoPageState extends State<DioDemoPage> {
  final Dio _dio = DemoDio.instance;

  bool _loading = true;
  String? _errorText;
  List<MethodDemoItem> _items = [];

  @override
  void initState() {
    super.initState();
    _loadCatalog();
  }

  Future<void> _loadCatalog() async {
    setState(() {
      _loading = true;
      _errorText = null;
    });

    try {
      final response = await _dio.get('/api/methods');
      if (!mounted) {
        return;
      }
      final root = asMap(response.data);
      final data = asMap(root['data']);
      final list = asList(data['items']);

      setState(() {
        _items = list
            .map((item) => MethodDemoItem.fromJson(asMap(item)))
            .toList(
              growable: false,
            );
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _errorText = '$error';
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _openPage(MethodDemoItem item) {
    late final Widget page;
    switch (item.method) {
      case MethodType.get:
        page = GetDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.post:
        page = PostDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.put:
        page = PutDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.patch:
        page = PatchDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.delete:
        page = DeleteDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.upload:
        page = UploadDemoPage(
          dio: _dio,
          item: item,
        );
        break;
      case MethodType.download:
        page = DownloadDemoPage(
          dio: _dio,
          item: item,
        );
        break;
    }

    // push 把新路由放到当前页面上方。异步结果等目标页 pop 后才返回。
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => page,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (_errorText != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(demoScale.radius(24)),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              LegacyText('目录加载失败：$_errorText'),
              SizedBox(
                height: demoScale.height(12),
              ),
              ElevatedButton(
                onPressed: _loadCatalog,
                child: const LegacyText('重试'),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      padding: EdgeInsets.all(demoScale.radius(16)),
      itemCount: _items.length,
      separatorBuilder: (_, __) => SizedBox(
        height: demoScale.height(12),
      ),
      itemBuilder: (context, index) {
        final item = _items[index];
        return Card(
          child: ListTile(
            contentPadding: EdgeInsets.all(demoScale.radius(16)),
            title: LegacyText('${item.method.label} Demo'),
            subtitle: Padding(
              padding: EdgeInsets.only(
                top: demoScale.height(8),
              ),
              child: LegacyText('${item.path}\n${item.description}'),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => _openPage(item),
          ),
        );
      },
    );
  }
}
