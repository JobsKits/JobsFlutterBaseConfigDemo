import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_adaptive_ui/src/form_ui.dart';
import 'package:material_ui/material_ui.dart' as material;

// 作用：验证表单适配后的输入、校验和搜索。

void main() {
  for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
    testWidgets(
      '跨平台表单保存、校验、重置和控制器同步（${platform.name}）',
      (tester) async {
        final formKey = GlobalKey<FormState>();
        final fieldKey = GlobalKey<FormFieldState<String>>();
        final controller = TextEditingController(
          text: '初始值',
        );
        String? saved;
        String? lastChange;
        String? submitted;
        final field = JobsAdaptiveTextFormField(
          key: fieldKey,
          controller: controller,
          prefix: const Text('账号'),
          placeholder: '填写账号',
          obscureText: true,
          onChanged: (value) => lastChange = value,
          onFieldSubmitted: (value) => submitted = value,
          validator: (value) => value?.isEmpty == true ? '必填' : null,
          onSaved: (value) => saved = value,
        ).ui;

        await _pump(
          tester,
          Form(
            key: formKey,
            child: field,
          ),
        );
        expect(
          field,
          platform == TargetPlatform.iOS
              ? isA<cupertino.CupertinoTextFormFieldRow>()
              : isA<material.TextFormField>(),
        );
        expect(
          tester.widget<EditableText>(find.byType(EditableText)).obscureText,
          isTrue,
        );
        final editor = find.byType(
          platform == TargetPlatform.iOS
              ? cupertino.CupertinoTextField
              : material.TextField,
        );
        await tester.enterText(editor, '');
        expect(
          formKey.currentState!.validate(),
          isFalse,
        );
        await tester.pump();
        expect(
          find.text('必填'),
          findsOneWidget,
        );

        await tester.enterText(editor, '新输入');
        await tester.testTextInput.receiveAction(TextInputAction.done);
        await tester.pump();
        expect(
          formKey.currentState!.validate(),
          isTrue,
        );
        formKey.currentState!.save();
        expect(saved, '新输入');
        expect(submitted, '新输入');

        controller.text = '外部更新';
        expect(
          fieldKey.currentState!.value,
          '外部更新',
        );
        formKey.currentState!.reset();
        await tester.pump();
        expect(lastChange, '初始值');
        expect(controller.text, '初始值');
        expect(
          find.text('必填'),
          findsNothing,
        );
        await tester.pump(
          const Duration(
            seconds: 1,
          ),
        );
        await tester.pumpWidget(const SizedBox.shrink());
        controller.dispose();
      },
      variant: TargetPlatformVariant.only(platform),
    );
  }

  testWidgets(
    '不透明的现成表单保留遮罩和已注册的字段',
    (tester) async {
      final materialField = material.TextFormField(
        obscureText: true,
      );
      final cupertinoField = cupertino.CupertinoTextFormFieldRow(
        obscureText: true,
      );
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      await _pump(
        tester,
        ios ? materialField.ui : cupertinoField.ui,
      );
      expect(
        find.byWidget(ios ? materialField : cupertinoField),
        findsOneWidget,
      );
      expect(
        tester.widget<EditableText>(find.byType(EditableText)).obscureText,
        isTrue,
      );
      final decoration = tester
          .widget<material.InputDecorator>(
            find.byType(material.InputDecorator).first,
          )
          .decoration;
      if (ios) {
        expect(decoration.filled, isTrue);
        expect(
          decoration.enabledBorder,
          isA<material.OutlineInputBorder>(),
        );
      }
    },
    variant: const TargetPlatformVariant({
      TargetPlatform.iOS,
      TargetPlatform.android,
    }),
  );

  testWidgets(
    'Android 搜索保留外部控制器、清除语义和提交',
    (tester) async {
      final controller = TextEditingController(
        text: '起始值',
      );
      final changed = <String>[];
      String? submitted;
      await _pump(
        tester,
        cupertino.CupertinoSearchTextField(
          controller: controller,
          onChanged: changed.add,
          onSubmitted: (value) => submitted = value,
        ).ui,
      );

      final editor = find.byType(material.TextField);
      expect(
        find.byType(cupertino.CupertinoSearchTextField),
        findsNothing,
      );
      expect(
        tester.widget<material.TextField>(editor).textInputAction,
        TextInputAction.search,
      );
      await tester.tap(find.byIcon(material.Icons.close));
      await tester.pump();
      expect(controller.text, isEmpty);
      expect(
        changed,
        [''],
      );
      expect(
        find.byIcon(material.Icons.close),
        findsNothing,
      );

      await tester.enterText(editor, '查询');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await tester.pump();
      expect(controller.text, '查询');
      expect(submitted, '查询');
      await tester.pumpWidget(const SizedBox.shrink());
      controller.dispose();
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Android 搜索保留本地输入状态和自定义后缀动作',
    (tester) async {
      var suffixTaps = 0;
      await _pump(
        tester,
        cupertino.CupertinoSearchTextField(
          restorationId: 'search',
          suffixMode: cupertino.OverlayVisibilityMode.always,
          onSuffixTap: () => suffixTaps++,
        ).ui,
      );
      final editor = find.byType(material.TextField);
      await tester.enterText(editor, '恢复我');
      await tester.pump();
      await tester.restartAndRestore();
      await tester.pump();
      expect(
        tester.widget<material.TextField>(editor).controller!.text,
        '恢复我',
      );
      await tester.tap(find.byIcon(material.Icons.close));
      expect(suffixTaps, 1);
      expect(
        tester.widget<material.TextField>(editor).controller!.text,
        '恢复我',
      );
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );

  testWidgets(
    'Cupertino 表单段在 Android 保留标题、错误、辅助说明与内容',
    (tester) async {
      await _pump(
        tester,
        cupertino.CupertinoFormSection.insetGrouped(
          header: const Text('网络'),
          footer: const Text('选填'),
          children: const [
            cupertino.CupertinoFormRow(
              prefix: Text('代理'),
              helper: Text('填写域名'),
              error: Text('格式有误'),
              child: cupertino.CupertinoSearchTextField(),
            ),
          ],
        ).ui,
      );
      expect(
        find.byType(material.Card),
        findsOneWidget,
      );
      expect(
        find.byType(material.TextField),
        findsOneWidget,
      );
      expect(
        find.byType(cupertino.CupertinoFormRow),
        findsNothing,
      );
      for (final label in ['网络', '选填', '代理', '填写域名', '格式有误']) {
        expect(
          find.text(label),
          findsOneWidget,
        );
      }
    },
    variant: TargetPlatformVariant.only(TargetPlatform.android),
  );
}

Future<void> _pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  material.MaterialApp(
    restorationScopeId: 'root',
    home: material.Scaffold(
      body: Center(
        child: SizedBox(
          width: 360,
          child: child,
        ),
      ),
    ),
  ),
);
