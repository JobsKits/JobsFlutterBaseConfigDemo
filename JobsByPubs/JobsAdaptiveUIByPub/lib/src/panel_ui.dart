import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'platform.dart';

// 作用：适配可展开面板和分组内容区域。

extension MaterialExpansionPanelListUi on material.ExpansionPanelList {
  /// Styles the existing expansion list while keeping its radio and controlled modes.
  Widget get ui => useCupertinoUi
      ? _CupertinoGroupedSurface(
          child: this,
        )
      : this;
}

extension MaterialMergeableMaterialUi on material.MergeableMaterial {
  /// Applies grouped iOS styling without replacing the keyed slice and gap state.
  Widget get ui => useCupertinoUi
      ? _CupertinoGroupedSurface(
          child: this,
        )
      : this;
}

class _CupertinoGroupedSurface extends StatelessWidget {
  const _CupertinoGroupedSurface({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final cupertinoTheme = cupertino.CupertinoTheme.of(context);
    final base = material.Theme.of(context);
    final surface = cupertino.CupertinoColors.secondarySystemGroupedBackground
        .resolveFrom(context);
    final label = cupertino.CupertinoColors.label.resolveFrom(context);
    final secondary = cupertino.CupertinoColors.secondaryLabel.resolveFrom(
      context,
    );
    final separator = cupertino.CupertinoColors.separator.resolveFrom(context);
    final primary = cupertino.CupertinoDynamicColor.resolve(
      cupertinoTheme.primaryColor,
      context,
    );

    final result = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: material.Theme(
        data: base.copyWith(
          colorScheme: base.colorScheme.copyWith(
            primary: primary,
            surface: surface,
            onSurface: label,
            onSurfaceVariant: secondary,
          ),
          cardColor: surface,
          dividerColor: separator,
          dividerTheme: base.dividerTheme.copyWith(
            color: separator,
          ),
          iconTheme: base.iconTheme.copyWith(
            color: secondary,
          ),
          textTheme: base.textTheme.copyWith(
            bodyMedium: cupertinoTheme.textTheme.textStyle.copyWith(
              color: label,
            ),
          ),
          splashFactory: material.NoSplash.splashFactory,
          highlightColor: cupertino.CupertinoColors.systemFill.resolveFrom(
            context,
          ),
        ),
        child: child,
      ),
    );

    if (Localizations.of<material.MaterialLocalizations>(
          context,
          material.MaterialLocalizations,
        ) !=
        null) {
      return result;
    }

    return Localizations.override(
      context: context,
      delegates: const [
        material.GlobalMaterialLocalizations.delegate,
        material.DefaultMaterialLocalizations.delegate,
      ],
      child: result,
    );
  }
}
