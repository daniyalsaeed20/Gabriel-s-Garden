import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  // Child-friendly vibrant color palette
  static const Color primaryGreen = Color(0xFF4CAF50);
  static const Color primaryGreenLight = Color(0xFF66BB6A);
  static const Color secondaryYellow = Color(0xFFFFC107);
  static const Color secondaryOrange = Color(0xFFFF9800);
  static const Color accentPink = Color(0xFFE91E63);
  static const Color accentPurple = Color(0xFF9C27B0);
  static const Color accentBlue = Color(0xFF2196F3); // Vibrant blue
  static const Color accentBlueLight = Color(0xFF42A5F5); // Lighter blue
  static const Color backgroundPastel = Color(0xFFF3E5F5);
  static const Color backgroundGreen = Color(0xFFE8F5E9);
  static const Color textDark = Color(0xFF1A1A1A);
  static const Color textMedium = Color(0xFF424242);
  static const Color surfaceWhite = Color(0xFFFFFFFF);

  static final ThemeData lightTheme = ThemeData(
    // Define the color scheme with vibrant child-friendly colors
    scaffoldBackgroundColor: backgroundGreen,
    colorScheme: const ColorScheme.light(
      primary: primaryGreen, // Bright green for primary actions
      onPrimary: Colors.white,
      secondary: secondaryYellow, // Warm yellow for secondary elements
      onSecondary: textDark,
      tertiary: accentPink, // Playful pink for accents
      background: backgroundGreen, // Soft pastel green background
      onBackground: textDark, // Dark text for readability
      surface: surfaceWhite, // White for card backgrounds
      onSurface: textDark,
      outline: Color(0xFFB0BEC5), // Softer outline color
      error: Color(0xFFE53935), // Child-friendly red
      onError: Colors.white,
    ),

    // Define text themes with child-friendly fonts
     textTheme: TextTheme(
      headlineLarge: GoogleFonts.fredoka(
        fontSize: 32.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        letterSpacing: 0.5,
      ),
      headlineMedium: GoogleFonts.fredoka(
        fontSize: 26.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        letterSpacing: 0.5,
      ),
      headlineSmall: GoogleFonts.fredoka(
        fontSize: 22.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        letterSpacing: 0.5,
      ),
      titleLarge: GoogleFonts.nunito(
        fontSize: 22.sp,
        fontWeight: FontWeight.w700,
        color: textDark,
      ),
      titleMedium: GoogleFonts.nunito(
        fontSize: 20.sp,
        fontWeight: FontWeight.w600,
        color: textDark,
      ),
      titleSmall: GoogleFonts.nunito(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: textMedium,
      ),
      bodyLarge: GoogleFonts.nunito(
        fontSize: 18.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        height: 1.5,
      ),
      bodyMedium: GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        height: 1.5,
      ),
      bodySmall: GoogleFonts.nunito(
        fontSize: 14.sp,
        fontWeight: FontWeight.w400,
        color: textMedium,
        height: 1.4,
      ),
      labelLarge: GoogleFonts.nunito(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: primaryGreen,
      ),
      labelMedium: GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: textMedium,
      ),
      labelSmall: GoogleFonts.nunito(
        fontSize: 14.sp,
                fontWeight: FontWeight.w500,
        color: textMedium,
      ),
    ),

    // Define button styles with vibrant colors and rounded corners
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: primaryGreen,
        foregroundColor: Colors.white,
        elevation: 4,
        shadowColor: primaryGreen.withOpacity(0.4),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 32.r, vertical: 18.r),
        minimumSize: Size(120.w, 56.h),
        textStyle: GoogleFonts.nunito(
          fontSize: 18.sp,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.5,
        ),
      ),
    ),

    // Define app bar styles
    appBarTheme: AppBarTheme(
      backgroundColor: backgroundGreen,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: textDark, size: 28.r),
      titleTextStyle: GoogleFonts.fredoka(
        fontSize: 24.sp,
        fontWeight: FontWeight.w400,
        color: textDark,
        letterSpacing: 0.5,
      ),
    ),

    // Define bottom navigation bar styles
    bottomNavigationBarTheme: BottomNavigationBarThemeData(
      backgroundColor: surfaceWhite,
      selectedItemColor: primaryGreen,
      unselectedItemColor: Color(0xFF9E9E9E),
      selectedLabelStyle: GoogleFonts.nunito(
        fontSize: 12.sp,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: GoogleFonts.nunito(
        fontSize: 12.sp,
        fontWeight: FontWeight.w500,
      ),
      elevation: 12,
      type: BottomNavigationBarType.fixed,
      selectedIconTheme: IconThemeData(size: 28.r),
      unselectedIconTheme: IconThemeData(size: 24.r),
    ),

    // Card theme with rounded corners
    cardTheme: CardThemeData(
      color: surfaceWhite,
      elevation: 4,
      shadowColor: Colors.black.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
    ),

    // Input decoration theme
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: surfaceWhite,
      contentPadding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 18.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 2),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: Color(0xFFE0E0E0), width: 2),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: primaryGreen, width: 3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(20.r),
        borderSide: BorderSide(color: Color(0xFFE53935), width: 2),
      ),
      labelStyle: GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w500,
        color: textMedium,
      ),
      hintStyle: GoogleFonts.nunito(
        fontSize: 16.sp,
        fontWeight: FontWeight.w400,
        color: Color(0xFF9E9E9E),
      ),
    ),
  );
}
