import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';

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
      style: TextStyle(
        fontSize: demoScale.font(15),
        color: JobsDemoColors.categoryContentText(context),
      ),
    );
  }
}
