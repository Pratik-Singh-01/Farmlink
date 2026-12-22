import 'package:flutter/material.dart';

/// Farmlink design system: a calm light canvas, white cards with soft
/// shadows, one confident green brand colour and tinted accents.
class FL {
  // Brand
  static const green = Color(0xFF16A34A); // primary
  static const greenDark = Color(0xFF15803D);
  static const greenDeep = Color(0xFF0B3B24); // hero gradients
  static const leaf = Color(0xFF22C55E);
  static const lime = Color(0xFFA3E635);
  static const sun = Color(0xFFF59E0B);

  // Neutrals
  static const cream = Color(0xFFF6F7F4); // app background
  static const surface = Colors.white;
  static const subtle = Color(0xFFF1F3EF); // inputs, chips, hover fills
  static const line = Color(0xFFE6E9E4); // hairline borders
  static const ink = Color(0xFF101828); // primary text
  static const muted = Color(0xFF667085); // secondary text

  // Soft tints (backgrounds of icon chips, selected states, badges)
  static const listings = Color(0xFFDCFCE7); // green
  static const inventory = Color(0xFFFFE4E6); // rose
  static const analytics = Color(0xFFFEF3C7); // amber
  static const orders = Color(0xFFDBEAFE); // blue
  static const quality = Color(0xFFE0F2FE); // sky
  static const suggest = Color(0xFFEDE9FE); // violet
  static const negotiate = Color(0xFFCCFBF1); // teal
  static const market = Color(0xFFFFEDD5); // orange
  static const profit = Color(0xFFECFCCB); // lime

  // Status
  static const accept = Color(0xFF16A34A);
  static const decline = Color(0xFFE11D48);
  static const warn = Color(0xFFEA580C);

  /// The strong colour that goes with a soft tint (for icons and text on it).
  static final _strongMap = {
    listings: const Color(0xFF15803D),
    inventory: const Color(0xFFE11D48),
    analytics: const Color(0xFFB45309),
    orders: const Color(0xFF2563EB),
    quality: const Color(0xFF0284C7),
    suggest: const Color(0xFF7C3AED),
    negotiate: const Color(0xFF0F766E),
    market: const Color(0xFFEA580C),
    profit: const Color(0xFF4D7C0F),
  };

  static Color strong(Color tint) {
    final known = _strongMap[tint];
    if (known != null) return known;
    final hsl = HSLColor.fromColor(tint);
    return hsl.withLightness(0.35).withSaturation((hsl.saturation + 0.2).clamp(0.0, 1.0)).toColor();
  }

  static const heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [greenDeep, Color(0xFF14532D), green],
  );

  static ThemeData theme() {
    final scheme = ColorScheme.fromSeed(
      seedColor: green,
      primary: green,
      secondary: sun,
      surface: surface,
    );
    const radius = 14.0;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme, fontFamily: 'Jakarta');
    return base.copyWith(
      scaffoldBackgroundColor: cream,
      textTheme: base.textTheme.apply(bodyColor: ink, displayColor: ink),
      splashFactory: InkSparkle.splashFactory,
      appBarTheme: const AppBarTheme(
        backgroundColor: cream,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      dividerTheme: const DividerThemeData(color: line, thickness: 1, space: 1),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        labelStyle: const TextStyle(color: muted),
        hintStyle: const TextStyle(color: muted),
        prefixIconColor: muted,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: const BorderSide(color: line)),
        enabledBorder:
            OutlineInputBorder(borderRadius: BorderRadius.circular(radius), borderSide: const BorderSide(color: line)),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(radius), borderSide: const BorderSide(color: green, width: 1.6)),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: green,
          foregroundColor: Colors.white,
          disabledBackgroundColor: line,
          minimumSize: const Size(48, 52),
          shape: const StadiumBorder(),
          elevation: 0,
          textStyle: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, fontFamily: 'Jakarta'),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ink,
          backgroundColor: surface,
          minimumSize: const Size(48, 50),
          side: const BorderSide(color: line, width: 1.2),
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, fontFamily: 'Jakarta'),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: greenDark,
          shape: const StadiumBorder(),
          textStyle: const TextStyle(fontWeight: FontWeight.w600, fontFamily: 'Jakarta'),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: surface,
        selectedColor: ink,
        side: const BorderSide(color: line),
        shape: const StadiumBorder(),
        labelStyle: const TextStyle(color: ink, fontWeight: FontWeight.w600, fontFamily: 'Jakarta'),
        secondaryLabelStyle: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontFamily: 'Jakarta'),
        checkmarkColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: line)),
      ),
      listTileTheme: const ListTileThemeData(iconColor: muted),
      tabBarTheme: const TabBarThemeData(
        labelColor: ink,
        unselectedLabelColor: muted,
        indicatorColor: green,
        dividerColor: line,
        labelStyle: TextStyle(fontWeight: FontWeight.w700, fontFamily: 'Jakarta'),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontFamily: 'Jakarta'),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: ink,
        contentTextStyle: const TextStyle(color: Colors.white, fontFamily: 'Jakarta'),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: ink,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: StadiumBorder(),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((s) => Colors.white),
        trackColor: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.selected) ? green : line),
        trackOutlineColor: WidgetStateProperty.all(Colors.transparent),
      ),
    );
  }

  /// White card with a hairline border and a soft, wide shadow.
  static BoxDecoration card({Color color = Colors.white, double radius = 20}) => BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: color == Colors.white ? line : color.withValues(alpha: 0.0)),
        boxShadow: color == Colors.white
            ? [BoxShadow(color: const Color(0xFF101828).withValues(alpha: 0.04), blurRadius: 24, offset: const Offset(0, 8))]
            : null,
      );

  static BoxDecoration hero({double radius = 24}) => BoxDecoration(
        gradient: heroGradient,
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [BoxShadow(color: greenDeep.withValues(alpha: 0.25), blurRadius: 24, offset: const Offset(0, 10))],
      );
}
