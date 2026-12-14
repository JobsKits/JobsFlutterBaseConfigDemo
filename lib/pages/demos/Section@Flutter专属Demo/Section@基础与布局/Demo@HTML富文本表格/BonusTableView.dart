import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@基础与布局/Demo@HTML富文本表格/BonusRewardModel.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：用 Flutter 表格控件展示一张奖励表格。

class BonusTableView extends StatelessWidget {
  final BonusTable data;

  const BonusTableView({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: LegacyText(
            data.title,
            style: AppTextStyles.text(
              fontWeight: FontWeight.bold,
              fontSize: demoScale.font(18),
            ),
          ),
        ),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText(
          data.condition,
          style: AppTextStyles.colored(
            color: JobsDemoColors.popupText(context),
          ),
        ),
        SizedBox(
          height: demoScale.height(12),
        ),
        Table(
          border: TableBorder.all(
            color: JobsDemoColors.divider(context),
          ),
          columnWidths: const {
            0: FlexColumnWidth(2),
            1: FlexColumnWidth(1.5),
            2: FlexColumnWidth(1.5),
          },
          children: [
            TableRow(
              decoration: DemoDecorations.solid(
                JobsDemoColors.richTableHeader(context),
              ),
              children: [
                Padding(
                  padding: EdgeInsets.all(demoScale.radius(6)),
                  child: LegacyText(
                    "活动要求",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bold,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(demoScale.radius(6)),
                  child: LegacyText(
                    "总有效投注",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bold,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.all(demoScale.radius(6)),
                  child: LegacyText(
                    "赠送彩金",
                    textAlign: TextAlign.center,
                    style: AppTextStyles.bold,
                  ),
                ),
              ],
            ),
            ...data.rewards.map(
              (r) => TableRow(
                children: [
                  Padding(
                    padding: EdgeInsets.all(demoScale.radius(6)),
                    child: LegacyText(
                      data.condition,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(demoScale.radius(6)),
                    child: LegacyText(
                      r.bets,
                      textAlign: TextAlign.center,
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(demoScale.radius(6)),
                    child: LegacyText(
                      r.bonus,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(
          height: demoScale.height(8),
        ),
        LegacyText(
          "示例：${data.example}",
          style: AppTextStyles.colored(
            color: JobsDemoColors.popupSecondaryText(context),
          ),
        ),
        LegacyText(
          "申请时间：${data.applyTime}",
          style: AppTextStyles.colored(
            color: JobsDemoColors.popupSecondaryText(context),
          ),
        ),
        Divider(
          height: demoScale.height(32),
        ),
      ],
    );
  }
}
