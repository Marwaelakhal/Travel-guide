import "package:google_fonts/google_fonts.dart";
import "package:material_ui/material_ui.dart";

/// Google Fonts load from the internet. Tests set this to false
/// (no internet there) so the app falls back to built-in fonts.
bool useGoogleFonts = true;

/// Colors taken from the team's Figma design.
class AppColors {
  /// Dark teal of the buttons.
  static const ink = Color(0xFF1F4A4F);

  /// Mint of the login card and the tiles panel.
  static const mint = Color(0xFFC6E6E1);
  static const mintLight = Color(0xFFE6F4F1);

  static const teal = ink;
  static const tealDark = Color(0xFF163639);
  static const sand = Color(0xFFFFFFFF);
  static const card = Colors.white;
  static const gold = Color(0xFFE2A93B);
  static const red = Color(0xFFC8372D);
  static const redSoft = Color(0xFFFBE4E2);
  static const text = Color(0xFF1D2B2E);
  static const muted = Color(0xFF56676A);
  static const border = Color(0xFFD5E8E4);
}

/// Serif headings (Playfair Display), like the Figma titles.
TextStyle serif({
  double size = 22,
  FontWeight weight = FontWeight.w600,
  Color color = AppColors.text,
  FontStyle style = FontStyle.normal,
}) {
  final base = TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    fontStyle: style,
  );
  return useGoogleFonts
      ? GoogleFonts.playfairDisplay(textStyle: base)
      : base.copyWith(fontFamily: "serif");
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.ink,
      primary: AppColors.ink,
      surface: Colors.white,
    ),
    scaffoldBackgroundColor: Colors.white,
  );
  final text = useGoogleFonts
      ? GoogleFonts.poppinsTextTheme(base.textTheme)
      : base.textTheme;
  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(12),
    borderSide: const BorderSide(color: AppColors.ink, width: 1.2),
  );
  return base.copyWith(
    textTheme: text.apply(
      bodyColor: AppColors.text,
      displayColor: AppColors.text,
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      foregroundColor: AppColors.text,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: Colors.white,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.mintLight,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      hintStyle: const TextStyle(color: AppColors.muted, fontSize: 13),
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(
        borderSide: const BorderSide(color: AppColors.ink, width: 2),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.ink,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        textStyle: serif(size: 17, color: Colors.white),
      ),
    ),
    chipTheme: base.chipTheme.copyWith(
      backgroundColor: Colors.white,
      selectedColor: AppColors.ink,
      checkmarkColor: Colors.white,
      // White text on the dark selected chip, dark text otherwise.
      labelStyle: TextStyle(
        color: WidgetStateColor.resolveWith(
          (s) =>
              s.contains(WidgetState.selected) ? Colors.white : AppColors.ink,
        ),
        fontWeight: FontWeight.w500,
      ),
      side: const BorderSide(color: AppColors.ink),
      shape: const StadiumBorder(),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.mint,
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
      ),
    ),
  );
}
