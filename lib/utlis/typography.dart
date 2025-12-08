import 'package:flutter/material.dart';

class AppTypography {
  // Font family - Using system fonts that mimic SF Pro
  static const String fontFamily = '-apple-system';
  
  // Display styles (Extra Large)
  static TextStyle display1(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 34),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      height: 1.2,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle display2(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 28),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.25,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  // Heading styles
  static TextStyle heading1(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 24),
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      height: 1.3,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle heading2(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 22),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.3,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle heading3(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 20),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.2,
      height: 1.35,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  // Body styles
  static TextStyle bodyLarge(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 18),
      fontWeight: FontWeight.w400,
      letterSpacing: -0.1,
      height: 1.5,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle body(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 16),
      fontWeight: FontWeight.w400,
      letterSpacing: -0.1,
      height: 1.5,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle bodyMedium(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 15),
      fontWeight: FontWeight.w400,
      letterSpacing: -0.1,
      height: 1.5,
      color: color ?? AppColors.textPrimary,
    );
  }
  
  static TextStyle bodySmall(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 14),
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.45,
      color: color ?? AppColors.textSecondary,
    );
  }
  
  // Label styles
  static TextStyle label(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 13),
      fontWeight: FontWeight.w500,
      letterSpacing: 0,
      height: 1.4,
      color: color ?? AppColors.textSecondary,
    );
  }
  
  static TextStyle labelSmall(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 12),
      fontWeight: FontWeight.w500,
      letterSpacing: 0.1,
      height: 1.4,
      color: color ?? AppColors.textSecondary,
    );
  }
  
  // Button styles
  static TextStyle button(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 16),
      fontWeight: FontWeight.w600,
      letterSpacing: -0.1,
      height: 1.2,
      color: color ?? Colors.white,
    );
  }
  
  static TextStyle buttonSmall(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 14),
      fontWeight: FontWeight.w600,
      letterSpacing: 0,
      height: 1.2,
      color: color ?? Colors.white,
    );
  }
  
  // Caption styles
  static TextStyle caption(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 12),
      fontWeight: FontWeight.w400,
      letterSpacing: 0,
      height: 1.4,
      color: color ?? AppColors.textTertiary,
    );
  }
  
  static TextStyle captionBold(BuildContext context, {Color? color}) {
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: _getResponsiveSize(context, 12),
      fontWeight: FontWeight.w600,
      letterSpacing: 0.1,
      height: 1.4,
      color: color ?? AppColors.textSecondary,
    );
  }
  
  // Helper method for responsive font sizing
  static double _getResponsiveSize(BuildContext context, double baseSize) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return baseSize * 1.15; // Desktop
    if (width >= 600) return baseSize * 1.08;  // Tablet
    return baseSize; // Mobile
  }
}

// Enhanced Color palette
class AppColors {
  // Primary colors
  static const Color primary = Color(0xFF6366F1);
  static const Color primaryDark = Color(0xFF4F46E5);
  static const Color primaryLight = Color(0xFF818CF8);
  static const Color primaryLighter = Color(0xFFC7D2FE);
  static const Color secondary = Color(0xFF8B5CF6);
  static const Color secondaryDark = Color(0xFF7C3AED);
  static const Color secondaryLight = Color(0xFFA78BFA);
  
  // Text colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);
  static const Color textDisabled = Color(0xFFD1D5DB);
  
  // Background colors
  static const Color background = Color(0xFFF5F7FA);
  static const Color backgroundWhite = Color(0xFFFFFFFF);
  static const Color backgroundGray = Color(0xFFF9FAFB);
  static const Color surface = Color(0xFFFFFFFF); // Card/input surface color
  static const Color surfaceElevated = Color(0xFFFAFAFA); // Elevated surface
  static const Color surfaceHover = Color(0xFFF3F4F6); // Hover state
  
  // Border colors
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderDark = Color(0xFFD1D5DB);
  static const Color borderLight = Color(0xFFF3F4F6);
  
  // Status colors
  static const Color success = Color(0xFF10B981);
  static const Color successLight = Color(0xFFD1FAE5);
  static const Color successDark = Color(0xFF059669);
  
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFEF3C7);
  static const Color warningDark = Color(0xFFD97706);
  
  static const Color error = Color(0xFFEF4444);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorDark = Color(0xFFDC2626);
  
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFDBEAFE);
  static const Color infoDark = Color(0xFF2563EB);
  
  // Priority colors
  static const Color priorityHigh = Color(0xFFEF4444);
  static const Color priorityMedium = Color(0xFFF59E0B);
  static const Color priorityLow = Color(0xFF10B981);
  static const Color priorityNone = Color(0xFF9CA3AF);
  
  // Category colors
  static const Color categoryWork = Color(0xFF3B82F6);
  static const Color categoryPersonal = Color(0xFF8B5CF6);
  static const Color categoryHealth = Color(0xFF10B981);
  static const Color categoryFinance = Color(0xFFF59E0B);
  static const Color categoryShopping = Color(0xFFEC4899);
  static const Color categoryOther = Color(0xFF6B7280);
  
  // Overlay colors
  static Color overlay = Colors.black.withOpacity(0.5);
  static Color overlayLight = Colors.black.withOpacity(0.3);
  static Color overlayDark = Colors.black.withOpacity(0.7);
  static Color overlayXLight = Colors.black.withOpacity(0.1);
  
  // Divider colors
  static const Color divider = Color(0xFFE5E7EB);
  static const Color dividerLight = Color(0xFFF3F4F6);
  
  // Transparent variations
  static Color primaryTransparent = const Color(0xFF6366F1).withOpacity(0.1);
  static Color successTransparent = const Color(0xFF10B981).withOpacity(0.1);
  static Color warningTransparent = const Color(0xFFF59E0B).withOpacity(0.1);
  static Color errorTransparent = const Color(0xFFEF4444).withOpacity(0.1);
  static Color infoTransparent = const Color(0xFF3B82F6).withOpacity(0.1);
  
  // Gradients
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient primaryGradientHorizontal = LinearGradient(
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  );
  
  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF10B981), Color(0xFF059669)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient warningGradient = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient errorGradient = LinearGradient(
    colors: [Color(0xFFEF4444), Color(0xFFDC2626)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  static const LinearGradient infoGradient = LinearGradient(
    colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Background gradients
  static const LinearGradient backgroundGradient = LinearGradient(
    colors: [Color(0xFFF5F7FA), Color(0xFFFFFFFF)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  static const LinearGradient surfaceGradient = LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF9FAFB)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  // Shadow colors
  static Color shadowLight = Colors.black.withOpacity(0.04);
  static Color shadowMedium = Colors.black.withOpacity(0.08);
  static Color shadowDark = Colors.black.withOpacity(0.12);
  static Color shadowXDark = Colors.black.withOpacity(0.16);
  
  // Colored shadows
  static Color primaryShadow = const Color(0xFF6366F1).withOpacity(0.3);
  static Color successShadow = const Color(0xFF10B981).withOpacity(0.3);
  static Color warningShadow = const Color(0xFFF59E0B).withOpacity(0.3);
  static Color errorShadow = const Color(0xFFEF4444).withOpacity(0.3);
  
  // Shimmer colors (for loading states)
  static const Color shimmerBase = Color(0xFFE5E7EB);
  static const Color shimmerHighlight = Color(0xFFF9FAFB);
  
  // Glass morphism colors
  static Color glassSurface = Colors.white.withOpacity(0.7);
  static Color glassBorder = Colors.white.withOpacity(0.2);
  
  // Chart colors
  static const List<Color> chartColors = [
    Color(0xFF6366F1), // Primary
    Color(0xFF8B5CF6), // Secondary
    Color(0xFF10B981), // Success
    Color(0xFFF59E0B), // Warning
    Color(0xFF3B82F6), // Info
    Color(0xFFEC4899), // Pink
    Color(0xFF14B8A6), // Teal
    Color(0xFFF97316), // Orange
  ];
}