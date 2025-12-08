import 'package:flutter/material.dart';

class Responsive {
  final BuildContext context;
  
  Responsive(this.context);

  // Screen dimensions
  double get width => MediaQuery.of(context).size.width;
  double get height => MediaQuery.of(context).size.height;
  
  // Device type checks
  bool get isMobile => width < 600;
  bool get isTablet => width >= 600 && width < 1200;
  bool get isDesktop => width >= 1200;
  
  // Responsive padding
  double get screenPadding {
    if (isDesktop) return 32.0;
    if (isTablet) return 24.0;
    return 16.0;
  }
  
  double get cardPadding {
    if (isDesktop) return 24.0;
    if (isTablet) return 20.0;
    return 16.0;
  }
  
  double get sectionSpacing {
    if (isDesktop) return 32.0;
    if (isTablet) return 24.0;
    return 20.0;
  }
  
  double get elementSpacing {
    if (isDesktop) return 16.0;
    if (isTablet) return 14.0;
    return 12.0;
  }
  
  double get smallSpacing {
    if (isDesktop) return 12.0;
    if (isTablet) return 10.0;
    return 8.0;
  }
  
  // Responsive sizes
  double get iconSize {
    if (isDesktop) return 28.0;
    if (isTablet) return 26.0;
    return 24.0;
  }
  
  double get buttonHeight {
    if (isDesktop) return 56.0;
    if (isTablet) return 52.0;
    return 48.0;
  }
  
  double get inputHeight {
    if (isDesktop) return 60.0;
    if (isTablet) return 56.0;
    return 52.0;
  }
  
  double get fabSize {
    if (isTablet || isDesktop) return 70.0;
    return 60.0;
  }
  
  double get fabIconSize {
    if (isTablet || isDesktop) return 32.0;
    return 28.0;
  }
  
  // Border radius
  double get borderRadiusSmall {
    if (isDesktop) return 12.0;
    if (isTablet) return 10.0;
    return 8.0;
  }
  
  double get borderRadiusMedium {
    if (isDesktop) return 16.0;
    if (isTablet) return 14.0;
    return 12.0;
  }
  
  double get borderRadiusLarge {
    if (isDesktop) return 24.0;
    if (isTablet) return 20.0;
    return 16.0;
  }
  
  // Responsive value helper
  T responsiveValue<T>({
    required T mobile,
    T? tablet,
    T? desktop,
  }) {
    if (isDesktop && desktop != null) return desktop;
    if (isTablet && tablet != null) return tablet;
    return mobile;
  }
  
  // Calculate responsive size based on percentage
  double wp(double percentage) => width * percentage / 100;
  double hp(double percentage) => height * percentage / 100;
  
  // Safe area insets
  EdgeInsets get safeAreaPadding => MediaQuery.of(context).padding;
  
  // Calculate font size based on screen width
  double sp(double size) {
    if (isDesktop) return size * 1.2;
    if (isTablet) return size * 1.1;
    return size;
  }
}

// Extension for easy access
extension ResponsiveExtension on BuildContext {
  Responsive get responsive => Responsive(this);
}