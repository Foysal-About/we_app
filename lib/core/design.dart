/// WE design system — the single source of truth for spacing, shape, type
/// and elevation. Colours live in theme.dart next to the ThemeData.
///
/// Principles (from the research behind this file):
///  * 4pt base unit; layout uses 8pt steps.
///  * One typeface (Nunito) in a small, role-based type scale
///    (Apple HIG: 11 / 12 / 13 / 15 / 17 / 20 / 22 / 28 / 34).
///  * A short radius scale so every surface family looks related.
///  * Controls are 48dp tall (comfortable touch target).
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
}

/// Corner radius scale.
abstract final class Rd {
  static const double sm = 8; // tags, tiny chips
  static const double md = 12; // thumbnails, inputs inside sheets
  static const double lg = 16; // cards, fields, tiles
  static const double xl = 24; // panels, banners, floating bars
  static const double xxl = 32; // top of sheets and page panels
  static const double pill = 999; // buttons, chips, nav items
}

/// Elevation presets.
abstract final class Elev {
  static const card = [
    BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, 3)),
  ];
  static const raised = [
    BoxShadow(color: Color(0x1F000000), blurRadius: 20, offset: Offset(0, 8)),
  ];
}

/// Nunito: rounded terminals like SF Pro Rounded, which is Apple-licensed and
/// cannot be bundled (Flutter also cannot reach the iOS rounded system font).
TextStyle _font({
  required double fontSize,
  required double height,
  required double letterSpacing,
  required FontWeight fontWeight,
  required Color color,
}) => GoogleFonts.nunito(
  fontSize: fontSize,
  height: height,
  letterSpacing: letterSpacing,
  fontWeight: fontWeight,
  color: color,
);

/// Type scale: every text in the app resolves to one of these sizes.
/// (size, line-height px, tracking)
class _Step {
  const _Step(this.size, this.line, this.tracking);
  final double size;
  final double line;
  final double tracking;
}

// Apple HIG iOS type scale (pt / line height).
const _caption2 = _Step(11, 13, 0.1);
const _caption = _Step(12, 16, 0);
const _footnote = _Step(13, 18, -0.1);
const _subhead = _Step(15, 20, -0.2);
const _body = _Step(17, 22, -0.4);
const _title3 = _Step(20, 25, -0.4);
const _title2 = _Step(22, 28, -0.3);
const _title1 = _Step(28, 34, 0.3);
const _largeTitle = _Step(34, 41, 0.4);

/// Call sites were written against an older scale; each requested size is
/// snapped to the nearest HIG step so screens can never drift off-scale.
_Step _snap(double size) {
  if (size <= 10.5) return _caption2; //  8–10  -> 11
  if (size <= 11.5) return _caption; //   11    -> 12
  if (size < 13.5) return _footnote; //   12–13 -> 13
  if (size <= 15.5) return _subhead; //   14–15 -> 15
  if (size <= 19.5) return _body; //     16–19 -> 17
  if (size <= 22.5) return _title3; //    20–22 -> 20
  if (size <= 27.5) return _title2; //    23–27 -> 22
  if (size <= 31.5) return _title1; //    28–31 -> 28
  return _largeTitle; //                  32+   -> 34
}

/// One step lighter than requested: SF Pro Rounded reads heavier than the
/// font this app was first written for.
FontWeight _lighter(FontWeight w) => switch (w.value) {
  >= 800 => FontWeight.w700,
  700 => FontWeight.w600,
  _ => w,
};

/// Builds a text style on the type scale. Any requested size is snapped to
/// the nearest step so screens can never drift off-scale.
TextStyle typeStyle(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = Colors.black,
}) {
  final s = _snap(size);
  return _font(
    fontSize: s.size,
    height: s.line / s.size,
    letterSpacing: s.tracking,
    fontWeight: _lighter(weight),
    color: color,
  );
}

/// Material text theme built from the same scale.
TextTheme buildTextTheme(Color ink) {
  TextStyle t(_Step s, FontWeight w) => _font(
    fontSize: s.size,
    height: s.line / s.size,
    letterSpacing: s.tracking,
    fontWeight: w,
    color: ink,
  );
  return TextTheme(
    displayLarge: t(_largeTitle, FontWeight.w700),
    displayMedium: t(_largeTitle, FontWeight.w700),
    displaySmall: t(_title1, FontWeight.w700),
    headlineLarge: t(_title1, FontWeight.w700),
    headlineMedium: t(_title2, FontWeight.w600),
    headlineSmall: t(_title3, FontWeight.w600),
    titleLarge: t(_title2, FontWeight.w600),
    titleMedium: t(_body, FontWeight.w600),
    titleSmall: t(_subhead, FontWeight.w600),
    bodyLarge: t(_body, FontWeight.w400),
    bodyMedium: t(_subhead, FontWeight.w400),
    bodySmall: t(_footnote, FontWeight.w400),
    labelLarge: t(_subhead, FontWeight.w600),
    labelMedium: t(_footnote, FontWeight.w500),
    labelSmall: t(_caption, FontWeight.w500),
  );
}
