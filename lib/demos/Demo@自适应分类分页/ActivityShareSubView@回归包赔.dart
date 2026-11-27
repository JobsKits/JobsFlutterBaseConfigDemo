import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';

/// 回归包赔@3
class CategoryListPage3 extends StatefulWidget {
  final String title;
  final int index;

  const CategoryListPage3({
    super.key,
    required this.title,
    required this.index,
  });

  @override
  State<CategoryListPage3> createState() => _CategoryListPage3State();
}

class _CategoryListPage3State extends State<CategoryListPage3>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    super.build(context);
    return LegacyText(
      "回归包赔",
      style: TextStyle(
        fontSize: demoScale.font(15),
        color: JobsDemoColors.categoryContentText(context),
      ),
    );
  }
}
