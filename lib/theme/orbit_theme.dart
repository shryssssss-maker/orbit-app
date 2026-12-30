import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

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

/// Soft rectangles: clearly square, never sharp. Inner corners are always a
/// little tighter than the shape that holds them.
abstract final class OrbitRadius {
  static const panel = 20.0;
  static const hero = 16.0;
  static const card = 14.0;
  static const button = 12.0;
  static const art = 10.0;
  static const control = 10.0;
  static const tile = 9.0;
  static const small = 8.0;
  static const tiny = 4.0;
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
