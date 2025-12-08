import 'package:flutter/material.dart';

class AppDimensions {
  // Spacing scale (following 4px grid system)
  static const double spacing2 = 2.0;
  static const double spacing4 = 4.0;
  static const double spacing8 = 8.0;
  static const double spacing12 = 12.0;
  static const double spacing16 = 16.0;
  static const double spacing20 = 20.0;
  static const double spacing24 = 24.0;
  static const double spacing32 = 32.0;
  static const double spacing40 = 40.0;
  static const double spacing48 = 48.0;
  static const double spacing64 = 64.0;
  
  // Border radius
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusRound = 100.0;
  
  // Icon sizes
  static const double iconSmall = 16.0;
  static const double iconMedium = 20.0;
  static const double iconLarge = 24.0;
  static const double iconXLarge = 32.0;
  
  // Button dimensions
  static const double buttonHeightSmall = 36.0;
  static const double buttonHeightMedium = 44.0;
  static const double buttonHeightLarge = 52.0;
  static const double buttonHeightXLarge = 56.0;
  
  // Input field dimensions
  static const double inputHeightSmall = 40.0;
  static const double inputHeightMedium = 48.0;
  static const double inputHeightLarge = 56.0;
  
  // Card dimensions
  static const double cardElevation = 2.0;
  static const double cardElevationHover = 8.0;
  
  // Divider
  static const double dividerThickness = 1.0;
  static const double dividerIndent = 16.0;
  
  // Avatar sizes
  static const double avatarSmall = 32.0;
  static const double avatarMedium = 48.0;
  static const double avatarLarge = 64.0;
  static const double avatarXLarge = 96.0;
  
  // FAB size
  static const double fabSmall = 48.0;
  static const double fabMedium = 56.0;
  static const double fabLarge = 64.0;
  
  // App bar height
  static const double appBarHeight = 56.0;
  static const double appBarHeightLarge = 64.0;
  
  // Bottom navigation
  static const double bottomNavHeight = 64.0;
  
  // Progress indicators
  static const double progressSmall = 16.0;
  static const double progressMedium = 24.0;
  static const double progressLarge = 48.0;
  
  // Border widths
  static const double borderThin = 1.0;
  static const double borderMedium = 2.0;
  static const double borderThick = 3.0;
  
  // Shadow blur radius
  static const double shadowSmall = 4.0;
  static const double shadowMedium = 8.0;
  static const double shadowLarge = 16.0;
  static const double shadowXLarge = 24.0;
}

// Common padding and margin presets
class AppSpacing {
  // Padding presets
  static const EdgeInsets paddingZero = EdgeInsets.zero;
  static const EdgeInsets paddingXS = EdgeInsets.all(4.0);
  static const EdgeInsets paddingS = EdgeInsets.all(8.0);
  static const EdgeInsets paddingM = EdgeInsets.all(12.0);
  static const EdgeInsets padding = EdgeInsets.all(16.0);
  static const EdgeInsets paddingL = EdgeInsets.all(20.0);
  static const EdgeInsets paddingXL = EdgeInsets.all(24.0);
  static const EdgeInsets paddingXXL = EdgeInsets.all(32.0);
  
  // Horizontal padding
  static const EdgeInsets horizontalXS = EdgeInsets.symmetric(horizontal: 4.0);
  static const EdgeInsets horizontalS = EdgeInsets.symmetric(horizontal: 8.0);
  static const EdgeInsets horizontalM = EdgeInsets.symmetric(horizontal: 12.0);
  static const EdgeInsets horizontal = EdgeInsets.symmetric(horizontal: 16.0);
  static const EdgeInsets horizontalL = EdgeInsets.symmetric(horizontal: 20.0);
  static const EdgeInsets horizontalXL = EdgeInsets.symmetric(horizontal: 24.0);
  static const EdgeInsets horizontalXXL = EdgeInsets.symmetric(horizontal: 32.0);
  
  // Vertical padding
  static const EdgeInsets verticalXS = EdgeInsets.symmetric(vertical: 4.0);
  static const EdgeInsets verticalS = EdgeInsets.symmetric(vertical: 8.0);
  static const EdgeInsets verticalM = EdgeInsets.symmetric(vertical: 12.0);
  static const EdgeInsets vertical = EdgeInsets.symmetric(vertical: 16.0);
  static const EdgeInsets verticalL = EdgeInsets.symmetric(vertical: 20.0);
  static const EdgeInsets verticalXL = EdgeInsets.symmetric(vertical: 24.0);
  static const EdgeInsets verticalXXL = EdgeInsets.symmetric(vertical: 32.0);
  
  // Screen padding (safe area aware)
  static EdgeInsets screen(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: _getScreenPadding(context),
    );
  }
  
  static EdgeInsets screenVertical(BuildContext context) {
    return EdgeInsets.symmetric(
      horizontal: _getScreenPadding(context),
      vertical: AppDimensions.spacing20,
    );
  }
  
  static EdgeInsets screenAll(BuildContext context) {
    return EdgeInsets.all(_getScreenPadding(context));
  }
  
  // Helper method for responsive screen padding
  static double _getScreenPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width >= 1200) return 32.0; // Desktop
    if (width >= 600) return 24.0;  // Tablet
    return 16.0; // Mobile
  }
}

// Border radius presets
class AppBorderRadius {
  static BorderRadius small = BorderRadius.circular(AppDimensions.radiusSmall);
  static BorderRadius medium = BorderRadius.circular(AppDimensions.radiusMedium);
  static BorderRadius large = BorderRadius.circular(AppDimensions.radiusLarge);
  static BorderRadius xLarge = BorderRadius.circular(AppDimensions.radiusXLarge);
  static BorderRadius round = BorderRadius.circular(AppDimensions.radiusRound);
  
  // Top only
  static BorderRadius topSmall = const BorderRadius.only(
    topLeft: Radius.circular(AppDimensions.radiusSmall),
    topRight: Radius.circular(AppDimensions.radiusSmall),
  );
  
  static BorderRadius topMedium = const BorderRadius.only(
    topLeft: Radius.circular(AppDimensions.radiusMedium),
    topRight: Radius.circular(AppDimensions.radiusMedium),
  );
  
  static BorderRadius topLarge = const BorderRadius.only(
    topLeft: Radius.circular(AppDimensions.radiusLarge),
    topRight: Radius.circular(AppDimensions.radiusLarge),
  );
  
  // Bottom only
  static BorderRadius bottomSmall = const BorderRadius.only(
    bottomLeft: Radius.circular(AppDimensions.radiusSmall),
    bottomRight: Radius.circular(AppDimensions.radiusSmall),
  );
  
  static BorderRadius bottomMedium = const BorderRadius.only(
    bottomLeft: Radius.circular(AppDimensions.radiusMedium),
    bottomRight: Radius.circular(AppDimensions.radiusMedium),
  );
  
  static BorderRadius bottomLarge = const BorderRadius.only(
    bottomLeft: Radius.circular(AppDimensions.radiusLarge),
    bottomRight: Radius.circular(AppDimensions.radiusLarge),
  );
}

// Shadow presets
class AppShadows {
  static List<BoxShadow> small = [
    BoxShadow(
      color: Colors.black.withOpacity(0.04),
      blurRadius: AppDimensions.shadowSmall,
      offset: const Offset(0, 2),
    ),
  ];
  
  static List<BoxShadow> medium = [
    BoxShadow(
      color: Colors.black.withOpacity(0.08),
      blurRadius: AppDimensions.shadowMedium,
      offset: const Offset(0, 4),
    ),
  ];
  
  static List<BoxShadow> large = [
    BoxShadow(
      color: Colors.black.withOpacity(0.12),
      blurRadius: AppDimensions.shadowLarge,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> xLarge = [
    BoxShadow(
      color: Colors.black.withOpacity(0.16),
      blurRadius: AppDimensions.shadowXLarge,
      offset: const Offset(0, 12),
    ),
  ];
  
  // Colored shadows
  static List<BoxShadow> primary = [
    BoxShadow(
      color: const Color(0xFF6366F1).withOpacity(0.3),
      blurRadius: AppDimensions.shadowLarge,
      offset: const Offset(0, 8),
    ),
  ];
  
  static List<BoxShadow> success = [
    BoxShadow(
      color: const Color(0xFF10B981).withOpacity(0.3),
      blurRadius: AppDimensions.shadowLarge,
      offset: const Offset(0, 8),
    ),
  ];
}