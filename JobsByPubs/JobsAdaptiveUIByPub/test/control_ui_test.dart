import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/control_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证常见按钮、选择控件、输入框和进度控件的适配。

void main() {
  testWidgets(
    'iOS 的设置行和切换按钮保留整行与单项操作',
    (tester) async {
      bool? wifi;
      bool? permission = true;
      int? rating;
      int? toggle;
      await _pumpControls(
        tester,
        [
          material.SwitchListTile(
            value: false,
            title: const Text('无线网络'),
            onChanged: (value) => wifi = value,
          ).ui,
          material.CheckboxListTile(
            value: true,
            tristate: true,
            title: const Text('系统权限'),
            onChanged: (value) => permission = value,
          ).ui,
          RadioGroup<int>(
            groupValue: 1,
            onChanged: (value) => rating = value,
            child: const material.RadioListTile(
              value: 2,
              title: Text('评价'),
            ).ui,
          ),
          material.ToggleButtons(
            isSelected: const [true, true],
            children: const [Text('一'), Text('二')],
            onPressed: (index) => toggle = index,
          ).ui,
        ],
      );

      expect(
        find.byType(cupertino.CupertinoListTile),
        findsNWidgets(3),
      );
      await tester.tap(find.text('无线网络'));
      await tester.tap(find.text('系统权限'));
      await tester.tap(find.text('评价'));
      await tester.tap(find.text('二'));
      expect(wifi, isTrue);
      expect(permission, isNull);
      expect(rating, 2);
      expect(toggle, 1);
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    '同平台的控件保持原实例',
    (tester) async {
      const ios = cupertino.CupertinoButton(
        onPressed: null,
        child: Text('iOS'),
      );
      const android = material.FilledButton(
        onPressed: null,
        child: Text('Android'),
      );
      if (defaultTargetPlatform == TargetPlatform.iOS) {
        expect(
          ios.ui,
          same(ios),
        );
      } else {
        expect(
          android.ui,
          same(android),
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'iOS 的 Material 控件保留动作及可空的复选状态',
    (tester) async {
      var buttonTaps = 0;
      var iconTaps = 0;
      bool? switchValue;
      bool? checkValue = true;
      await _pumpControls(
        tester,
        [
          material.FilledButton(
            onPressed: () => buttonTaps++,
            child: const Text('继续'),
          ).ui,
          material.IconButton(
            icon: const Text('打开'),
            onPressed: () => iconTaps++,
          ).ui,
          material.Switch(
            value: false,
            onChanged: (value) => switchValue = value,
          ).ui,
          material.Checkbox(
            value: true,
            tristate: true,
            onChanged: (value) => checkValue = value,
          ).ui,
        ],
      );

      expect(
        find.byType(cupertino.CupertinoButton),
        findsNWidgets(2),
      );
      await tester.tap(find.text('继续'));
      await tester.tap(find.text('打开'));
      await tester.tap(find.byType(cupertino.CupertinoSwitch));
      await tester.tap(find.byType(cupertino.CupertinoCheckbox));
      expect(buttonTaps, 1);
      expect(iconTaps, 1);
      expect(switchValue, isTrue);
      expect(checkValue, isNull);
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android 的 Cupertino 控件保留动作和值',
    (tester) async {
      var buttonTaps = 0;
      bool? switchValue;
      bool? checkValue;
      await _pumpControls(
        tester,
        [
          cupertino.CupertinoButton.filled(
            onPressed: () => buttonTaps++,
            child: const Text('保存'),
          ).ui,
          cupertino.CupertinoSwitch(
            value: false,
            onChanged: (value) => switchValue = value,
          ).ui,
          cupertino.CupertinoCheckbox(
            value: false,
            onChanged: (value) => checkValue = value,
          ).ui,
          const cupertino.CupertinoLinearActivityIndicator(
            progress: 0.4,
          ).ui,
        ],
      );

      await tester.tap(find.byType(material.FilledButton));
      await tester.tap(find.byType(material.Switch));
      await tester.tap(find.byType(material.Checkbox));
      expect(buttonTaps, 1);
      expect(switchValue, isTrue);
      expect(checkValue, isTrue);
      expect(
        tester
            .widget<material.LinearProgressIndicator>(
              find.byType(material.LinearProgressIndicator),
            )
            .value,
        0.4,
      );
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets(
      '输入适配保留控制器、文本回调和选中值（${platform.name}）',
      (tester) async {
        final controller = TextEditingController(
          text: '已有文字',
        );
        addTearDown(controller.dispose);
        String? text;
        String? selected;
        await _pumpControls(
          tester,
          [
            if (platform == TargetPlatform.iOS)
              material.TextField(
                controller: controller,
                onChanged: (value) => text = value,
                decoration: const material.InputDecoration(
                  hintText: '请输入',
                ),
              ).ui
            else
              cupertino.CupertinoTextField(
                controller: controller,
                onChanged: (value) => text = value,
                placeholder: '请输入',
              ).ui,
            if (platform == TargetPlatform.iOS)
              RadioGroup<String>(
                groupValue: 'first',
                onChanged: (value) => selected = value,
                child: material.Radio(
                  value: 'second',
                ).ui,
              )
            else
              RadioGroup<String>(
                groupValue: 'first',
                onChanged: (value) => selected = value,
                child: cupertino.CupertinoRadio(
                  value: 'second',
                ).ui,
              ),
          ],
        );

        final editor = find.byType(
          platform == TargetPlatform.iOS
              ? cupertino.CupertinoTextField
              : material.TextField,
        );
        expect(editor, findsOneWidget);
        await tester.enterText(editor, '修改文字');
        await tester.tap(
          find.byType(
            platform == TargetPlatform.iOS
                ? cupertino.CupertinoRadio<String>
                : material.Radio<String>,
          ),
        );
        expect(controller.text, '修改文字');
        expect(text, '修改文字');
        expect(selected, 'second');
        await tester.pumpWidget(const SizedBox.shrink());
        expect(
          tester.takeException(),
          isNull,
        );
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  testWidgets(
    'iOS 的 Material 分段保留多选、全选撤回及禁用项',
    (tester) async {
      Set<int> selected = {1};
      await _pumpControls(
        tester,
        [
          StatefulBuilder(
            builder: (context, setState) => material.SegmentedButton(
              segments: const [
                material.ButtonSegment(
                  value: 1,
                  label: Text('甲'),
                ),
                material.ButtonSegment(
                  value: 2,
                  label: Text('乙'),
                ),
                material.ButtonSegment(
                  value: 3,
                  label: Text('丙'),
                  enabled: false,
                ),
              ],
              selected: selected,
              multiSelectionEnabled: true,
              emptySelectionAllowed: true,
              onSelectionChanged: (next) => setState(() => selected = next),
            ).ui,
          ),
        ],
      );

      expect(
        find.byType(cupertino.CupertinoButton),
        findsNWidgets(3),
      );
      await tester.tap(find.text('乙'));
      await tester.pumpAndSettle();
      expect(
        selected,
        {1, 2},
      );
      await tester.tap(find.text('丙'));
      await tester.pumpAndSettle();
      expect(
        selected,
        {1, 2},
      );
      await tester.tap(find.text('甲'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('乙'));
      await tester.pumpAndSettle();
      expect(selected, isEmpty);
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'Android 的 Cupertino 分段交付对象值',
    (tester) async {
      String? selected;
      await _pumpControls(
        tester,
        [
          cupertino.CupertinoSlidingSegmentedControl<String>(
            children: const {
              'first': Text('甲'),
              'second': Text('乙'),
            },
            groupValue: 'first',
            onValueChanged: (next) => selected = next,
          ).ui,
        ],
      );

      expect(
        find.byType(material.SegmentedButton<String>),
        findsOneWidget,
      );
      await tester.tap(find.text('乙'));
      expect(selected, 'second');
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'iOS 保留 Slider 范围与可读取的确定进度',
    (tester) async {
      final changed = <double>[];
      await _pumpControls(
        tester,
        [
          material.Slider(
            value: 10,
            min: 5,
            max: 15,
            divisions: 10,
            onChanged: changed.add,
          ).ui,
          const material.CircularProgressIndicator(
            value: 0.6,
            semanticsLabel: '加载进度',
          ).ui,
        ],
      );
      final slider = find.byType(cupertino.CupertinoSlider);
      final control = tester.widget<cupertino.CupertinoSlider>(slider);
      expect(control.min, 5);
      expect(control.max, 15);
      expect(control.divisions, 10);
      expect(control.onChanged, changed.add);
      final progress = tester.widget<cupertino.CupertinoActivityIndicator>(
        find.byType(cupertino.CupertinoActivityIndicator),
      );
      expect(progress.animating, isFalse);
      expect(progress.progress, 0.6);
      expect(
        tester.takeException(),
        isNull,
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    'iOS 为扩展浮动按钮换肤并保留标签、Hero 与点击',
    (tester) async {
      const tint = Color(0xff146955);
      var taps = 0;
      final source = material.FloatingActionButton.extended(
        heroTag: 'create',
        tooltip: '添加记录',
        icon: const Icon(material.Icons.add),
        onPressed: () => taps++,
        label: const Text('添加'),
      );
      await _pumpControls(
        tester,
        [
          cupertino.CupertinoTheme(
            data: const cupertino.CupertinoThemeData(
              primaryColor: tint,
            ),
            child: source.ui,
          ),
        ],
      );

      final rendered = tester.widget<material.RawMaterialButton>(
        find.byType(material.RawMaterialButton),
      );
      expect(rendered.fillColor, tint);
      expect(rendered.elevation, 0);
      expect(
        rendered.shape,
        const StadiumBorder(),
      );
      expect(
        find.byTooltip('添加记录'),
        findsOneWidget,
      );
      expect(
        find.byWidgetPredicate(
          (widget) => widget is Hero && widget.tag == 'create',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('添加'));
      expect(taps, 1);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets(
    '没有可等价映射的设置保留源控件',
    (tester) async {
      const slider = material.Slider(
        value: 0.4,
        secondaryTrackValue: 0.8,
        onChanged: null,
      );
      const progress = material.LinearProgressIndicator();
      const input = material.TextField(
        decoration: material.InputDecoration(
          errorText: '错误提示',
        ),
      );
      expect(
        slider.ui,
        same(slider),
      );
      expect(
        progress.ui,
        same(progress),
      );
      expect(
        input.ui,
        same(input),
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );
}

Future<void> _pumpControls(WidgetTester tester, List<Widget> controls) {
  return tester.pumpWidget(
    material.MaterialApp(
      home: material.Scaffold(
        body: Center(
          child: SizedBox(
            width: 300,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: controls,
            ),
          ),
        ),
      ),
    ),
  );
}
