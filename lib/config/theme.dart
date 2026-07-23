import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _seedColor = Color(0xFF0D9488);

final lightColorScheme = ColorScheme.fromSeed(
  seedColor: _seedColor,
  brightness: Brightness.light,
  primary: const Color(0xFF0D9488),
  onPrimary: Colors.white,
  primaryContainer: const Color(0xFFCCFBF1),
  onPrimaryContainer: const Color(0xFF064E3B),
  secondary: const Color(0xFFF59E0B),
  onSecondary: Colors.white,
  secondaryContainer: const Color(0xFFFEF3C7),
  onSecondaryContainer: const Color(0xFF78350F),
  surface: const Color(0xFFFAFAFA),
  onSurface: const Color(0xFF171717),
  surfaceContainerLowest: Colors.white,
  surfaceContainerLow: const Color(0xFFF5F5F5),
  surfaceContainer: const Color(0xFFE5E5E5),
  error: const Color(0xFFEF4444),
  onError: Colors.white,
);

final darkColorScheme = ColorScheme.fromSeed(
  seedColor: _seedColor,
  brightness: Brightness.dark,
  primary: const Color(0xFF2DD4BF),
  onPrimary: const Color(0xFF064E3B),
  primaryContainer: const Color(0xFF0F766E),
  onPrimaryContainer: const Color(0xFFCCFBF1),
  secondary: const Color(0xFFFBBF24),
  onSecondary: const Color(0xFF78350F),
  secondaryContainer: const Color(0xFFB45309),
  onSecondaryContainer: const Color(0xFFFEF3C7),
  surface: const Color(0xFF171717),
  onSurface: const Color(0xFFF5F5F5),
  surfaceContainerLowest: const Color(0xFF0A0A0A),
  surfaceContainerLow: const Color(0xFF1F1F1F),
  surfaceContainer: const Color(0xFF262626),
  error: const Color(0xFFF87171),
  onError: const Color(0xFF7F1D1D),
);

AppBarTheme _appBarTheme(ColorScheme cs) => AppBarTheme(
      centerTitle: false,
      elevation: 0,
      scrolledUnderElevation: 1,
      backgroundColor: cs.surface,
      foregroundColor: cs.onSurface,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        color: cs.onSurface,
      ),
    );

CardTheme _cardTheme(ColorScheme cs) => CardTheme(
      elevation: 0,
      color: cs.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: cs.outlineVariant.withOpacity(0.3)),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 0, vertical: 4),
    );

InputDecorationTheme _inputTheme(ColorScheme cs) => InputDecorationTheme(
      filled: true,
      fillColor: cs.surfaceContainerLow,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.outline.withOpacity(0.3)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.outline.withOpacity(0.3)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: cs.error),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      hintStyle: TextStyle(color: cs.onSurface.withOpacity(0.4)),
      labelStyle: TextStyle(color: cs.onSurface.withOpacity(0.6)),
    );

ElevatedButtonThemeData _elevatedButtonTheme(ColorScheme cs) =>
    ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 0,
        shadowColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );

OutlinedButtonThemeData _outlinedButtonTheme(ColorScheme cs) =>
    OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(double.infinity, 52),
        foregroundColor: cs.primary,
        side: BorderSide(color: cs.outline.withOpacity(0.4)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        textStyle: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
      ),
    );

FloatingActionButtonThemeData _fabTheme(ColorScheme cs) =>
    FloatingActionButtonThemeData(
      backgroundColor: cs.primary,
      foregroundColor: cs.onPrimary,
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
    );

NavigationBarThemeData _navBarTheme(ColorScheme cs) => NavigationBarThemeData(
      elevation: 0,
      backgroundColor: cs.surface,
      indicatorColor: cs.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: cs.primary,
          );
        }
        return TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w400,
          color: cs.onSurface.withOpacity(0.6),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.selected)) {
          return IconThemeData(color: cs.primary, size: 24);
        }
        return IconThemeData(color: cs.onSurface.withOpacity(0.5), size: 24);
      }),
    );

ChipThemeData _chipTheme(ColorScheme cs) => ChipThemeData(
      backgroundColor: cs.surfaceContainerLow,
      selectedColor: cs.primaryContainer,
      labelStyle: TextStyle(color: cs.onSurface, fontSize: 13),
      side: BorderSide.none,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    );



ThemeData get lightTheme {
  final cs = lightColorScheme;
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    brightness: Brightness.light,
    scaffoldBackgroundColor: cs.surface,
    appBarTheme: _appBarTheme(cs),
    cardTheme: _cardTheme(cs),
    inputDecorationTheme: _inputTheme(cs),
    elevatedButtonTheme: _elevatedButtonTheme(cs),
    outlinedButtonTheme: _outlinedButtonTheme(cs),
    floatingActionButtonTheme: _fabTheme(cs),
    navigationBarTheme: _navBarTheme(cs),
    chipTheme: _chipTheme(cs),
    dividerTheme: DividerThemeData(
      color: cs.outline.withOpacity(0.15),
      thickness: 1,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
      headlineMedium:
          TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      titleLarge: TextStyle(fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, height: 1.3),
      labelLarge: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      labelMedium: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
      labelSmall: TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
    ),
  );
}

ThemeData get darkTheme {
  final cs = darkColorScheme;
  return ThemeData(
    useMaterial3: true,
    colorScheme: cs,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: cs.surface,
    appBarTheme: _appBarTheme(cs),
    cardTheme: _cardTheme(cs),
    inputDecorationTheme: _inputTheme(cs),
    elevatedButtonTheme: _elevatedButtonTheme(cs),
    outlinedButtonTheme: _outlinedButtonTheme(cs),
    floatingActionButtonTheme: _fabTheme(cs),
    navigationBarTheme: _navBarTheme(cs),
    chipTheme: _chipTheme(cs),
    dividerTheme: DividerThemeData(
      color: cs.outline.withOpacity(0.15),
      thickness: 1,
    ),
    listTileTheme: ListTileThemeData(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ),
    dialogTheme: DialogTheme(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
    ),
    textTheme: const TextTheme(
      displaySmall: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -1),
      headlineMedium:
          TextStyle(fontWeight: FontWeight.w700, letterSpacing: -0.5),
      titleLarge: TextStyle(fontWeight: FontWeight.w700),
      titleMedium: TextStyle(fontWeight: FontWeight.w600),
      titleSmall: TextStyle(fontWeight: FontWeight.w600),
      bodyLarge: TextStyle(fontSize: 16, height: 1.5),
      bodyMedium: TextStyle(fontSize: 14, height: 1.4),
      bodySmall: TextStyle(fontSize: 12, height: 1.3),
      labelLarge: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      labelMedium: TextStyle(fontWeight: FontWeight.w500, fontSize: 12),
      labelSmall: TextStyle(fontWeight: FontWeight.w500, fontSize: 10),
    ),
  );
}
