/// WE design system — the single source of truth for spacing, shape, type
/// and elevation. Colours live in theme.dart next to the ThemeData.
library;

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Spacing scale (4pt base).
abstract final class Sp {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x5 = 20; // page gutter
  static const double x6 = 24;
  static const double x8 = 32;
  static const double x12 = 48;

  /// Horizontal page gutter used by every screen.
  static const double page = x5;

  /// Height of buttons, search bars, pills and standalone steppers.
  static const double control = 48;

  /// Compact controls that live inside a card row (stepper, remove).
  static const double controlCompact = 40;

  /// Compact top bar content height below status bar.
  static const double topBar = 52;
}

/// Corner radius scale.
abstract final class Rd {
  static const double sm = 8; // tags, tiny chips
  static const double md = 12; // thumbnails, inputs inside sheets
  static const double lg = 16; // cards, fields, tiles
  static const double xl = 24; // panels, banners, floating bars
  static const double sheet = 28; // modal bottom sheet top corners
  static const double xxl = 32; // hero panels & floating docks
  static const double pill = 999; // buttons, chips, nav items
}

/// Locked font scale (1.0) so dense cards and prices never clip.
const double appFontScale = 1.0;

/// Elevation presets — crisp, layered ambient shadows.
abstract final class Elev {
  static const card = [
    BoxShadow(color: Color(0x0A0B1F12), blurRadius: 16, offset: Offset(0, 4)),
    BoxShadow(color: Color(0x050B1F12), blurRadius: 4, offset: Offset(0, 1)),
  ];
  static const raised = [
    BoxShadow(color: Color(0x160B1F12), blurRadius: 28, offset: Offset(0, 10)),
    BoxShadow(color: Color(0x080B1F12), blurRadius: 6, offset: Offset(0, 2)),
  ];
}

/// Centralized consumer font scale (Section 1: AppFont scale).
abstract final class AppFont {
  static const double hero = 36;
  static const double display = 28;
  static const double headline = 24;
  static const double headlineSmall = 22;
  static const double titleXL = 20;
  static const double title = 18;
  static const double titleS = 17;
  static const double body = 16;
  static const double bodyM = 15;
  static const double bodyS = 14;
  static const double label = 13;
  static const double caption = 12;
  static const double captionS = 11;
  static const double micro = 10;
}

TextStyle _friendlyFont({
  required double fontSize,
  required double height,
  required double letterSpacing,
  required FontWeight fontWeight,
  required Color color,
  List<FontFeature>? fontFeatures,
}) => GoogleFonts.plusJakartaSans(
  fontSize: fontSize,
  height: height,
  letterSpacing: letterSpacing,
  fontWeight: fontWeight,
  color: color,
  fontFeatures: fontFeatures,
).copyWith(fontFamilyFallback: const ['.SF Pro Rounded', 'SF Pro Rounded']);

TextStyle _semanticFont({
  required double fontSize,
  required double height,
  required double letterSpacing,
  required FontWeight fontWeight,
  required Color color,
  List<FontFeature>? fontFeatures,
}) => GoogleFonts.inter(
  fontSize: fontSize,
  height: height,
  letterSpacing: letterSpacing,
  fontWeight: fontWeight,
  color: color,
  fontFeatures: fontFeatures,
);

/// Type scale: (size, line-height px, tight tracking)
class _Step {
  const _Step(this.size, this.line, this.tracking);
  final double size;
  final double line;
  final double tracking;
}

const _micro = _Step(AppFont.micro, 13, 0.1);
const _captionS = _Step(AppFont.captionS, 14, 0.05);
const _caption = _Step(AppFont.caption, 16, 0);
const _label = _Step(AppFont.label, 18, -0.15);
const _bodyS = _Step(AppFont.bodyS, 20, -0.15);
const _bodyM = _Step(AppFont.bodyM, 21, -0.2);
const _body = _Step(AppFont.body, 22, -0.25);
const _titleS = _Step(AppFont.titleS, 23, -0.3);
const _title = _Step(AppFont.title, 24, -0.3);
const _titleXL = _Step(AppFont.titleXL, 26, -0.35);
const _headlineSmall = _Step(AppFont.headlineSmall, 28, -0.35);
const _headline = _Step(AppFont.headline, 30, -0.4);
const _display = _Step(AppFont.display, 34, -0.45);
const _hero = _Step(AppFont.hero, 42, -0.5);

_Step _snap(double size) {
  if (size <= 10.2) return _micro;
  if (size <= 11.4) return _captionS;
  if (size <= 12.4) return _caption;
  if (size <= 13.4) return _label;
  if (size <= 14.4) return _bodyS;
  if (size <= 15.4) return _bodyM;
  if (size <= 16.4) return _body;
  if (size <= 17.4) return _titleS;
  if (size <= 18.8) return _title;
  if (size <= 20.8) return _titleXL;
  if (size <= 22.8) return _headlineSmall;
  if (size <= 25.8) return _headline;
  if (size <= 31.5) return _display;
  return _hero;
}

/// Builds a text style on the centralized [AppFont] scale.
/// Headings, prices, and pills automatically inherit tight negative tracking
/// (-0.3 to -0.5), while explicit [height], [spacing], and [tabular] overrides
/// remain respected.
TextStyle typeStyle(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.black,
  double? height,
  double? spacing,
  bool tabular = false,
  bool friendly = false,
}) {
  final s = _snap(size);
  final builder = friendly ? _friendlyFont : _semanticFont;
  return builder(
    fontSize: s.size,
    height: height ?? (s.line / s.size),
    letterSpacing: spacing ?? s.tracking,
    fontWeight: weight,
    color: color,
    fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
  );
}

/// Semantic typography roles (Inter + friendly rounded display tokens).
abstract final class AppText {
  static TextStyle formTitle(Color color) => typeStyle(
    AppFont.display,
    weight: FontWeight.w700,
    color: color,
    height: 34 / 28,
    spacing: -0.45,
    friendly: true,
  );

  static TextStyle sheetTitle(Color color) => typeStyle(
    AppFont.title,
    weight: FontWeight.w700,
    color: color,
    spacing: -0.3,
    friendly: true,
  );

  static TextStyle topBarTitle(Color color) => typeStyle(
    AppFont.body,
    weight: FontWeight.w600,
    color: color,
    spacing: -0.25,
    friendly: true,
  );

  static TextStyle fieldLabel(Color color) =>
      typeStyle(AppFont.bodyS, weight: FontWeight.w500, color: color);

  static TextStyle body(Color color) => typeStyle(
    AppFont.bodyS,
    weight: FontWeight.w400,
    color: color,
    height: 20 / 14,
  );

  static TextStyle caption(Color color) => typeStyle(
    AppFont.caption,
    weight: FontWeight.w400,
    color: color,
    height: 16 / 12,
  );

  /// Uppercase section header style with positive +0.5 tracking.
  static TextStyle sectionHeader(Color color) => typeStyle(
    AppFont.captionS,
    weight: FontWeight.w700,
    color: color,
    spacing: 0.55,
  );

  /// Price display style with tight negative tracking and tabular numerals.
  static TextStyle price(double size, {required Color color}) => typeStyle(
    size,
    weight: FontWeight.w800,
    color: color,
    spacing: size >= 20 ? -0.45 : -0.3,
    tabular: true,
    friendly: true,
  );
}

/// Material text theme built from the same scale.
TextTheme buildTextTheme(Color ink) {
  TextStyle t(_Step s, FontWeight w, {bool friendly = false}) =>
      (friendly ? _friendlyFont : _semanticFont)(
        fontSize: s.size,
        height: s.line / s.size,
        letterSpacing: s.tracking,
        fontWeight: w,
        color: ink,
      );
  return TextTheme(
    displayLarge: t(_hero, FontWeight.w800, friendly: true),
    displayMedium: t(_hero, FontWeight.w700, friendly: true),
    displaySmall: t(_display, FontWeight.w700, friendly: true),
    headlineLarge: t(_display, FontWeight.w700, friendly: true),
    headlineMedium: t(_headlineSmall, FontWeight.w700, friendly: true),
    headlineSmall: t(_titleXL, FontWeight.w700, friendly: true),
    titleLarge: t(_headlineSmall, FontWeight.w700, friendly: true),
    titleMedium: t(_body, FontWeight.w600, friendly: true),
    titleSmall: t(_bodyM, FontWeight.w600),
    bodyLarge: t(_body, FontWeight.w400),
    bodyMedium: t(_bodyS, FontWeight.w400),
    bodySmall: t(_label, FontWeight.w400),
    labelLarge: t(_bodyM, FontWeight.w600),
    labelMedium: t(_label, FontWeight.w600),
    labelSmall: t(_caption, FontWeight.w600),
  );
}
