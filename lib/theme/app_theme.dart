import 'package:flutter/material.dart';

class AppColors {
  static const primary = Color(0xFF3182CE);
  static const primaryDark = Color(0xFF2B6CB0);
  static const primaryDeep = Color(0xFF2C5282);
  static const header = Color(0xFF1E3A5F);
  static const background = Color(0xFFF0F4F8);
  static const surface = Color(0xFFFFFFFF);
  static const green = Color(0xFF38A169);
  static const greenDark = Color(0xFF2F855A);
  static const red = Color(0xFFE53E3E);
  static const redDark = Color(0xFFC53030);
  static const orange = Color(0xFFDD6B20);
  static const orangeDark = Color(0xFFC05621);
  static const gray = Color(0xFF718096);
  static const grayDark = Color(0xFF4A5568);
  static const border = Color(0xFFCBD5E0);
  static const textSecondary = Color(0xFF475569);
  static const altRow = Color(0xFFF7FAFC);
  static const disabled = Color(0xFFA0AEC0);
}

enum BtnStyle { primary, green, red, orange, gray }

class AppTheme {
  static ThemeData get light => ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.light(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.gray,
          surface: AppColors.surface,
          error: AppColors.red,
        ),
        scaffoldBackgroundColor: AppColors.background,
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.header,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        tabBarTheme: const TabBarThemeData(
          labelColor: Colors.white,
          unselectedLabelColor: Color(0xB3FFFFFF),
          indicatorColor: Colors.white,
          labelStyle: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),

        inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: const BorderSide(color: AppColors.primary),
          ),
          filled: true,
          fillColor: Colors.white,
        ),
      );
}

class AppButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final BtnStyle style;
  final bool compact;

  const AppButton({
    super.key,
    required this.text,
    this.onPressed,
    this.style = BtnStyle.primary,
    this.compact = false,
  });

  Color get _bg {
    switch (style) {
      case BtnStyle.primary:
        return AppColors.primary;
      case BtnStyle.green:
        return AppColors.green;
      case BtnStyle.red:
        return AppColors.red;
      case BtnStyle.orange:
        return AppColors.orange;
      case BtnStyle.gray:
        return AppColors.gray;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: onPressed == null ? AppColors.disabled : _bg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(6),
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 10 : 14,
            vertical: compact ? 6 : 8,
          ),
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
              fontSize: compact ? 12 : 13,
            ),
          ),
        ),
      ),
    );
  }
}
