import 'package:material_ui/material_ui.dart';

class AppColors {
  static const Color plum = Color(0xFF6B2D5C);     
  static const Color peach = Color(0xFFE8A598);    
  static const Color cream = Color(0xFFFFF8F5);    
  static const Color charcoal = Color(0xFF2E2A2D); 
  static const Color error = Color(0xFFC0392B);
    static const Color plumDark = Color(0xFF3E1636); 
}

// The app's theme
class AppTheme {
  static ThemeData get light {
    return ThemeData(
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.plum,
        primary: AppColors.plum,
        secondary: AppColors.peach,
        surface: AppColors.cream,
        error: AppColors.error,
      ),
      scaffoldBackgroundColor: AppColors.cream,

      // Top bar
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.plum,
        foregroundColor: Colors.white,
        centerTitle: true,
      ),

      // Main buttons
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.plum,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 52),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),

      // Text fields (email, password, etc.)
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.plum, width: 2),
        ),
      ),
    );
  }
}