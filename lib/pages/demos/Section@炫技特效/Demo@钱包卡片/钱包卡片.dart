import 'package:material_ui/material_ui.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：切换不同钱包卡片，观察卡片选择状态和所显示的余额如何更新。
// 独立运行：flutter run -t "lib/pages/demos/Section@炫技特效/Demo@钱包卡片/钱包卡片.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

void main() => runApp(
  const JobsDemoApp(
    home: WalletCardsDemo(),
  ),
);

const parallelWalletCardsDescription = '切换不同钱包卡片，观察卡片选择状态和所显示的余额如何更新。';

class WalletCardsDemo extends StatefulWidget {
  const WalletCardsDemo({super.key});
  @override
  State<WalletCardsDemo> createState() => _WalletCardsDemoState();
}

class _WalletCardsDemoState extends State<WalletCardsDemo> {
  int _index = 0;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: JobsDemoAppBar(
      description: parallelWalletCardsDescription,
      title: Text(tr(context, '钱包卡片')),
    ),
    // LayoutBuilder 把父组件给的 constraints 交给 builder，便于按当前位置可用尺寸布局。
    body: LayoutBuilder(
      builder: (context, constraints) {
        final demoScale = JobsDemoScale.of(context);
        final width = (constraints.maxWidth - demoScale.width(40)).clamp(
          0.0,
          demoScale.width(440),
        );
        final cardHeight =
            demoScale.height(210) *
            (MediaQuery.textScalerOf(context).scale(16) / 16).clamp(1.0, 2.0);
        return ListView(
          padding: EdgeInsets.all(demoScale.radius(20)),
          children: [
            SizedBox(
              height: cardHeight + demoScale.height(100),
              child: Center(
                child: SizedBox(
                  width: width,
                  height: cardHeight + demoScale.height(90),
                  child: Stack(
                    children: [
                      for (int position = 2; position >= 0; position--)
                        AnimatedPositioned(
                          key: ValueKey((_index + position) % 3),
                          duration: const Duration(
                            milliseconds: 350,
                          ),
                          curve: Curves.easeOutCubic,
                          top: position * demoScale.height(30),
                          left: position * demoScale.width(10),
                          right: position * demoScale.width(10),
                          // GestureDetector 识别点击和拖动。按需要提供回调，子组件负责画内容。
                          child: GestureDetector(
                            onTap: () => setState(
                              () => _index = (_index + position) % 3,
                            ),
                            onHorizontalDragEnd: (_) =>
                                setState(() => _index = (_index + 1) % 3),
                            child: Card(
                              elevation: demoScale.radius(6 - position),
                              color: Theme.of(context)
                                  .colorScheme
                                  .primaryContainer,
                              child: SizedBox(
                                height: cardHeight,
                                child: Padding(
                                  padding: EdgeInsets.all(demoScale.radius(24)),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'JOBS / ${(_index + position) % 3 + 1}',
                                        style: AppTextStyles.text(
                                          fontWeight: FontWeight.w700,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer,
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        tr(context, '余额'),
                                        style: AppTextStyles.colored(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer,
                                        ),
                                      ),
                                      FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          '${[1200, 8400, 360][(_index + position) % 3]}.00',
                                          style: Theme.of(context)
                                              .textTheme
                                              .displaySmall
                                              ?.copyWith(
                                                color: Theme.of(context)
                                                    .colorScheme
                                                    .onPrimaryContainer,
                                              ),
                                        ),
                                      ),
                                      SizedBox(
                                        height: demoScale.height(8),
                                      ),
                                      Text(
                                        '••••  ${[1688, 3366, 8899][(_index + position) % 3]}',
                                        style: AppTextStyles.colored(
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onPrimaryContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            Text(
              '${_index + 1} / 3',
              textAlign: TextAlign.center,
            ),
            SizedBox(
              height: demoScale.height(20),
            ),
            FilledButton(
              onPressed: () => setState(() => _index = (_index + 1) % 3),
              child: Text(tr(context, '切换卡片')),
            ),
          ],
        );
      },
    ),
  );
}
