import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';

class AppTheme {
  static final ThemeData lightTheme = ThemeData(
    // Define the color scheme
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    colorScheme: const ColorScheme.light(
      primary: Color(0xFF636AE8), // A blue for primary actions
      onPrimary: Colors.white,
      secondary: Color(0xFFE2E2F5), // A lighter purple for secondary elements
      onSecondary: Color(0xFF6A60A9),
      tertiary: Color(0xFFE8618C), // A purple for secondary actions
      // tertiary: Color(0xFFB39DDB), // A medium purple for accents
      background: Color(0xFFF9F9F9), // Light off-white for the background
      onBackground: Color(0xFF1C1C1E), // Dark gray for text
      surface: Color(0xFFFFFFFF), // White for card backgrounds
      onSurface: Color(0xFF1C1C1E),
      outline: Color(0xFFDEE1E6),

    ),

    // Define text themes
     textTheme: TextTheme(
      headlineLarge: GoogleFonts.archivo(
        fontSize: 28.sp,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1C1C1E),
      ),
      headlineMedium: GoogleFonts.archivo(
        fontSize: 22.sp,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1C1C1E),
      ),
      headlineSmall: GoogleFonts.archivo(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1C1C1E),
      ),
      titleLarge: GoogleFonts.inter(
        fontSize: 18.sp,
        fontWeight: FontWeight.w600,
        color: Color(0xFF565D6D),
      ),
      titleMedium: GoogleFonts.inter(
        fontSize: 16.sp,
        fontWeight: FontWeight.w600,
        color: Color(0xFF565D6D),
      ),
      titleSmall: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: Color(0xFF565D6D),
      ),
      bodyLarge: GoogleFonts.inter(
        fontSize: 16.sp,
        color: Color(0xFF171A1F), // Slightly lighter gray for body text
      ),
      bodyMedium: GoogleFonts.inter(
        fontSize: 14.sp,
        color: Color(0xFF171A1F),
      ),
      labelLarge: GoogleFonts.inter(
        fontSize: 14.sp,
        fontWeight: FontWeight.w500,
        color: Color(0xFF6A60A9),
      ),
    ),


    // Define button styles
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF636AE8),
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.r),
        ),
        padding: EdgeInsets.symmetric(horizontal: 24.r, vertical: 16.r),
        
        textStyle:  GoogleFonts.archivo(
          fontSize: 16.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
    // Define app bar styles
    appBarTheme: AppBarTheme(
      backgroundColor: Color(0xFFF9F9F9),
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF1C1C1E), size: 24.r),
      titleTextStyle: GoogleFonts.archivo(
        fontSize: 18.sp,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1C1C1E),
      ),
    ),

    // Define bottom navigation bar styles
    bottomNavigationBarTheme: const BottomNavigationBarThemeData(
      backgroundColor: Colors.white,
      selectedItemColor: Color(0xFF6A60A9),
      unselectedItemColor: Color(0xFFB39DDB),
      elevation: 8,
      type: BottomNavigationBarType.fixed,
    ),

  );
}