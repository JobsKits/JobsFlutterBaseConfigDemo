import 'dart:ui' show BoxHeightStyle, BoxWidthStyle;
import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/services.dart';
import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/commons/style/app_text_styles.dart';

// 作用：编辑一段局部文字，再用键盘完成键提交到本页。示例覆盖输入格式、字数上限、光标、选择、焦点和系统键盘设置。
// 独立运行：flutter run -t "lib/pages/demos/Section@Flutter专属Demo/Section@Flutter原生控件/Demo@TextField文字输入/text_field_demo.dart"

void main() => runApp(
  const JobsDemoApp(
    title: 'TextField',
    home: TextFieldTeachingDemo(),
  ),
);

const textFieldDescription =
    '编辑一段局部文字，再用键盘完成键提交到本页。示例覆盖输入格式、字数上限、光标、选择、焦点和系统键盘设置。';

class TextFieldTeachingDemo extends StatefulWidget {
  const TextFieldTeachingDemo({super.key});

  @override
  State<TextFieldTeachingDemo> createState() => _TextFieldTeachingDemoState();
}

class _TextFieldTeachingDemoState extends State<TextFieldTeachingDemo> {
  // 控制器保存输入框文本和选区。把它交给 controller，离页时调用 dispose。
  final controller = TextEditingController(
    text: 'Flutter',
  );
  String submitted = 'Flutter';

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scale = JobsDemoScale.of(context);
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: JobsDemoAppBar(
        title: const Text('TextField'),
        description: textFieldDescription,
      ),
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: scale.width(24),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: scale.height(16),
              children: [
                TextField(
                  key: const ValueKey('text-field-example'), // 组件身份。
                  groupId: EditableText, // 供编辑区域和键盘外点击区域分组。
                  controller: controller, // 持有、读取或修改当前文本和选区。
                  focusNode: null, // 交给内部管理焦点节点。
                  undoController: null, // 可外接撤销和重做控制器。
                  decoration: InputDecoration(
                    // 输入框的轮廓、留白、提示与计数样式。
                    hintText: 'Aa',
                    border: const OutlineInputBorder(),
                    contentPadding: EdgeInsets.all(scale.radius(14)),
                    counterStyle: AppTextStyles.sized(
                      fontSize: scale.font(12),
                    ),
                  ),
                  keyboardType: TextInputType.text, // 请求键盘提供普通文字布局。
                  textInputAction: TextInputAction.done, // 软键盘以“完成”键结束编辑。
                  textCapitalization:
                      TextCapitalization.sentences, // 英文键盘在句首推荐大写。
                  style: AppTextStyles.text(
                    fontSize: scale.font(18),
                    color: colors.onSurface,
                  ), // 输入文字样式。
                  strutStyle: StrutStyle(
                    fontSize: scale.font(18),
                  ), // 字符行的最小度量。
                  textAlign: TextAlign.start, // 从逻辑起始边放置文字。
                  textAlignVertical: TextAlignVertical.center, // 文字在输入框中纵向居中。
                  textDirection: Directionality.of(context), // 解析逻辑文本方向。
                  readOnly: false, // 允许修改文字。
                  // toolbarOptions 已弃用，应通过 contextMenuBuilder 定制。
                  showCursor: true, // 获得焦点时显示光标。
                  autofocus: false, // 不打开页面就弹出键盘。
                  statesController: null, // 可在外部监听聚焦、错误、禁用等状态。
                  obscuringCharacter: '•', // 隐藏输入时用于替代字符。
                  obscureText: false, // 按普通明文显示。
                  autocorrect: false, // 禁用输入法自动纠错。
                  smartDashesType: SmartDashesType.disabled, // 保留键入的普通连字符。
                  smartQuotesType: SmartQuotesType.disabled, // 保留键入的直引号。
                  enableSuggestions: true, // 允许输入法提供建议。
                  maxLines: 1, // 单行编辑。
                  minLines: 1, // 最少保留一行高度。
                  expands: false, // 由文字行数决定高度。
                  maxLength: 24, // 按用户感知字符计数的上限。
                  maxLengthEnforcement:
                      MaxLengthEnforcement.enforced, // 强制截断超出的字符。
                  onChanged: null, // 可观察实时编辑内容。
                  onEditingComplete: null, // 可替换当前输入操作的默认收尾行为。
                  onSubmitted: (value) =>
                      setState(() => submitted = value), // 显示本次完成提交的内容。
                  onAppPrivateCommand: null, // 可处理输入法发来的平台专用命令。
                  inputFormatters: [
                    FilteringTextInputFormatter.singleLineFormatter,
                  ], // 过滤粘贴的换行。
                  enabled: true, // 接收交互。
                  ignorePointers: false, // 不屏蔽指针或触摸事件。
                  cursorWidth: scale.width(2), // 光标宽度。
                  cursorHeight: scale.height(22), // 光标高度。
                  cursorRadius: Radius.circular(scale.radius(1)), // 光标圆角。
                  cursorOpacityAnimates: true, // 光标闪烁时淡入淡出。
                  cursorColor: colors.primary, // 正常光标颜色。
                  cursorErrorColor: colors.error, // 错误状态下的光标颜色。
                  selectionHeightStyle: BoxHeightStyle.tight, // 选区高亮贴合字形高度。
                  selectionWidthStyle: BoxWidthStyle.tight, // 选区高亮贴合字形宽度。
                  keyboardAppearance: Theme.of(context)
                      .brightness, // 键盘采用当前明暗外观。
                  scrollPadding: EdgeInsets.all(
                    scale.radius(20),
                  ), // 键盘出现后滚动到可见范围的留白。
                  dragStartBehavior: DragStartBehavior.start, // 确认拖动手势时开始跟踪位移。
                  enableInteractiveSelection: true, // 允许用户操作选区和编辑菜单。
                  selectAllOnFocus: false, // 聚焦后保留原选区。
                  selectionControls: null, // 可提供平台自定义的选择柄控制器。
                  onTap: null, // 可监听点击输入框。
                  onTapAlwaysCalled: false, // 多次点击时按控件默认规则触发回调。
                  onTapOutside: null, // 可接管点到编辑区域外时的处理。
                  onTapUpOutside: null, // 可监听在区域外松开指针。
                  mouseCursor: SystemMouseCursors.text, // 使用文本编辑指针。
                  buildCounter: null, // 采用默认字数计数器。
                  scrollController: null, // 可控制较长文字在框内的滚动。
                  scrollPhysics: const ClampingScrollPhysics(), // 输入区滚动到边界后停止。
                  autofillHints: const [], // 此本地示例不发起自动填充提示。
                  contentInsertionConfiguration: null, // 可接收系统键盘插入的富内容。
                  clipBehavior: Clip.hardEdge, // 裁剪越过编辑区域的绘制。
                  restorationId: null, // 可指定系统状态还原 ID。
                  // scribbleEnabled 已弃用，应改用 stylusHandwritingEnabled。
                  stylusHandwritingEnabled: true, // 在支持的平台启用触控笔手写。
                  enableIMEPersonalizedLearning: true, // 允许输入法用此次输入完善建议。
                  enableInlinePrediction: true, // 允许支持的输入法显示行内预测。
                  contextMenuBuilder:
                      (context, editableText) => // 构建平台自适应编辑菜单。
                      AdaptiveTextSelectionToolbar.editableText(
                        editableTextState: editableText,
                      ),
                  canRequestFocus: true, // 用户和键盘遍历可以申请焦点。
                  spellCheckConfiguration: null, // 可提供拼写检查和建议配置。
                  magnifierConfiguration: null, // 默认按平台决定选择放大镜。
                  hintLocales: [
                    Localizations.localeOf(context),
                  ], // 提示输入法优先使用的语言。
                ),
                Text(
                  '↵  $submitted',
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.text(
                    fontSize: scale.font(16),
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
