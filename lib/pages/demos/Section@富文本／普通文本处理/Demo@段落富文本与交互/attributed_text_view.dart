import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;
import 'package:jobs_flutter_base_config/pages/demo_hub/legacy_launch.dart';
import 'package:jobs_flutter_utils/jobs_flutter_utils.dart'
    show jobsImageFrameBuilder;
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:jobs_flutter_base_config/pages/demos/Section@富文本／普通文本处理/Demo@段落富文本与交互/attributed_model.dart';

// 作用：提供「段落富文本与交互」的 AttributedTextView 界面与交互。

class AttributedTextView extends StatelessWidget {
  final List<AttributedBlock> blocks;

  const AttributedTextView({
    super.key,
    required this.blocks,
  });

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        children: _buildSpans(context),
      ),
    );
  }

  List<InlineSpan> _buildSpans(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return blocks.map<InlineSpan>((block) {
      if (block.isImage && block.imageUrl != null) {
        return WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: Image.network(
            block.imageUrl!,
            height: demoScale.height(20),
            frameBuilder: jobsImageFrameBuilder,
            errorBuilder: (
              _,
              _,
              _,
            ) => const LegacyText('❓'),
          ),
        );
      }

      final recognizer = block.action != null
          ? (TapGestureRecognizer()
              ..onTap = () => _handleAction(
                context,
                block.action!,
              ))
          : null;

      return TextSpan(
        text: block.text,
        style:
            block.style?.toTextStyle(context) ??
            Theme.of(context).textTheme.bodyMedium,
        recognizer: recognizer,
      );
    }).toList();
  }

  void _handleAction(BuildContext context, AttributedAction action) {
    switch (action.type) {
      case AttributedActionType.url:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: LegacyText('打开链接：${action.value}'),
          ),
        );
        break;
      case AttributedActionType.mention:
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(
          SnackBar(
            content: LegacyText('点击用户：${action.value}'),
          ),
        );
        break;
      case AttributedActionType.none:
        break;
    }
  }
}

/// 支持多行富文本（外层封装 List）
class AttributedTextParagraphView extends StatelessWidget {
  final List<List<AttributedBlock>> paragraphs;
  const AttributedTextParagraphView({
    super.key,
    required this.paragraphs,
  });

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: paragraphs.map((para) {
        return Padding(
          padding: EdgeInsets.symmetric(
            vertical: demoScale.height(6),
          ),
          child: Container(
            alignment: Alignment.centerLeft,
            width: double.infinity,
            color: Theme.of(context).colorScheme.surfaceContainer,
            padding: EdgeInsets.all(demoScale.radius(8)),
            child: AttributedTextView(
              blocks: para,
            ),
          ),
        );
      }).toList(),
    );
  }
}
