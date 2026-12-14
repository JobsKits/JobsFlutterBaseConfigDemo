import 'package:material_ui/material_ui.dart';

// 作用：从当前主题获取 Demo 共用的前景、背景和语义色。

/// Demo palette. UI roles resolve against the nearest effective Material theme.
abstract final class JobsDemoColors {
  static const themeSeed = Color(0xFF176653);
  static const analyticsSeed = Color(0xFF2456A6);
  static const notificationIndicator = Color(0xFF9D50DD);
  static const legacyTableBorder = Color(0xFFE5E6EB);
  static const legacyCyan = Color(0xFF10C8E3);

  static Color _forBrightness(
    Brightness brightness,
    Color light,
    Color dark,
  ) => brightness == Brightness.dark ? dark : light;

  static Color _forTheme(
    BuildContext context,
    Color light,
    Color dark,
  ) => _forBrightness(
    Theme.of(context).brightness,
    light,
    dark,
  );

  static Color themeSurface(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFFF6F8F5),
    const Color(0xFF151B19),
  );

  static Color homeBackground(BuildContext context) => _forTheme(
    context,
    Colors.white,
    const Color(0xFF0F1115),
  );

  static Color homeGroupSurface(BuildContext context) => _forTheme(
    context,
    const Color(0xFFF2F2F7),
    const Color(0xFF191B20),
  );

  static Color clockControl(BuildContext context) => _forTheme(
    context,
    const Color(0xFF1565C0),
    const Color(0xFF174775),
  );

  static Color holdControl(BuildContext context) => _forTheme(
    context,
    const Color(0xFFDD11E8),
    const Color(0xFFAA18BC),
  );

  static Color debugControl(BuildContext context) => _forTheme(
    context,
    const Color(0xFFFF8500),
    const Color(0xFFD76B00),
  );

  static Color divider(BuildContext context) => _forTheme(
    context,
    legacyTableBorder,
    const Color(0xFF434B57),
  );

  static Color tableColumnHeader(BuildContext context) => _forTheme(
    context,
    const Color(0xFF006D73),
    const Color(0xFF285C62),
  );

  static Color tableRowHeader(BuildContext context) => _forTheme(
    context,
    const Color(0xFFF6F7F9),
    const Color(0xFF2B323F),
  );

  static Color popupSurface(BuildContext context) => _forTheme(
    context,
    Colors.white,
    const Color(0xFF20252E),
  );

  static Color popupHeader(BuildContext context) => _forTheme(
    context,
    const Color(0xFFF7F8FA),
    const Color(0xFF2B323F),
  );

  static Color popupAlternateRow(BuildContext context) => _forTheme(
    context,
    const Color(0xFFFCFCFC),
    const Color(0xFF242B35),
  );

  static Color popupText(BuildContext context) => _forTheme(
    context,
    Colors.black87,
    const Color(0xFFF5F7FC),
  );

  static Color popupSecondaryText(BuildContext context) => _forTheme(
    context,
    const Color(0xFF555D66),
    const Color(0xFFBDC7D5),
  );

  static Color benefitDiscount(BuildContext context) => _forTheme(
    context,
    const Color(0xFFAD2334),
    const Color(0xFFFFA9B5),
  );

  static Color richTableHeader(BuildContext context) => _forTheme(
    context,
    const Color(0xFFE0E0E0),
    const Color(0xFF34414C),
  );

  static Color categoryHeader(BuildContext context) => popupSurface(context);

  static Color categorySelectedText(BuildContext context) => _forTheme(
    context,
    const Color(0xFF20212E),
    const Color(0xFFF7F7FC),
  );

  static Color categoryUnselectedText(BuildContext context) => _forTheme(
    context,
    const Color(0xFF666666),
    const Color(0xFFB6C0CE),
  );

  static Color categoryContentText(BuildContext context) => _forTheme(
    context,
    const Color(0xFF333333),
    const Color(0xFFE0E8F0),
  );

  static Color categoryIndicator(BuildContext context) => _forTheme(
    context,
    const Color(0xFF00778A),
    const Color(0xFF67DBEB),
  );

  static Color segmentSurface(BuildContext context) => _forTheme(
    context,
    const Color(0xFFF7F4EE),
    const Color(0xFF171A22),
  );

  static Color segmentText(BuildContext context) => _forTheme(
    context,
    Colors.black87,
    const Color(0xFFE6EBF2),
  );

  static Color segmentChipSurface(
    BuildContext context, {
    required bool selected,
  }) => selected
      ? _forTheme(
          context,
          const Color(0xFFFFD8A6),
          const Color(0xFFEABB84),
        )
      : _forTheme(
          context,
          const Color(0xFFF0E4D5),
          const Color(0xFF252A35),
        );

  static Color segmentChipText(
    BuildContext context, {
    required bool selected,
  }) => selected
      ? const Color(0xFF2B2B2B)
      : _forTheme(
          context,
          const Color(0xFF514639),
          const Color(0xFFBFC6D0),
        );

  static Color richText(BuildContext context) => _forTheme(
    context,
    const Color(0xFF63656E),
    const Color(0xFFBFC6D0),
  );

  static Color cyanAccent(BuildContext context) => _forTheme(
    context,
    const Color(0xFF007579),
    const Color(0xFF62E0E2),
  );

  static Color paper(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFFF6F0DF),
    const Color(0xFF253337),
  );

  static Color paperInk(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFF253F37),
    const Color(0xFFE5E9DE),
  );

  static List<Color> paperFold(Brightness brightness) =>
      brightness == Brightness.dark
      ? const [Color(0xFF7C8985), Color(0xFF344742)]
      : const [Color(0xFFE6D8B7), Color(0xFFFFFCF1)];

  static Color shaderCenter(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFF1C424A),
    const Color(0xFFA1DCE5),
  );

  static Color gallerySurface(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFFDEEBE3),
    const Color(0xFF14231F),
  );

  static Color sceneBackdrop(Brightness brightness) => _forBrightness(
    brightness,
    Colors.white,
    const Color(0xFF172332),
  );

  static Color sceneLight(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFFFFE7AE),
    const Color(0xFFE4D9B9),
  );

  static Color sceneTerrain(Brightness brightness) => _forBrightness(
    brightness,
    const Color(0xFF253F4A),
    const Color(0xFF0F202B),
  );

  static const sceneShade = Color(0xFF142B2D);

  // These are the sample artwork's pigments, shared across scenes and themes.
  static const scenePigments = [
    Color(0xFF427F91),
    Color(0xFFC47D58),
    Color(0xFF59708B),
    Color(0xFF879568),
    Color(0xFF81709C),
    Color(0xFF5F8B8A),
    Color(0xFFAF6D69),
    Color(0xFF6B8AAB),
    Color(0xFF778B68),
  ];
}
