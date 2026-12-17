import 'dart:async';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:jobs_flutter_base_config/commons/bindings/index.dart';
import 'package:jobs_flutter_base_config/commons/services/index.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@Flutter专属Demo/Section@网络与存储/Demo@本地数据存取/sp_util.dart';
import 'package:jobs_flutter_base_config/global.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// 作用：验证偏好存储的并发初始化、旧设置迁移和失败重试。

void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('plugins.flutter.io/shared_preferences');
  final messenger = binding.defaultBinaryMessenger;

  setUp(SharedPreferences.resetStatic);
  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    SharedPreferences.resetStatic();
    Get.reset();
  });

  test('宿主预先注入的存储也会完成初始化，保留原实例', () async {
    messenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'getAll') {
          return {'flutter.jobs_demo_locale': 'fr'};
        }
        return true;
      },
    );
    final injected = Get.put(StorageService());
    final settings = await Global.init();
    addTearDown(settings.dispose);
    expect(Get.find<StorageService>(), same(injected));
    expect(injected.preferences, same(await SharedPreferences.getInstance()));
    expect(settings.locale.languageCode, 'fr');
  });

  test('登记服务不读取偏好，主应用预热后可直接 find', () async {
    var reads = 0;
    messenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'getAll') {
          reads++;
          return <String, Object>{};
        }
        return true;
      },
    );
    AppBindings.registerServices();
    expect(Get.isAsyncRegistered<StorageService>(), isTrue);
    expect(Get.isRegistered<StorageService>(), isFalse);
    expect(reads, 0);

    final settings = await Global.init();
    addTearDown(settings.dispose);
    final service = Get.find<StorageService>();
    expect(await Get.findAsync<StorageService>(), same(service));
    expect(reads, 1);
    expect(Get.isRegistered<AppSettingsController>(), isFalse);
  });

  test(
    '并发启动等待同一偏好存储，旧主题与语言在读取后迁移',
    () async {
      final preferences = Completer<Map<String, Object>>();
      var reads = 0;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async {
          if (call.method == 'getAll') {
            reads++;
            return preferences.future;
          }
          return true;
        },
      );

      final first = Global.init();
      final second = Global.init();
      expect(
        Get.isRegistered<StorageService>(),
        isFalse,
      );
      preferences.complete({
        'flutter.theme_mode': 2,
        'flutter.app_language': 'zh_TW',
      });

      final settings = await Future.wait([first, second]);
      for (final current in settings) {
        addTearDown(current.dispose);
        expect(
          current.themeMode,
          ThemeMode.dark,
        );
        expect(
          current.locale.toLanguageTag(),
          'zh-Hant',
        );
      }
      final storage = Get.find<StorageService>();
      final prefs = await SharedPreferences.getInstance();
      expect(
        storage.preferences,
        same(prefs),
      );
      expect(reads, 1);
      expect(
        SpUtil.getString('jobs_demo_locale'),
        'zh-Hant',
      );
      await SpUtil.setBool('hub.fullMenu', true);
      expect(
        prefs.getBool('hub.fullMenu'),
        isTrue,
      );
    },
  );

  test(
    '偏好读取失败后可重试，服务只在读取成功时注册',
    () async {
      var reads = 0;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async {
          if (call.method == 'getAll') {
            reads++;
            if (reads == 1) {
              throw PlatformException(
                code: 'preferences_unavailable',
              );
            }
            return {
              'flutter.jobs_demo_locale': 'ko',
            };
          }
          return true;
        },
      );

      await expectLater(
        Global.init(),
        throwsA(isA<PlatformException>()),
      );
      expect(
        Get.isRegistered<StorageService>(),
        isFalse,
      );
      final settings = await Global.init();
      addTearDown(settings.dispose);
      expect(
        Get.isRegistered<StorageService>(),
        isTrue,
      );
      expect(
        settings.locale.languageCode,
        'ko',
      );
      expect(reads, 2);
    },
  );
}
