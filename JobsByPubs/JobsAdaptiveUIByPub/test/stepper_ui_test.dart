import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/stepper_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证步骤切换、内容显示和控制按钮。

void main() {
  testWidgets(
    'iOS vertical stepper retains user callbacks and content',
    (
      tester,
    ) async {
      var current = 0;
      final events = <String>[];
      final controller = ScrollController();
      addTearDown(controller.dispose);
      final steps = [
        const material.Step(
          title: Text('步骤一'),
          state: material.StepState.complete,
          content: _Counter(),
        ),
        const material.Step(
          title: Text('步骤二'),
          state: material.StepState.error,
          content: Text('第二步内容'),
        ),
        const material.Step(
          title: Text('步骤三'),
          state: material.StepState.disabled,
          content: Text('不可用内容'),
        ),
      ];
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: SafeArea(
              child: StatefulBuilder(
                builder: (context, update) => material.Stepper(
                  currentStep: current,
                  steps: steps,
                  controller: controller,
                  onStepTapped: (index) {
                    events.add('step $index');
                    update(() => current = index);
                  },
                  onStepContinue: () => update(() => current = 1),
                  onStepCancel: () => events.add('cancel'),
                ).ui,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.byType(material.Stepper),
        findsNothing,
      );
      expect(
        find.byType(cupertino.CupertinoListTile),
        findsNWidgets(3),
      );
      expect(
        find.byIcon(cupertino.CupertinoIcons.check_mark),
        findsOneWidget,
      );
      expect(
        find.byIcon(cupertino.CupertinoIcons.exclamationmark),
        findsOneWidget,
      );
      expect(controller.hasClients, isTrue);
      expect(
        find.text('第二步内容'),
        findsNothing,
      );
      expect(
        find.text('不可用内容'),
        findsNothing,
      );

      await tester.tap(find.text('计数 0'));
      await tester.pump();
      await tester.tap(find.text('步骤三'));
      await tester.pumpAndSettle();
      expect(events, isEmpty);
      expect(current, 0);

      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(current, 1);
      expect(
        find.text('第二步内容'),
        findsOneWidget,
      );
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        events,
        ['cancel'],
      );

      await tester.tap(find.text('步骤一'));
      await tester.pumpAndSettle();
      expect(current, 0);
      expect(
        events,
        ['cancel', 'step 0'],
      );
      expect(
        find.text('计数 1'),
        findsOneWidget,
      );
      await tester.pumpWidget(const SizedBox.shrink());
    },
    variant: _iOS,
  );

  testWidgets(
    'iOS horizontal stepper passes controls details and labels',
    (
      tester,
    ) async {
      var current = 0;
      final seen = <material.ControlsDetails>[];
      await tester.pumpWidget(
        cupertino.CupertinoApp(
          home: cupertino.CupertinoPageScaffold(
            child: SafeArea(
              child: StatefulBuilder(
                builder: (context, update) => material.Stepper(
                  type: material.StepperType.horizontal,
                  steps: const [
                    material.Step(
                      title: Text('阶段一'),
                      label: Text('短提示'),
                      state: material.StepState.editing,
                      content: Text('第一阶段内容'),
                    ),
                    material.Step(
                      title: Text('阶段二'),
                      content: Text('第二阶段内容'),
                    ),
                  ],
                  currentStep: current,
                  stepIconBuilder: (index, state) =>
                      state == material.StepState.editing
                      ? const Text('编辑')
                      : null,
                  onStepTapped: (index) => update(() => current = index),
                  onStepContinue: () => update(() => current = 1),
                  controlsBuilder: (context, details) {
                    seen.add(details);
                    return cupertino.CupertinoButton(
                      onPressed: details.onStepContinue,
                      child: Text('自定义继续 ${details.stepIndex}'),
                    );
                  },
                ).ui,
              ),
            ),
          ),
        ),
      );
      expect(
        seen.last.currentStep,
        0,
      );
      expect(
        seen.last.isActive,
        isTrue,
      );
      expect(
        find.text('短提示'),
        findsOneWidget,
      );
      expect(
        find.text('编辑'),
        findsOneWidget,
      );
      expect(
        find.text('第一阶段内容'),
        findsOneWidget,
      );
      await tester.tap(find.text('自定义继续 0'));
      await tester.pumpAndSettle();
      expect(
        find.text('第二阶段内容'),
        findsOneWidget,
      );
      expect(
        seen.last.stepIndex,
        1,
      );
      expect(
        seen.last.currentStep,
        1,
      );
      expect(
        seen.last.isActive,
        isTrue,
      );
      await tester.tap(find.text('阶段一'));
      await tester.pumpAndSettle();
      expect(
        find.text('第一阶段内容'),
        findsOneWidget,
      );
    },
    variant: _iOS,
  );

  testWidgets(
    'Android retains the original Material stepper',
    (tester) async {
      final stepper = material.Stepper(
        steps: const [
          material.Step(
            title: Text('标题'),
            content: Text('内容'),
          ),
        ],
      );
      expect(
        stepper.ui,
        same(stepper),
      );
    },
    variant: _android,
  );
}

const _iOS = TargetPlatformVariant({TargetPlatform.iOS});
const _android = TargetPlatformVariant({TargetPlatform.android});

class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  var _count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => _count++),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Text('计数 $_count'),
      ),
    );
  }
}
