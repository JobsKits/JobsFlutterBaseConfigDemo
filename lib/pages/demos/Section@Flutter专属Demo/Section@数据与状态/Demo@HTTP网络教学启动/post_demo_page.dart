import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScaledNumber;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_helpers.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_http.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@数据与状态/Demo@HTTP网络教学启动/demo_page_base.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：展示POST 请求的参数、执行过程和结果。

class PostDemoPage extends MethodDemoPageBase {
  const PostDemoPage({
    super.key,
    required super.client,
    required super.item,
  });

  @override
  State<PostDemoPage> createState() => _PostDemoPageState();
}

class _PostDemoPageState extends MethodDemoPageState<PostDemoPage> {
  @override
  Future<DemoHttpResponse> performRequest({required bool triggerError}) {
    return widget.client.postJson(
      triggerError ? '/api/errors/post' : '/api/post/orders',
      body: {
        'pageNo': 1,
        'pageSize': 10,
        'filters': {
          'status': ['paid', 'shipped'],
          'keyword': 'demo',
          'priceRange': {
            'min': 100,
            'max': 5000,
          },
        },
        'clientInfo': {
          'platform': 'flutter',
          'version': '1.0.0',
        },
      },
    );
  }

  @override
  String buildRequestPreview({required bool triggerError}) {
    return triggerError
        ? 'POST /api/errors/post\nbody: {"demo": true}'
        : prettyJson({
            'method': 'POST',
            'path': '/api/post/orders',
            'body': {
              'pageNo': 1,
              'pageSize': 10,
              'filters': {
                'status': ['paid', 'shipped'],
                'keyword': 'demo',
                'priceRange': {
                  'min': 100,
                  'max': 5000,
                },
              },
              'clientInfo': {
                'platform': 'flutter',
                'version': '1.0.0',
              },
            },
          });
  }

  @override
  Widget buildSuccessResult(BuildContext context) {
    final root = asMap(renderData);
    final data = asMap(root['data']);
    final records = asList(data['records']);

    return Column(
      children: records
          .map((item) => _buildOrderCard(asMap(item)))
          .toList(
            growable: false,
          ),
    );
  }

  Widget _buildOrderCard(Map<String, dynamic> item) {
    final user = asMap(item['user']);
    final address = asMap(user['address']);
    final summary = asMap(item['summary']);
    final products = asList(item['products'])
        .map((e) => asMap(e))
        .toList(
          growable: false,
        );
    final tags = asList(item['tags']).map((e) => '$e').join('、');

    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        bottom: 12.dh,
      ),
      padding: EdgeInsets.all(12.dr),
      decoration: DemoDecorations.postPreviewOutline(12.dr),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          LegacyText(
            '订单号：${item['orderNo'] ?? '--'}',
            style: AppTextStyles.bold,
          ),
          SizedBox(
            height: 6.dh,
          ),
          LegacyText('用户：${user['name'] ?? '--'}（${user['phone'] ?? '--'}）'),
          LegacyText(
            '地址：${address['province'] ?? ''}${address['city'] ?? ''}${address['detail'] ?? ''}',
          ),
          LegacyText('状态：${summary['statusText'] ?? '--'}'),
          LegacyText('总价：¥${summary['finalAmount'] ?? '--'}'),
          LegacyText('标签：$tags'),
          SizedBox(
            height: 8.dh,
          ),
          const LegacyText(
            '商品列表：',
            style: AppTextStyles.semibold,
          ),
          SizedBox(
            height: 4.dh,
          ),
          ...products.map(
            (product) => Padding(
              padding: EdgeInsets.only(
                bottom: 4.dh,
              ),
              child: LegacyText(
                '- ${product['name']} x${product['count']} / SKU: ${product['sku']} / ¥${product['price']}',
              ),
            ),
          ),
        ],
      ),
    );
  }
}
