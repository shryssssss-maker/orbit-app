import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

/// The Orbit Alt palette, exactly as specified.
abstract final class Palette {
  static const ink = Color(0xFF0B0B0F);
  static const night = Color(0xFF17171D);
  static const graphite = Color(0xFF2A2A33);
  static const mist = Color(0xFF8A8A94);
  static const paper = Color(0xFFFAFAF7);
  static const volt = Color(0xFFD4FF3A);
  static const voltDeep = Color(0xFF4D6600);
  static const plasma = Color(0xFF8B5CF6);
  static const plasmaDeep = Color(0xFF6D28D9);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF5A524);
  static const error = Color(0xFFF04438);
  static const info = Color(0xFF3B82F6);
}

/// What each colour is for. Dark by default; the switch is in Your plans.
abstract final class OrbitColors {
  static final dark = ValueNotifier(true);
  static Color _pick(Color d, Color l) => dark.value ? d : l;

  static const shell = Palette.ink;
  static Color get page => _pick(Palette.ink, Palette.paper);
  static Color get surface => _pick(Palette.night, const Color(0xFFFFFFFF));
  static Color get line => _pick(Palette.graphite, const Color(0xFFE7E7E4));
  static Color get text => _pick(Palette.paper, Palette.ink);
  static Color get text2 => _pick(Palette.mist, const Color(0xFF5F5F68));
  static Color get text3 => _pick(const Color(0xFF63636D), Palette.mist);
  static Color get grabber => _pick(const Color(0xFF4A4A55), const Color(0xFFD3D3D0));

  /// Primary buttons, the selected day, selected chips.
  static const fill = Palette.volt;
  static const onFill = Palette.ink;

  /// Accent for text and small marks, readable in both modes.
  static Color get accent => _pick(Palette.volt, Palette.voltDeep);
  static Color get tea => _pick(Palette.plasma, Palette.plasmaDeep);
  static const tabIdle = Palette.mist;
}

abstract final class OrbitText {
  static TextStyle get _base => TextStyle(
    fontFamily: 'Inter',
    color: OrbitColors.text,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static TextStyle get display => _base.copyWith(
    fontSize: 32, height: 1.12, letterSpacing: -1.0, fontWeight: FontWeight.w700);
  static TextStyle get title => _base.copyWith(
    fontSize: 28, height: 1.15, letterSpacing: -0.95, fontWeight: FontWeight.w700);
  static TextStyle get heading => _base.copyWith(
    fontSize: 19.5, height: 1.25, letterSpacing: -0.5, fontWeight: FontWeight.w600);
  static TextStyle get row => _base.copyWith(
    fontSize: 15.5, height: 1.25, letterSpacing: -0.35, fontWeight: FontWeight.w600);
  static TextStyle get body => _base.copyWith(
    fontSize: 15, height: 1.3, letterSpacing: -0.25, fontWeight: FontWeight.w500,
    color: OrbitColors.text2);
  static TextStyle get meta => _base.copyWith(
    fontSize: 13, height: 1.25, letterSpacing: -0.2, fontWeight: FontWeight.w500,
    color: OrbitColors.text2);
  static TextStyle get label => _base.copyWith(
    fontSize: 15, height: 1.2, letterSpacing: -0.3, fontWeight: FontWeight.w600);
  static TextStyle get tab => _base.copyWith(
    fontSize: 11.5, height: 1.2, letterSpacing: -0.1, fontWeight: FontWeight.w600);
}

/// Measured from the reference screens, in points.
abstract final class OrbitRadius {
  static const panel = 52.0;
  static const card = 30.0;
  static const art = 20.0;
  static const hero = 30.0;
  static const button = 18.0;
}

abstract final class OrbitSpace {
  /// Left and right edge of headers, rows and body text.
  static const edge = 18.0;

  /// Left and right edge of white cards on cream, and the gap between them.
  static const card = 8.0;
  static const thumb = 72.0;
}

SystemUiOverlayStyle _icons({required bool light}) => SystemUiOverlayStyle(
  statusBarColor: const Color(0x00000000),
  statusBarIconBrightness: light ? Brightness.light : Brightness.dark,
  statusBarBrightness: light ? Brightness.dark : Brightness.light,
  systemNavigationBarColor: const Color(0x00000000),
  systemNavigationBarContrastEnforced: false,
  systemNavigationBarIconBrightness: Brightness.light,
);

SystemUiOverlayStyle get lightStatusIcons => _icons(light: true);

/// Icons that suit the page background in the current mode.
SystemUiOverlayStyle get pageStatusIcons => _icons(light: OrbitColors.dark.value);

/// A thin line instead of a shadow is what separates layers here.
BorderSide get hairline => BorderSide(color: OrbitColors.line);

ThemeData orbitTheme() => ThemeData(
  fontFamily: 'Inter',
  brightness: Brightness.dark,
  scaffoldBackgroundColor: OrbitColors.shell,
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  colorScheme: ColorScheme.fromSeed(
    seedColor: Palette.volt,
    brightness: Brightness.dark,
    primary: Palette.volt,
    surface: Palette.night,
  ),
);
