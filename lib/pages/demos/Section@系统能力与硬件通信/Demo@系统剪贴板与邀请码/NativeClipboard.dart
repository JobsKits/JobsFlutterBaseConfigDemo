import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@系统能力与硬件通信/Demo@系统剪贴板与邀请码/CommonRipple.dart';
import 'package:jobs_runners/jobs_runners.dart';
import 'package:oktoast/oktoast.dart';
import 'package:jobs_flutter_base_config/pages/demos/demo_decorations.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：将示例邀请码写入系统剪贴板，再读取并核对结果。
// 独立运行：flutter run -t "lib/pages/demos/Section@系统能力与硬件通信/Demo@系统剪贴板与邀请码/NativeClipboard.dart"
// 使用本工程 pubspec.yaml 声明的依赖与资源。

/// 独立运行与目录预览共用同一份原始教学逻辑。
void main() => launchLegacyStandalone(
  legacyOriginalMain,
  description: demoDescription,
  title: '系统剪贴板与邀请码',
);

const demoDescription = '将示例邀请码写入系统剪贴板，再读取并核对结果。';

void legacyOriginalMain() => legacyCaptureApp(
  OKToast(
    child: JobsMaterialRunner.builder(
      title: '点击按钮@复制到剪切板',
      builder: (ctx) => buildInviteCode('123456'),
    ),
  ),
);

Widget buildInviteCode(String inviteCode) => Builder(
  builder: (context) {
    return SizedBox(
      width: 117.dw, // 固定宽度
      height: 30.dh, // 固定高度
      child: Material(
        // 给 InkWell 提供水波纹载体（不想水波纹可去掉或设为透明）
        color: Colors.transparent,
        child: CommonRipple(
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          borderRadius: BorderRadius.circular(6.dr),
          onTap: () async {
            await Clipboard.setData(
              ClipboardData(
                text: inviteCode,
              ),
            );
            showToast(legacyControlLabelFallback("邀请码:$inviteCode已成功复制到剪切板"));
          },
          child: Container(
            padding: EdgeInsets.symmetric(
              horizontal: 4.dw,
              vertical: 3.dh,
            ),
            decoration: DemoDecorations.outline(
              radius: 6.dr,
              stroke: JobsDemoColors.cyanAccent(context),
              width: 1.dw,
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.max, // ✅ 撑满宽度
                mainAxisAlignment: MainAxisAlignment.center, // ✅ 水平居中
                crossAxisAlignment: CrossAxisAlignment.center, // ✅ 垂直居中
                children: [
                  LegacyText(
                    "邀请码 ",
                    style: AppTextStyles.text(
                      fontSize: 10.dsp,
                      color: JobsDemoColors.cyanAccent(context),
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  LegacyText(
                    inviteCode,
                    style: AppTextStyles.text(
                      fontSize: 10.dsp,
                      color: JobsDemoColors.cyanAccent(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  SizedBox(
                    width: 3.dw,
                  ),
                  Icon(
                    // 👈 不要用 IconButton，避免与外层 InkWell 冲突
                    Icons.copy,
                    size: 10.dsp,
                    color: JobsDemoColors.cyanAccent(context),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  },
);

class NativeClipboard {
  static const MethodChannel _channel = MethodChannel('custom/clipboard');

  static Future<void> setText(String text) async {
    try {
      await _channel.invokeMethod(
        'setClipboard',
        {
          'text': text,
        },
      );
    } catch (e) {
      legacyDebugPrint('❌ 原生剪贴板写入失败: $e');
    }
  }
}

Widget buildLegacyDemo(BuildContext context) => LegacyLaunchPage(
  description: demoDescription,
  action: legacyOriginalMain,
  title: 'NativeClipboard',
);
