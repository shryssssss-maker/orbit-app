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
  static const shell = Color(0xFF000000);
  static const cream = Color(0xFFF4ECE5);
  static const surface = Color(0xFFFFFFFF);
  static const ink = Color(0xFF14120F);

  /// Selected day, primary button.
  static const fill = Color(0xFF201E1C);
  static const ink2 = Color(0xFF736E69);
  static const ink3 = Color(0xFFA39C96);
  static const line = Color(0xFFEDEAE7);
  static const grabber = Color(0xFFDDD3CB);
  static const tabIdle = Color(0xFF9A9A9A);
  static const green = Color(0xFF138A12);
}

abstract final class OrbitText {
  static const _base = TextStyle(
    fontFamily: 'Inter',
    color: OrbitColors.ink,
    decoration: TextDecoration.none,
    leadingDistribution: TextLeadingDistribution.even,
  );

  static final display = _base.copyWith(
    fontSize: 32, height: 1.12, letterSpacing: -1.0, fontWeight: FontWeight.w700);
  static final title = _base.copyWith(
    fontSize: 28, height: 1.15, letterSpacing: -0.95, fontWeight: FontWeight.w700);
  static final heading = _base.copyWith(
    fontSize: 19.5, height: 1.25, letterSpacing: -0.5, fontWeight: FontWeight.w600);
  static final row = _base.copyWith(
    fontSize: 15.5, height: 1.25, letterSpacing: -0.35, fontWeight: FontWeight.w600);
  static final body = _base.copyWith(
    fontSize: 15, height: 1.3, letterSpacing: -0.25, fontWeight: FontWeight.w500,
    color: OrbitColors.ink2);
  static final meta = _base.copyWith(
    fontSize: 13, height: 1.25, letterSpacing: -0.2, fontWeight: FontWeight.w500,
    color: OrbitColors.ink2);
  static final label = _base.copyWith(
    fontSize: 15, height: 1.2, letterSpacing: -0.3, fontWeight: FontWeight.w600);
  static final tab = _base.copyWith(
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

const darkStatusIcons = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
  systemNavigationBarColor: OrbitColors.shell,
  systemNavigationBarIconBrightness: Brightness.light,
);

const lightStatusIcons = SystemUiOverlayStyle(
  statusBarColor: Color(0x00000000),
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
  systemNavigationBarColor: OrbitColors.cream,
  systemNavigationBarIconBrightness: Brightness.dark,
);

ThemeData orbitTheme() => ThemeData(
  fontFamily: 'Inter',
  brightness: Brightness.light,
  scaffoldBackgroundColor: OrbitColors.shell,
  splashFactory: NoSplash.splashFactory,
  highlightColor: Colors.transparent,
  colorScheme: ColorScheme.fromSeed(
    seedColor: OrbitColors.ink,
    primary: OrbitColors.ink,
    surface: OrbitColors.surface,
  ),
);
