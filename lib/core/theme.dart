import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'design.dart';
import 'transitions.dart';

export 'design.dart';
export 'transitions.dart';

// --- Brand palette (names kept from the old green brand; values are now the logo red) ---
const kBrandGreen = Color(0xFFD9252C); // primary actions, active states
const kBuyGreen = Color(0xFFB01E24); // strong confirm (Buy Now)
const kDarkGreen = Color(0xFF4A0D11); // deep surfaces
const kGreen = Color(0xFF1F9D55); // success text / icons
const kAccent = Color(0xFFEA6A2A); // promos, badges, selection outline
const kBrown = Color(0xFF8E2A14); // add-to-cart accent

// --- Neutrals & surfaces ---------------------------------------------------
const kInk = Color(0xFF16161A); // primary text and icons
const kMuted = Color(0xFF5E6068); // secondary text
const kSubtle = Color(0xFF94969E); // captions, disabled
const kCanvas = Color(0xFFF7F6F4); // warm off-white canvas
const kSurface = Color(0xFFFFFFFF); // elevated card surface
const kSurfaceMuted = Color(0xFFF2F1EE); // inset wells inside cards
const kBorder = Color(0xFFE9E7E3); // 1px hairline border
const kBarGrey = Color(0x1F16161A); // subtle dividers / tracks
const kPanel = Color(0xFFF2F1EE); // inset container fill

// --- Surface tints (per product family) ------------------------------------
const kBeige = Color(0xFFF5EEE6);
const kPeach = Color(0xFFF3EAE3);
const kMint = Color(0xFFE9EEF0);
const kSoftGreen = Color(0xFFFDECEC); // soft brand tint (selected / applied)
const kSoftPeach = Color(0xFFFFE5D4); // warm gradient end
const kFavorite = Color(0xFFE5383B); // filled heart

// Light ends of the promo gradients.
const kAccentLight = Color(0xFFF49A4E);
const kGreenLight = Color(0xFFEF5A60);
const kDarkGreenLight = Color(0xFF8A2227);
const kFacebook = Color(0xFF1877F2);

// --- Status ----------------------------------------------------------------
const kDanger = Color(0xFFD32F2F);
const kWarning = Color(0xFFE08A00);
const kInfo = Color(0xFF0EA5E9);

const kTaka = '৳';

/// Semantic body/label text (SF Pro Rounded, fixed font scale).
TextStyle dm(
  double size, {
  FontWeight weight = FontWeight.w400,
  Color color = kInk,
  double? height,
  double? spacing,
  bool tabular = false,
}) => typeStyle(
  size,
  weight: weight,
  color: color,
  height: height,
  spacing: spacing,
  tabular: tabular,
  friendly: false,
);

/// Consumer headings & prices (friendly rounded style with tight tracking).
TextStyle urbanist(
  double size, {
  FontWeight weight = FontWeight.w700,
  Color color = kInk,
  double? height,
  double? spacing,
  bool tabular = false,
}) => typeStyle(
  size,
  weight: weight,
  color: color,
  height: height,
  spacing: spacing,
  tabular: tabular,
  friendly: true,
);

/// Estimated delivery date, a few days from now (e.g. "3 Dec").
String deliveryEta([int days = 5]) {
  final d = DateTime.now().add(Duration(days: days));
  const m = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${d.day} ${m[d.month - 1]}';
}

String money(double v) => '$kTaka${v.toStringAsFixed(2)}';

/// A price shown as a range ("৳530–1,030"); one value when both ends match.
String moneyRange(double lo, double hi) {
  String n(double v) => v.round().toString().replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => ',',
  );
  return lo.round() == hi.round()
      ? '$kTaka${n(lo)}'
      : '$kTaka${n(lo)}–${n(hi)}';
}

/// Formats currency cleanly without trailing `.00` for whole numbers.
String moneyCompact(double v) =>
    v % 1 == 0 ? '$kTaka${v.toStringAsFixed(0)}' : money(v);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kBrandGreen,
    primary: kBrandGreen,
    surface: kSurface,
    error: kDanger,
  );
  final text = buildTextTheme(kInk);
  return ThemeData(
    useMaterial3: true,
    fontFamily: kFontFamily,
    colorScheme: scheme,
    scaffoldBackgroundColor: Colors.transparent,
    textTheme: text,
    primaryTextTheme: text,
    splashFactory: InkSparkle.splashFactory,
    appBarTheme: const AppBarTheme(
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      backgroundColor: Colors.transparent,
    ),
    pageTransitionsTheme: const PageTransitionsTheme(
      builders: {
        TargetPlatform.android: SmoothPageTransitionsBuilder(
          backgroundColor: kCanvas,
          primaryGlow: kBrandGreen,
          accentGlow: kAccent,
        ),
        TargetPlatform.iOS: SmoothPageTransitionsBuilder(
          backgroundColor: kCanvas,
          primaryGlow: kBrandGreen,
          accentGlow: kAccent,
        ),
        TargetPlatform.macOS: SmoothPageTransitionsBuilder(
          backgroundColor: kCanvas,
          primaryGlow: kBrandGreen,
          accentGlow: kAccent,
        ),
      },
    ),
    dividerTheme: const DividerThemeData(
      color: kBorder,
      thickness: 1,
      space: 1,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: kInk,
      contentTextStyle: typeStyle(
        14,
        weight: FontWeight.w500,
        color: Colors.white,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.lg)),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: kSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Rd.xl)),
      titleTextStyle: text.titleLarge,
      contentTextStyle: text.bodyMedium,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: kSurfaceMuted,
      selectedColor: kBrandGreen.withValues(alpha: 0.14),
      side: const BorderSide(color: kBorder),
      shape: const StadiumBorder(),
      labelStyle: typeStyle(12, weight: FontWeight.w600, color: kInk),
      padding: const EdgeInsets.symmetric(horizontal: Sp.x2),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: kSurface,
      showDragHandle: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(Rd.sheet)),
      ),
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.all(Colors.white),
      trackColor: WidgetStateProperty.resolveWith(
        (s) => s.contains(WidgetState.selected) ? kBrandGreen : kSubtle,
      ),
      trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        minimumSize: const Size(48, 48),
        textStyle: typeStyle(14, weight: FontWeight.w600),
      ),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: kInk,
      foregroundColor: Colors.white,
      shape: StadiumBorder(),
    ),
  );
}
