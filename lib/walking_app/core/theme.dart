import 'package:material_ui/material_ui.dart';

/// Colour tokens sampled from the reference clip.
class Palette {
  Palette._();

  static const Color bg = Color(0xFFF4F5FA);
  static const Color bgTop = Color(0xFFF8F8FC);
  static const Color bgBottom = Color(0xFFF0F1F8);
  static const Color ink = Color(0xFF17181D);
  static const Color inkSoft = Color(0xFF8B8E99);
  static const Color inkFaint = Color(0xFFB9BCC6);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color field = Color(0xFFECEDF3);
  static const Color fieldDeep = Color(0xFFE1E3EC);
  static const Color lime = Color(0xFFC6F45A);
  static const Color limeDeep = Color(0xFFA8E23C);
  static const Color limeInk = Color(0xFF8DBA22);
  static const Color blue = Color(0xFF2E97F5);
  static const Color badgeOrange = Color(0xFFFF6A3D);
  static const Color pink = Color(0xFFFF4F9E);
  static const Color divider = Color(0xFFEDEEF4);
  static const Color scrim = Color(0x6611121A);
  static const Color chatBg = Color(0xFFF4F4F8);
  static const Color keyCap = Color(0xFFFFFFFF);
  static const Color keySpecial = Color(0xFFD8DAE3);
  static const Color keyboardBg = Color(0xFFECEDF2);

  static const LinearGradient pageGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: <Color>[bgTop, bg, bgBottom],
  );
}

/// Nunito is bundled as a variable font. Setting both [fontWeight] and
/// [fontVariations] keeps the axis right on every Flutter version.
TextStyle appText(
  double size,
  double weight, {
  Color color = Palette.ink,
  double? height,
  double? letterSpacing,
}) {
  return TextStyle(
    fontFamily: 'Nunito',
    fontSize: size,
    fontWeight: FontWeight.values[(weight / 100 - 1).round().clamp(0, 8)],
    fontVariations: <FontVariation>[FontVariation('wght', weight)],
    color: color,
    height: height,
    letterSpacing: letterSpacing,
    decoration: TextDecoration.none,
  );
}

ThemeData buildWalkingTheme() {
  return ThemeData(
    useMaterial3: true,
    fontFamily: 'Nunito',
    scaffoldBackgroundColor: Palette.bg,
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    hoverColor: Colors.transparent,
    splashColor: Colors.transparent,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Palette.lime,
      surface: Palette.bg,
    ),
    textTheme: TextTheme(
      bodyMedium: appText(15, 500),
      titleLarge: appText(24, 800),
    ),
  );
}
