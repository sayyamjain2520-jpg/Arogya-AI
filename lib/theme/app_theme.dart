import 'package:flutter/material.dart';

// ═══════════════════════════════════════════════════════════════════
// AROGYA AI — RURAL INDIA DESIGN SYSTEM
// Principles:
// • High contrast (many users have low-end screens in bright sunlight)
// • Large tap targets (minimum 56dp)
// • Warm saffron/green palette — trusted, familiar, government-esque
// • Minimal text labels — big icons with short labels
// • 3 role-specific color accents
// ═══════════════════════════════════════════════════════════════════

class AppColors {
  // ── Core Brand ─────────────────────────────────────────────────
  static const saffron    = Color(0xFFFF6B35);   // India saffron
  static const saffronDk  = Color(0xFFCC4E1C);
  static const saffronLt  = Color(0xFFFFE5D9);
  static const green      = Color(0xFF1B6B3A);   // India green (flag)
  static const greenMid   = Color(0xFF27924F);
  static const greenLt    = Color(0xFFD4EDDA);
  static const navy       = Color(0xFF000080);   // Chakra navy
  static const white      = Color(0xFFFFFBF5);   // Warm white

  // ── Role Accent Colors ─────────────────────────────────────────
  static const patientAccent = Color(0xFF2196F3);  // calming blue
  static const ashaAccent    = Color(0xFF9C27B0);  // trust purple
  static const adminAccent   = Color(0xFF1B6B3A);  // authority green

  // ── Backgrounds ────────────────────────────────────────────────
  static const bg         = Color(0xFFF5F0E8);   // warm parchment
  static const bgCard     = Color(0xFFFFFFFF);
  static const bgMuted    = Color(0xFFEDE8DC);

  // ── Text ───────────────────────────────────────────────────────
  static const textDark   = Color(0xFF1A1208);
  static const textMid    = Color(0xFF4A3728);
  static const textLight  = Color(0xFF8C7B68);
  static const textOnDark = Color(0xFFFFFBF5);

  // ── Semantic ──────────────────────────────────────────────────
  static const danger     = Color(0xFFDC2626);
  static const dangerLt   = Color(0xFFFEE2E2);
  static const warning    = Color(0xFFD97706);
  static const warningLt  = Color(0xFFFEF3C7);
  static const success    = Color(0xFF15803D);
  static const successLt  = Color(0xFFDCFCE7);
  static const info       = Color(0xFF1D4ED8);
  static const infoLt     = Color(0xFFDBEAFE);

  // ── Border / Divider ─────────────────────────────────────────
  static const border     = Color(0xFFD6CEC0);
  static const divider    = Color(0xFFE8E2D6);
}

class AppGradients {
  static const saffron = LinearGradient(
    colors: [Color(0xFFFF6B35), Color(0xFFFF9500)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const green = LinearGradient(
    colors: [Color(0xFF1B6B3A), Color(0xFF27924F)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const hero = LinearGradient(
    colors: [Color(0xFF1B6B3A), Color(0xFF0D4A28)],
    begin: Alignment.topCenter, end: Alignment.bottomCenter,
  );
  static const patient = LinearGradient(
    colors: [Color(0xFF1565C0), Color(0xFF1976D2)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const asha = LinearGradient(
    colors: [Color(0xFF6A1B9A), Color(0xFF8E24AA)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
  static const admin = LinearGradient(
    colors: [Color(0xFF1B6B3A), Color(0xFF27924F)],
    begin: Alignment.topLeft, end: Alignment.bottomRight,
  );
}

class AppTheme {
  static ThemeData get light {
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: AppColors.bg,
      colorScheme: ColorScheme.light(
        primary: AppColors.green,
        secondary: AppColors.saffron,
        surface: AppColors.bgCard,
        error: AppColors.danger,
        onPrimary: Colors.white,
        onSecondary: Colors.white,
        onSurface: AppColors.textDark,
      ),
      // Use system font — works without custom font setup
      fontFamily: null,
      textTheme: const TextTheme(
        displayLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.textDark, letterSpacing: -0.5),
        displayMedium: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: AppColors.textDark),
        headlineLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: AppColors.textDark),
        headlineMedium: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.textDark),
        headlineSmall: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textDark),
        titleLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: AppColors.textDark),
        titleMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AppColors.textMid),
        bodyLarge: TextStyle(fontSize: 15, fontWeight: FontWeight.w400, color: AppColors.textDark, height: 1.5),
        bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, color: AppColors.textMid, height: 1.5),
        bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, color: AppColors.textLight, height: 1.4),
        labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textDark),
        labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.textLight, letterSpacing: 0.8),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.bgCard,
        elevation: 0,
        scrolledUnderElevation: 1,
        shadowColor: AppColors.border,
        titleTextStyle: TextStyle(
          fontSize: 18, fontWeight: FontWeight.w800,
          color: AppColors.textDark,
        ),
        iconTheme: IconThemeData(color: AppColors.textDark),
      ),
      cardTheme: CardThemeData(
        color: AppColors.bgCard,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppColors.border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.green,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, 56),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          elevation: 0,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.bgMuted,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.green, width: 2),
        ),
        hintStyle: const TextStyle(color: AppColors.textLight, fontSize: 14),
        labelStyle: const TextStyle(color: AppColors.textMid, fontSize: 14),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppColors.bgCard,
        selectedItemColor: AppColors.green,
        unselectedItemColor: AppColors.textLight,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w700, fontSize: 11),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.w500, fontSize: 11),
        showUnselectedLabels: true,
        type: BottomNavigationBarType.fixed,
        elevation: 8,
      ),
      dividerTheme: const DividerThemeData(color: AppColors.divider, space: 1),
    );
  }

  // Role-specific accent color
  static Color accentForRole(role) {
    if (role == null) return AppColors.green;
    switch (role.toString()) {
      case 'UserRole.patient': return AppColors.patientAccent;
      case 'UserRole.asha': return AppColors.ashaAccent;
      case 'UserRole.admin': return AppColors.adminAccent;
      default: return AppColors.green;
    }
  }
}

// ── Reusable decoration helpers ────────────────────────────────────

BoxDecoration cardDecoration({Color? border, Color? bg}) => BoxDecoration(
  color: bg ?? AppColors.bgCard,
  borderRadius: BorderRadius.circular(16),
  border: Border.all(color: border ?? AppColors.border),
  boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0, 2))],
);

BoxDecoration urgencyDecoration(Color color) => BoxDecoration(
  color: color.withOpacity(0.08),
  borderRadius: BorderRadius.circular(12),
  border: Border.all(color: color.withOpacity(0.25)),
);
