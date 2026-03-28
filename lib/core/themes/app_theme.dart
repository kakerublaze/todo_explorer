import 'package:flutter/material.dart';
import 'package:todo_explorer/core/utils/exports.dart';

class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,

      // 🌟 Colors
      scaffoldBackgroundColor: AppColors.white,
      primaryColor: AppColors.black,

      colorScheme: ColorScheme.light(
        primary: AppColors.appPrimaryColor, // 🔵 ACTIVE COLOR
        secondary: AppColors.appSecondaryColor,
        surface: AppColors.white,
        onPrimary: AppColors.white,
        onSecondary: AppColors.black,
        onSurface: AppColors.black,
      ),

      // 📝 Text Theme
      textTheme: GoogleFonts.poppinsTextTheme(
        TextTheme(
          displayLarge: TextStyle(color: AppColors.textColor),
          displayMedium: TextStyle(color: AppColors.textColor),
          displaySmall: TextStyle(color: AppColors.textColor),

          headlineLarge: TextStyle(color: AppColors.textColor),
          headlineMedium: TextStyle(color: AppColors.textColor),
          headlineSmall: TextStyle(color: AppColors.textColor),

          titleLarge: TextStyle(color: AppColors.textColor),
          titleMedium: TextStyle(color: AppColors.textColor),
          titleSmall: TextStyle(color: AppColors.textColor),

          bodyLarge: TextStyle(color: AppColors.textColor),
          bodyMedium: TextStyle(color: AppColors.textColor),
          bodySmall: TextStyle(color: AppColors.textColor),

          labelLarge: TextStyle(color: AppColors.textColor),
          labelMedium: TextStyle(color: AppColors.textColor),
          labelSmall: TextStyle(color: AppColors.textColor),
        ),
      ),

      // 🔘 AppBar Theme
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
        iconTheme: IconThemeData(color: AppColors.black),
        titleTextStyle: TextStyle(
          color: AppColors.black,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),

      // 🔲 Card Theme
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),

      // 🔘 Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.appPrimaryColor,
          foregroundColor: AppColors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),

      // 🧾 Input Field Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.textFieldFillColor,
        hintStyle: TextStyle(color: AppColors.textFieldHintTextColor),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),

      // 🔘 Switch Theme (ACTIVE BLUE 🔥)
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.appPrimaryColor; // ON
          }
          return Colors.grey; // OFF
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.appPrimaryColor.withOpacity(0.4);
          }
          return Colors.grey.withOpacity(0.3);
        }),
      ),

      // ☑️ Checkbox Theme
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.appPrimaryColor;
          }
          return Colors.transparent;
        }),
        checkColor: WidgetStateProperty.all(AppColors.white),
        side: BorderSide(color: AppColors.dividerColor),
      ),

      // 🔘 Radio Theme
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppColors.appPrimaryColor;
          }
          return Colors.grey;
        }),
      ),

      // 🔘 Icon Theme
      iconTheme: IconThemeData(color: AppColors.black),

      // 📍 Divider
      dividerColor: AppColors.dividerColor,
    );
  }
}
