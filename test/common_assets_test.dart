import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jobs_flutter_base_config/commons/demo.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@功能Demo/Demo@第三方字体/Google_fonts_demo.dart'
    as fonts;
import 'package:shared_preferences/shared_preferences.dart';

// 作用：核对公共资源对象与打包清单，并验证字体预览切换。

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    '公共资源对象与实际打包清单一致',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      for (final image in [
        AppImages.homeLogo,
        AppImages.debugPanelButton,
        AppImages.flower,
        ...AppImages.carousel,
        AppImages.welcome,
        AppImages.welcomeAnimation,
        AppVideos.welcome.poster,
      ]) {
        expect(
          manifest.listAssets(),
          contains(image.assetName),
        );
      }
      expect(
        manifest.listAssets(),
        contains(AppVideos.welcome.path),
      );
      expect(
        jsonDecode(await AppJson.teachingData.load()),
        isNotNull,
      );
      expect(
        jsonDecode(await AppJson.signatureAnimation.load()),
        isA<Map>(),
      );

      final fontManifest = jsonDecode(
        await rootBundle.loadString('FontManifest.json'),
      ) as List<dynamic>;
      final bundledFamilies = fontManifest.map((entry) => entry['family']);
      expect(
        bundledFamilies,
        containsAll([
          AppFonts.akrobatBold.fontFamily,
          AppFonts.proximaNovaBold.fontFamily,
        ]),
      );
    },
  );

  testWidgets(
    '字体 Demo 的 main 可启动，选择字体会更新样文',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      await tester.pumpWidget(const SizedBox.shrink());
      fonts.main();
      await tester.pump();
      await tester.pumpAndSettle();

      final preview = find.byKey(const ValueKey('local-font-preview'));
      expect(preview, findsOneWidget);

      await tester.tap(find.widgetWithText(ChoiceChip, 'Akrobat'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(preview).style?.fontFamily,
        AppFonts.akrobatBold.fontFamily,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'Proxima Nova'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(preview).style?.fontFamily,
        AppFonts.proximaNovaBold.fontFamily,
      );

      await tester.tap(find.widgetWithText(ChoiceChip, 'System'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(preview).style?.fontFamily,
        isNot(AppFonts.proximaNovaBold.fontFamily),
      );
      await tester.pumpWidget(const SizedBox.shrink());
      expect(
        tester.takeException(),
        isNull,
      );
    },
  );
}
