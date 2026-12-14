import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：提供「自适应分类分页」的 CategoryListPage2 界面与交互。

/// 超值存送礼@2
class CategoryListPage2 extends StatefulWidget {
  final String title;
  final int index;

  const CategoryListPage2({
    super.key,
    required this.title,
    required this.index,
  });

  @override
  State<CategoryListPage2> createState() => _CategoryListPage2State();
}

class _CategoryListPage2State extends State<CategoryListPage2>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    super.build(context);
    return LegacyText(
      "超值存送礼",
      style: AppTextStyles.text(
        fontSize: demoScale.font(15),
        color: JobsDemoColors.categoryContentText(context),
      ),
    );
  }
}
