import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 🎨 Advanced Theme System for DarY
/// World-class design inspired by Airbnb, Zillow, and Bayut

class DarYAdvancedColors {
  // Primary Palette
  static const primary = Color(0xFF1E8449);
  static const primaryDark = Color(0xFF145A32);
  static const primaryLight = Color(0xFF28B463);
  static const primarySuperLight = Color(0xFFE8F5E9);
  
  // Accent Palette
  static const accent = Color(0xFFF4D03F);
  static const accentDark = Color(0xFFF1C40F);
  static const accentLight = Color(0xFFFCF3CF);
  
  // Neutral Palette
  static const background = Color(0xFFF8F8F8);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceVariant = Color(0xFFF5F5F5);
  
  // Text Palette
  static const textPrimary = Color(0xFF2C3E50);
  static const textSecondary = Color(0xFF7F8C8D);
  static const textTertiary = Color(0xFFBDC3C7);
  static const textInverse = Color(0xFFFFFFFF);
  static const textDark = Color(0xFF2C3E50); // Alias for textPrimary
  static const textGrey = Color(0xFF7F8C8D); // Alias for textSecondary
  
  // Grey Palette
  static const grey = Color(0xFFBDC3C7);
  static const greyLight = Color(0xFFECF0F1);
  static const greyDark = Color(0xFF95A5A6);
  
  // Semantic Colors
  static const success = Color(0xFF27AE60);
  static const error = Color(0xFFE74C3C);
  static const warning = Color(0xFFF39C12);
  static const info = Color(0xFF3498DB);
  
  // Badge Colors
  static const featured = Color(0xFFF4D03F); // Gold for featured
  static const verified = Color(0xFF27AE60); // Green for verified
  static const newBadge = Color(0xFF3498DB); // Blue for new
  
  // Dark Mode
  static const backgroundDark = Color(0xFF121212);
  static const surfaceDark = Color(0xFF1E1E1E);
  static const surfaceVariantDark = Color(0xFF2C2C2C);
  
  // Gradients
  static const primaryGradient = LinearGradient(
    colors: [primary, primaryLight],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const accentGradient = LinearGradient(
    colors: [accent, accentDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const backgroundGradient = LinearGradient(
    colors: [Color(0xFFF8F8F8), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}

class DarYSpacing {
  static const double xs = 4.0;
  static const double sm = 8.0;
  static const double md = 16.0;
  static const double lg = 24.0;
  static const double xl = 32.0;
  static const double xxl = 48.0;
}

class DarYRadius {
  static const double sm = 8.0;
  static const double md = 12.0;
  static const double lg = 16.0;
  static const double xl = 24.0;
  static const double xxl = 32.0;
  static const double full = 999.0;
}

class DarYElevation {
  static const double none = 0.0;
  static const double sm = 2.0;
  static const double md = 4.0;
  static const double lg = 8.0;
  static const double xl = 16.0;
}

/// Advanced Light Theme
ThemeData get daryAdvancedLightTheme {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: DarYAdvancedColors.primary,
    primary: DarYAdvancedColors.primary,
    secondary: DarYAdvancedColors.accent,
    surface: DarYAdvancedColors.surface,
    background: DarYAdvancedColors.background,
    error: DarYAdvancedColors.error,
    brightness: Brightness.light,
  );

  final textTheme = GoogleFonts.cairoTextTheme().copyWith(
    displayLarge: GoogleFonts.cairo(
      fontSize: 57,
      fontWeight: FontWeight.bold,
      color: DarYAdvancedColors.textPrimary,
      height: 1.12,
      letterSpacing: -0.25,
    ),
    displayMedium: GoogleFonts.cairo(
      fontSize: 45,
      fontWeight: FontWeight.bold,
      color: DarYAdvancedColors.textPrimary,
      height: 1.16,
    ),
    displaySmall: GoogleFonts.cairo(
      fontSize: 36,
      fontWeight: FontWeight.bold,
      color: DarYAdvancedColors.textPrimary,
      height: 1.22,
    ),
    headlineLarge: GoogleFonts.cairo(
      fontSize: 32,
      fontWeight: FontWeight.bold,
      color: DarYAdvancedColors.textPrimary,
      height: 1.25,
    ),
    headlineMedium: GoogleFonts.cairo(
      fontSize: 28,
      fontWeight: FontWeight.w600,
      color: DarYAdvancedColors.textPrimary,
      height: 1.29,
    ),
    headlineSmall: GoogleFonts.cairo(
      fontSize: 24,
      fontWeight: FontWeight.w600,
      color: DarYAdvancedColors.textPrimary,
      height: 1.33,
    ),
    titleLarge: GoogleFonts.cairo(
      fontSize: 22,
      fontWeight: FontWeight.w600,
      color: DarYAdvancedColors.textPrimary,
      height: 1.27,
    ),
    titleMedium: GoogleFonts.cairo(
      fontSize: 16,
      fontWeight: FontWeight.w500,
      color: DarYAdvancedColors.textPrimary,
      height: 1.50,
      letterSpacing: 0.15,
    ),
    titleSmall: GoogleFonts.cairo(
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: DarYAdvancedColors.textPrimary,
      height: 1.43,
      letterSpacing: 0.1,
    ),
    bodyLarge: GoogleFonts.cairo(
      fontSize: 16,
      fontWeight: FontWeight.normal,
      color: DarYAdvancedColors.textPrimary,
      height: 1.50,
      letterSpacing: 0.5,
    ),
    bodyMedium: GoogleFonts.cairo(
      fontSize: 14,
      fontWeight: FontWeight.normal,
      color: DarYAdvancedColors.textPrimary,
      height: 1.43,
      letterSpacing: 0.25,
    ),
    bodySmall: GoogleFonts.cairo(
      fontSize: 12,
      fontWeight: FontWeight.normal,
      color: DarYAdvancedColors.textSecondary,
      height: 1.33,
      letterSpacing: 0.4,
    ),
    labelLarge: GoogleFonts.cairo(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: DarYAdvancedColors.textPrimary,
      height: 1.43,
      letterSpacing: 0.1,
    ),
    labelMedium: GoogleFonts.cairo(
      fontSize: 12,
      fontWeight: FontWeight.w600,
      color: DarYAdvancedColors.textPrimary,
      height: 1.33,
      letterSpacing: 0.5,
    ),
    labelSmall: GoogleFonts.cairo(
      fontSize: 11,
      fontWeight: FontWeight.w500,
      color: DarYAdvancedColors.textSecondary,
      height: 1.45,
      letterSpacing: 0.5,
    ),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    colorScheme: colorScheme,
    textTheme: textTheme,
    
    scaffoldBackgroundColor: DarYAdvancedColors.background,
    
    // AppBar
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: const IconThemeData(
        color: DarYAdvancedColors.textPrimary,
      ),
    ),
    
    // Card
    cardTheme: CardThemeData(
      color: DarYAdvancedColors.surface,
      elevation: DarYElevation.sm,
      shadowColor: Colors.black.withOpacity(0.08),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DarYRadius.lg),
      ),
      margin: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.sm,
      ),
    ),
    
    // Elevated Button
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: DarYAdvancedColors.primary,
        foregroundColor: DarYAdvancedColors.textInverse,
        elevation: DarYElevation.none,
        shadowColor: DarYAdvancedColors.primary.withOpacity(0.3),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DarYSpacing.lg,
          vertical: DarYSpacing.md,
        ),
        textStyle: textTheme.labelLarge,
      ),
    ),
    
    // Outlined Button
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: DarYAdvancedColors.primary,
        side: const BorderSide(
          color: DarYAdvancedColors.primary,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DarYRadius.md),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: DarYSpacing.lg,
          vertical: DarYSpacing.md,
        ),
        textStyle: textTheme.labelLarge,
      ),
    ),
    
    // Text Button
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: DarYAdvancedColors.primary,
        textStyle: textTheme.labelLarge,
      ),
    ),
    
    // FAB
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: DarYAdvancedColors.primary,
      foregroundColor: DarYAdvancedColors.textInverse,
      elevation: DarYElevation.lg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DarYRadius.lg),
      ),
    ),
    
    // Input
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: DarYAdvancedColors.surface,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.md,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DarYRadius.md),
        borderSide: BorderSide(
          color: DarYAdvancedColors.textTertiary.withOpacity(0.3),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DarYRadius.md),
        borderSide: BorderSide(
          color: DarYAdvancedColors.textTertiary.withOpacity(0.3),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DarYRadius.md),
        borderSide: const BorderSide(
          color: DarYAdvancedColors.primary,
          width: 2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(DarYRadius.md),
        borderSide: const BorderSide(
          color: DarYAdvancedColors.error,
          width: 1.5,
        ),
      ),
      labelStyle: textTheme.bodyMedium,
      hintStyle: textTheme.bodyMedium?.copyWith(
        color: DarYAdvancedColors.textTertiary,
      ),
    ),
    
    // Chip
    chipTheme: ChipThemeData(
      backgroundColor: DarYAdvancedColors.surfaceVariant,
      selectedColor: DarYAdvancedColors.primarySuperLight,
      labelStyle: textTheme.labelMedium,
      padding: const EdgeInsets.symmetric(
        horizontal: DarYSpacing.md,
        vertical: DarYSpacing.sm,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DarYRadius.full),
      ),
    ),
    
    // Bottom Navigation
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: DarYAdvancedColors.surface,
      selectedItemColor: DarYAdvancedColors.primary,
      unselectedItemColor: DarYAdvancedColors.textSecondary,
      selectedLabelStyle: textTheme.labelSmall,
      unselectedLabelStyle: textTheme.labelSmall,
      type: BottomNavigationBarType.fixed,
      elevation: DarYElevation.lg,
    ),
    
    // Divider
    dividerTheme: DividerThemeData(
      color: DarYAdvancedColors.textTertiary.withOpacity(0.2),
      thickness: 1,
      space: 1,
    ),
    
    // Dialog
    dialogTheme: DialogThemeData(
      backgroundColor: DarYAdvancedColors.surface,
      elevation: DarYElevation.xl,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DarYRadius.xl),
      ),
      titleTextStyle: textTheme.headlineSmall,
      contentTextStyle: textTheme.bodyMedium,
    ),
    
    // Bottom Sheet
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: DarYAdvancedColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(DarYRadius.xl),
        ),
      ),
      elevation: DarYElevation.xl,
    ),
    
    // Snackbar
    snackBarTheme: SnackBarThemeData(
      backgroundColor: DarYAdvancedColors.textPrimary,
      contentTextStyle: textTheme.bodyMedium?.copyWith(
        color: DarYAdvancedColors.textInverse,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(DarYRadius.md),
      ),
    ),
  );
}

/// Advanced Dark Theme
ThemeData get daryAdvancedDarkTheme {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: DarYAdvancedColors.primary,
    primary: DarYAdvancedColors.primaryLight,
    secondary: DarYAdvancedColors.accent,
    surface: DarYAdvancedColors.surfaceDark,
    background: DarYAdvancedColors.backgroundDark,
    error: DarYAdvancedColors.error,
    brightness: Brightness.dark,
  );

  final textTheme = GoogleFonts.cairoTextTheme(ThemeData.dark().textTheme);

  return daryAdvancedLightTheme.copyWith(
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: DarYAdvancedColors.backgroundDark,
    textTheme: textTheme,
    appBarTheme: daryAdvancedLightTheme.appBarTheme.copyWith(
      systemOverlayStyle: SystemUiOverlayStyle.light,
      titleTextStyle: textTheme.titleLarge,
      iconTheme: const IconThemeData(
        color: DarYAdvancedColors.textInverse,
      ),
    ),
    cardTheme: daryAdvancedLightTheme.cardTheme.copyWith(
      color: DarYAdvancedColors.surfaceDark,
    ),
    inputDecorationTheme: daryAdvancedLightTheme.inputDecorationTheme.copyWith(
      fillColor: DarYAdvancedColors.surfaceDark,
    ),
  );
}

/// Theme Mode Provider
final advancedThemeModeProvider = StateProvider<ThemeMode>((ref) => ThemeMode.light);

