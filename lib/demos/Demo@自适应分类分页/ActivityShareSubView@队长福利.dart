import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:flutter/widgets.dart';

/// 队长福利@4
class CategoryListPage4 extends StatefulWidget {
  final String title;
  final int index;

  const CategoryListPage4({
    super.key,
    required this.title,
    required this.index,
  });

  @override
  State<CategoryListPage4> createState() => _CategoryListPage4State();
}

class _CategoryListPage4State extends State<CategoryListPage4>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    super.build(context);
    return LegacyText(
      "队长福利",
      style: TextStyle(
        fontSize: demoScale.font(15),
        color: JobsDemoColors.categoryContentText(context),
      ),
    );
  }
}
