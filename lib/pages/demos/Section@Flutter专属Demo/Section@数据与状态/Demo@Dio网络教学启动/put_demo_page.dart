import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/demo_page_base.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@Dio网络教学启动/demo_helpers.dart';

// 作用：展示PUT 请求的参数、执行过程和结果。

class PutDemoPage extends MethodDemoPageBase {
  const PutDemoPage({
    super.key,
    required super.dio,
    required super.item,
  });

  @override
  State<PutDemoPage> createState() => _PutDemoPageState();
}

class _PutDemoPageState extends MethodDemoPageState<PutDemoPage> {
  @override
  Future<Response<dynamic>> performRequest({required bool triggerError}) {
    return widget.dio.put(
      triggerError ? '/api/errors/put' : '/api/put/profile',
      data: {
        'nickname': 'Jobs',
        'city': 'Bangkok',
        'email': 'jobs@example.com',
      },
    );
  }

  @override
  String buildRequestPreview({required bool triggerError}) {
    return triggerError
        ? 'PUT /api/errors/put\nbody: {"demo": true}'
        : prettyJson({
            'method': 'PUT',
            'path': '/api/put/profile',
            'body': {
              'nickname': 'Jobs',
              'city': 'Bangkok',
              'email': 'jobs@example.com',
            },
          });
  }

  @override
  Widget buildSuccessResult(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    final root = asMap(renderData);
    final data = asMap(root['data']);
    final profile = asMap(data['profile']);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LegacyText('昵称：${profile['nickname'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('城市：${profile['city'] ?? '--'}'),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText('邮箱：${profile['email'] ?? '--'}'),
      ],
    );
  }
}
