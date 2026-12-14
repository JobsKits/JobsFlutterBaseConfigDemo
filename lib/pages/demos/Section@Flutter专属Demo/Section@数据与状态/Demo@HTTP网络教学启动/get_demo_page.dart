import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_helpers.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_http.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_page_base.dart';

// 作用：展示GET 请求的参数、执行过程和结果。

class GetDemoPage extends MethodDemoPageBase {
  const GetDemoPage({
    super.key,
    required super.client,
    required super.item,
  });

  @override
  State<GetDemoPage> createState() => _GetDemoPageState();
}

class _GetDemoPageState extends MethodDemoPageState<GetDemoPage> {
  @override
  Future<DemoHttpResponse> performRequest({required bool triggerError}) {
    return widget.client.getJson(
      triggerError ? '/api/errors/get' : '/api/get/dashboard',
      queryParameters: triggerError
          ? null
          : {
              'tab': 'overview',
              'client': 'flutter-demo',
            },
    );
  }

  @override
  String buildRequestPreview({required bool triggerError}) {
    return triggerError
        ? 'GET /api/errors/get'
        : 'GET /api/get/dashboard?tab=overview&client=flutter-demo';
  }

  @override
  Widget buildSuccessResult(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final root = asMap(renderData);
    final data = asMap(root['data']);
    final profile = asMap(data['profile']);
    final membership = asMap(profile['membership']);
    final stats = asMap(data['stats']);
    final actions = asList(data['quickActions']).map((e) => '$e').join('、');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LegacyText('页面标题：${data['pageTitle'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('欢迎语：${data['welcomeText'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('昵称：${profile['nickname'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('城市：${profile['city'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('会员等级：${membership['level'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText(
          '统计：订单 ${stats['orderCount'] ?? '--'}，待支付 ${stats['pendingCount'] ?? '--'}，总金额 ${stats['totalAmount'] ?? '--'}',
        ),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('快捷入口：$actions'),
      ],
    );
  }
}
