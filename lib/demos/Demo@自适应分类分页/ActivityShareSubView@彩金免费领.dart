import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';

/// 彩金免费领@1
class CategoryListPage1 extends StatefulWidget {
  final String title;
  final int index;

  const CategoryListPage1({
    super.key,
    required this.title,
    required this.index,
  });

  @override
  State<CategoryListPage1> createState() => _CategoryListPage1State();
}

class _CategoryListPage1State extends State<CategoryListPage1>
    with AutomaticKeepAliveClientMixin {
  final List<String> _items = List.generate(30, (i) => 'Item #$i');

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    super.build(context);
    return ListView.separated(
      key: PageStorageKey('list-${widget.index}'),
      padding: EdgeInsets.symmetric(
        horizontal: demoScale.width(12),
        vertical: demoScale.height(8),
      ),
      itemBuilder: (_, i) {
        return Container(
          height: demoScale.height(56),
          alignment: Alignment.centerLeft,
          padding: EdgeInsets.symmetric(horizontal: demoScale.width(12)),
          decoration: BoxDecoration(
            color: JobsDemoColors.categoryHeader(context),
            borderRadius: BorderRadius.circular(demoScale.radius(10)),
          ),
          child: LegacyText(
            '${widget.title} - ${_items[i]}',
            style: TextStyle(
              fontSize: demoScale.font(15),
              color: JobsDemoColors.categoryContentText(context),
            ),
          ),
        );
      },
      separatorBuilder: (_, __) => SizedBox(height: demoScale.height(8)),
      itemCount: _items.length,
    );
  }
}
