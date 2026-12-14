import 'package:cupertino_ui/cupertino_ui.dart' as cupertino;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' as material;
import 'dialog_ui.dart';
import 'platform.dart';

// 作用：适配关于、许可证、账号栏和常见导航图标。

extension MaterialAboutDialogUi on material.AboutDialog {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      builder: (context) => provideMaterialUiLocalizations(
        context,
        material.Theme(
          data: material.Theme.of(context).copyWith(
            platform: TargetPlatform.iOS,
          ),
          child: material.AboutDialog.adaptive(
            key: key,
            applicationName: applicationName,
            applicationVersion: applicationVersion,
            applicationIcon: applicationIcon,
            applicationLegalese: applicationLegalese,
            children: children,
          ),
        ),
      ),
    );
  }
}

extension MaterialAboutListTileUi on material.AboutListTile {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    return Builder(
      key: key,
      builder: (context) {
        final strings =
            Localizations.of<material.MaterialLocalizations>(
              context,
              material.MaterialLocalizations,
            ) ??
            const material.DefaultMaterialLocalizations();
        final appName =
            applicationName ??
            context.findAncestorWidgetOfExactType<Title>()?.title ??
            '';
        return cupertino.CupertinoListTile(
          leading: icon,
          title: child ?? Text(strings.aboutListTileTitle(appName)),
          onTap: () => showJobsDialog<void>(
            context: context,
            barrierDismissible: true,
            builder: (_) => material.AboutDialog(
              applicationName: applicationName,
              applicationVersion: applicationVersion,
              applicationIcon: applicationIcon,
              applicationLegalese: applicationLegalese,
              children: aboutBoxChildren,
            ).ui,
          ),
        );
      },
    );
  }
}

extension MaterialLicensePageUi on material.LicensePage {
  /// Keeps the SDK parser, searchable license index and async detail loading.
  Widget get ui => useCupertinoUi ? _cupertinoInformationSurface(this) : this;
}

extension MaterialAccountsHeaderUi on material.UserAccountsDrawerHeader {
  /// The original details arrow animation and account controls retain state.
  Widget get ui => useCupertinoUi ? _cupertinoInformationSurface(this) : this;
}

Widget _cupertinoInformationSurface(Widget content) {
  return Builder(
    builder: (context) {
      final theme = material.Theme.of(context);
      final ios = cupertino.CupertinoTheme.of(context);
      final fill = cupertino.CupertinoColors.secondarySystemGroupedBackground
          .resolveFrom(context);
      final title = cupertino.CupertinoColors.label.resolveFrom(context);
      return provideMaterialUiLocalizations(
        context,
        material.Theme(
          data: theme.copyWith(
            canvasColor: fill,
            scaffoldBackgroundColor: fill,
            textTheme: theme.textTheme.copyWith(
              titleLarge: ios.textTheme.navTitleTextStyle,
              bodyMedium: ios.textTheme.textStyle,
            ),
            appBarTheme: theme.appBarTheme.copyWith(
              backgroundColor: ios.barBackgroundColor,
              foregroundColor: title,
              centerTitle: true,
              elevation: 0,
              scrolledUnderElevation: 0,
            ),
            colorScheme: theme.colorScheme.copyWith(
              surface: fill,
              onSurface: title,
            ),
          ),
          child: content,
        ),
      );
    },
  );
}

extension MaterialBackIconUi on material.BackButtonIcon {
  Widget get ui => useCupertinoUi
      ? _actionIcon(
          key,
          cupertino.CupertinoIcons.back,
          (theme) => theme?.backButtonIconBuilder,
        )
      : this;
}

extension MaterialCloseIconUi on material.CloseButtonIcon {
  Widget get ui => useCupertinoUi
      ? _actionIcon(
          key,
          cupertino.CupertinoIcons.xmark,
          (theme) => theme?.closeButtonIconBuilder,
        )
      : this;
}

extension MaterialDrawerIconUi on material.DrawerButtonIcon {
  Widget get ui => useCupertinoUi
      ? _actionIcon(
          key,
          cupertino.CupertinoIcons.line_horizontal_3,
          (theme) => theme?.drawerButtonIconBuilder,
        )
      : this;
}

extension MaterialEndDrawerIconUi on material.EndDrawerButtonIcon {
  Widget get ui => useCupertinoUi
      ? _actionIcon(
          key,
          cupertino.CupertinoIcons.line_horizontal_3,
          (theme) => theme?.endDrawerButtonIconBuilder,
        )
      : this;
}

Widget _actionIcon(
  Key? key,
  IconData fallback,
  WidgetBuilder? Function(material.ActionIconThemeData?) resolveBuilder,
) {
  return Builder(
    key: key,
    builder: (context) =>
        resolveBuilder(material.ActionIconTheme.of(context))?.call(context) ??
        Icon(fallback),
  );
}

extension MaterialAnimatedIconUi on material.AnimatedIcon {
  Widget get ui {
    if (!useCupertinoUi) {
      return this;
    }
    final pair = switch (icon) {
      material.AnimatedIcons.menu_arrow => (
        cupertino.CupertinoIcons.line_horizontal_3,
        cupertino.CupertinoIcons.back,
      ),
      material.AnimatedIcons.arrow_menu => (
        cupertino.CupertinoIcons.back,
        cupertino.CupertinoIcons.line_horizontal_3,
      ),
      material.AnimatedIcons.menu_close => (
        cupertino.CupertinoIcons.line_horizontal_3,
        cupertino.CupertinoIcons.xmark,
      ),
      material.AnimatedIcons.close_menu => (
        cupertino.CupertinoIcons.xmark,
        cupertino.CupertinoIcons.line_horizontal_3,
      ),
      material.AnimatedIcons.menu_home => (
        cupertino.CupertinoIcons.line_horizontal_3,
        cupertino.CupertinoIcons.house,
      ),
      material.AnimatedIcons.home_menu => (
        cupertino.CupertinoIcons.house,
        cupertino.CupertinoIcons.line_horizontal_3,
      ),
      material.AnimatedIcons.add_event => (
        cupertino.CupertinoIcons.plus,
        cupertino.CupertinoIcons.calendar,
      ),
      material.AnimatedIcons.event_add => (
        cupertino.CupertinoIcons.calendar,
        cupertino.CupertinoIcons.plus,
      ),
      material.AnimatedIcons.ellipsis_search => (
        cupertino.CupertinoIcons.ellipsis,
        cupertino.CupertinoIcons.search,
      ),
      material.AnimatedIcons.search_ellipsis => (
        cupertino.CupertinoIcons.search,
        cupertino.CupertinoIcons.ellipsis,
      ),
      material.AnimatedIcons.list_view => (
        cupertino.CupertinoIcons.list_bullet,
        cupertino.CupertinoIcons.square_grid_2x2,
      ),
      material.AnimatedIcons.view_list => (
        cupertino.CupertinoIcons.square_grid_2x2,
        cupertino.CupertinoIcons.list_bullet,
      ),
      material.AnimatedIcons.play_pause => (
        cupertino.CupertinoIcons.play_fill,
        cupertino.CupertinoIcons.pause_fill,
      ),
      material.AnimatedIcons.pause_play => (
        cupertino.CupertinoIcons.pause_fill,
        cupertino.CupertinoIcons.play_fill,
      ),
      _ => null,
    };

    if (pair == null) {
      return this;
    }
    return Semantics(
      key: key,
      label: semanticLabel,
      image: true,
      child: AnimatedBuilder(
        animation: progress,
        builder: (context, _) {
          final fraction = progress.value.clamp(0.0, 1.0);
          Widget icon(IconData data) => Icon(
            data,
            size: size,
            color: color,
            textDirection: textDirection,
          );
          return Stack(
            alignment: Alignment.center,
            children: [
              Opacity(
                opacity: 1 - fraction,
                child: icon(pair.$1),
              ),
              Opacity(
                opacity: fraction,
                child: icon(pair.$2),
              ),
            ],
          );
        },
      ),
    );
  }
}
