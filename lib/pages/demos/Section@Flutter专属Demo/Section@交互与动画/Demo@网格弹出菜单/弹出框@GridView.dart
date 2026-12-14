import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：在网格中打开项目菜单，查看弹层触发位置与选择回调。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@交互与动画/Demo@网格弹出菜单/弹出框@GridView.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '网格弹出菜单',
);

const demoDescription = '在网格中打开项目菜单，查看弹层触发位置与选择回调。';

/// 弹出一个GridView展示会员等级和对应的优惠信息，点击按钮可以关闭弹窗
void legacyOriginalMain() => legacyCaptureApp(
  JobsGetRunner(
    const DemoPage(),
    title: 'Popup GridView Demo',
  ),
);

class DemoPage extends StatelessWidget {
  const DemoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ElevatedButton(
        onPressed: () {
          MembershipDiscountPopup.show(context);
        },
        child: const LegacyText('弹出会员优惠信息'),
      ),
    );
  }
}

class MembershipDiscountPopup extends StatelessWidget {
  const MembershipDiscountPopup({super.key});

  static final List<MemberBenefitModel> _data = [
    MemberBenefitModel(
      level: '青铜会员',
      discount: '9.8折',
      desc: '每月1张免邮券',
    ),
    MemberBenefitModel(
      level: '白银会员',
      discount: '9.5折',
      desc: '每月2张免邮券',
    ),
    MemberBenefitModel(
      level: '黄金会员',
      discount: '9.0折',
      desc: '生日双倍积分',
    ),
    MemberBenefitModel(
      level: '铂金会员',
      discount: '8.8折',
      desc: '专属客服',
    ),
    MemberBenefitModel(
      level: '钻石会员',
      discount: '8.5折',
      desc: '优先发货',
    ),
    MemberBenefitModel(
      level: '黑金会员',
      discount: '8.2折',
      desc: '全年免邮',
    ),
    MemberBenefitModel(
      level: '星耀会员',
      discount: '8.0折',
      desc: '新品抢先购',
    ),
    MemberBenefitModel(
      level: '王者会员',
      discount: '7.8折',
      desc: '专属礼包',
    ),
    MemberBenefitModel(
      level: '荣耀会员',
      discount: '7.5折',
      desc: '积分翻倍',
    ),
    MemberBenefitModel(
      level: '至尊会员',
      discount: '7.2折',
      desc: '线下活动资格',
    ),
    MemberBenefitModel(
      level: '传奇会员',
      discount: '7.0折',
      desc: '全年专享券包',
    ),
    MemberBenefitModel(
      level: '殿堂会员',
      discount: '6.8折',
      desc: '节日礼品',
    ),
    MemberBenefitModel(
      level: '皇冠会员',
      discount: '6.5折',
      desc: '专属折扣日',
    ),
    MemberBenefitModel(
      level: '尊耀会员',
      discount: '6.2折',
      desc: '新品免预约',
    ),
    MemberBenefitModel(
      level: '巅峰会员',
      discount: '6.0折',
      desc: '全渠道最高权益',
    ),
  ];

  static void show(BuildContext context) {
    showGeneralDialog(
      context: context,
      barrierLabel: 'MembershipDiscountPopup',
      barrierDismissible: true,
      barrierColor: Colors.black.withValues(
        alpha: 0.45,
      ),
      transitionDuration: const Duration(
        milliseconds: 250,
      ),
      pageBuilder:
          (
            context,
            animation,
            secondaryAnimation,
          ) {
            return const MembershipDiscountPopup();
          },
      transitionBuilder:
          (
            context,
            animation,
            secondaryAnimation,
            child,
          ) {
            final curvedAnimation = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            );

            return FadeTransition(
              opacity: curvedAnimation,
              child: ScaleTransition(
                scale: Tween<double>(
                  begin: 0.92,
                  end: 1.0,
                ).animate(curvedAnimation),
                child: child,
              ),
            );
          },
    );
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Material(
      color: Colors.transparent,
      child: SafeArea(
        minimum: EdgeInsets.all(demoScale.radius(16)),
        child: Center(
          child: Container(
            width: demoScale.width(720),
            height: demoScale.height(520),
            decoration: DemoDecorations.popupSurface(
              color: JobsDemoColors.popupSurface(context),
              scale: demoScale,
            ),
            child: Column(
              children: [
                _buildHeader(context),
                Divider(
                  height: demoScale.height(1),
                ),
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.all(demoScale.radius(12)),
                    // 网格在滚动中按需构建可见格子。布局由 gridDelegate 控制，内容由 itemBuilder 提供。
                    child: GridView.builder(
                      itemCount: _data.length,
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: demoScale.width(200),
                        mainAxisExtent: demoScale.height(160),
                        mainAxisSpacing: demoScale.height(10),
                        crossAxisSpacing: demoScale.width(10),
                      ),
                      itemBuilder: (context, index) {
                        final item = _data[index];
                        return _buildGridItem(context, item);
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    demoScale.width(16),
                    0,
                    demoScale.width(16),
                    demoScale.height(16),
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: demoScale.height(44),
                    child: ElevatedButton(
                      onPressed: () {
                        // pop 关闭当前路由。需要向上一页回传时，可把结果作为参数传入。
                        Navigator.of(context).pop();
                      },
                      child: const LegacyText('关闭'),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(
        demoScale.width(16),
        demoScale.height(16),
        demoScale.width(8),
        demoScale.height(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: LegacyText(
              '会员级别优惠信息',
              style: AppTextStyles.text(
                fontSize: demoScale.font(18),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () {
              Navigator.of(context).pop();
            },
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(BuildContext context, MemberBenefitModel item) {
    final demoScale = JobsDemoScale.of(context);
    return Container(
      decoration: DemoDecorations.outline(
        color: JobsDemoColors.popupHeader(context),
        radius: demoScale.radius(12),
        stroke: JobsDemoColors.divider(context),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: demoScale.width(8),
        vertical: demoScale.height(10),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          LegacyText(
            item.level,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.text(
              fontSize: demoScale.font(14),
              fontWeight: FontWeight.w600,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(
            height: demoScale.height(8),
          ),
          LegacyText(
            item.discount,
            style: AppTextStyles.text(
              fontSize: demoScale.font(20),
              fontWeight: FontWeight.bold,
              color: JobsDemoColors.benefitDiscount(context),
            ),
          ),
          SizedBox(
            height: demoScale.height(8),
          ),
          LegacyText(
            item.desc,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.text(
              fontSize: demoScale.font(12),
              color: JobsDemoColors.popupSecondaryText(context),
              height: 1.3,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class MemberBenefitModel {
  final String level;
  final String discount;
  final String desc;

  const MemberBenefitModel({
    required this.level,
    required this.discount,
    required this.desc,
  });
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: '弹出框@GridView',
);
