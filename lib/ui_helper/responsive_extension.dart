import 'package:flutter/material.dart';

extension ResponsiveExtension on BuildContext {
  // Screen dimensions
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  double get statusBarHeight => MediaQuery.of(this).padding.top;
  double get bottomBarHeight => MediaQuery.of(this).padding.bottom;
  Orientation get orientation => MediaQuery.of(this).orientation;

  // Check screen size categories
  bool get isMobile => screenWidth < 600;
  bool get isTablet => screenWidth >= 600 && screenWidth < 1200;
  bool get isDesktop => screenWidth >= 1200;

  // Responsive size calculator
  double rw(double percent) => screenWidth * percent / 100;
  double rh(double percent) => screenHeight * percent / 100;

  // Responsive spacing
  EdgeInsets get responsivePadding => EdgeInsets.all(rw(4));
  EdgeInsets get responsiveMorePadding => EdgeInsets.all(rw(7));
  EdgeInsets get horizontalPadding => EdgeInsets.symmetric(horizontal: rw(5));
  EdgeInsets get verticalPadding => EdgeInsets.symmetric(vertical: rh(2));

  // Responsive text sizes
  double responsiveFontSize({double baseSize = 16}) {
    if (isMobile) {
      return (baseSize * (screenWidth / 360)).clamp(baseSize * 0.8, baseSize * 1.5);
    } else if (isTablet) {
      return (baseSize * (screenWidth / 768)).clamp(baseSize * 1.2, baseSize * 1.8);
    } else {
      return (baseSize * (screenWidth / 1200)).clamp(baseSize * 1.5, baseSize * 2.0);
    }
  }

  // Responsive text style shortcuts
  TextStyle get headlineLarge => TextStyle(
    fontSize: responsiveFontSize(baseSize: 32),
    fontWeight: FontWeight.bold,
  );

  TextStyle get headlineMedium => TextStyle(
    fontSize: responsiveFontSize(baseSize: 28),
    fontWeight: FontWeight.w600,
  );

  TextStyle get headlineSmall => TextStyle(
    fontSize: responsiveFontSize(baseSize: 24),
    fontWeight: FontWeight.w600,
  );

  TextStyle get titleLarge => TextStyle(
    fontSize: responsiveFontSize(baseSize: 22),
    fontWeight: FontWeight.w500,
  );

  TextStyle get titleMedium => TextStyle(
    fontSize: responsiveFontSize(baseSize: 20),
    fontWeight: FontWeight.w500,
  );

  TextStyle get titleSmall => TextStyle(
    fontSize: responsiveFontSize(baseSize: 18),
    fontWeight: FontWeight.w500,
  );

  TextStyle get bodyLarge => TextStyle(
    fontSize: responsiveFontSize(baseSize: 16),
    fontWeight: FontWeight.normal,
  );

  TextStyle get bodyMedium => TextStyle(
    fontSize: responsiveFontSize(baseSize: 14),
    fontWeight: FontWeight.normal,
  );

  TextStyle get bodySmall => TextStyle(
    fontSize: responsiveFontSize(baseSize: 12),
    fontWeight: FontWeight.normal,
  );

  // Responsive icon sizes
  double responsiveIconSize({double baseSize = 24}) {
    if (isMobile) return baseSize * 0.9;
    if (isTablet) return baseSize * 1.2;
    return baseSize * 1.5;
  }

  // Responsive button sizes
  Size responsiveButtonSize({double baseWidth = 120, double baseHeight = 40}) {
    return Size(
      isMobile ? baseWidth : baseWidth * 1.2,
      isMobile ? baseHeight : baseHeight * 1.1,
    );
  }

  // Responsive card padding
  EdgeInsets get cardPadding => EdgeInsets.symmetric(
    horizontal: rw(4),
    vertical: rh(2),
  );

  // Responsive form field height
  double get formFieldHeight => isMobile ? 48 : 56;

  // Responsive chip spacing
  double get chipSpacing => isMobile ? 8 : 12;
  double get chipRunSpacing => isMobile ? 8 : 12;

  // Responsive container padding
  EdgeInsets get containerPadding => EdgeInsets.symmetric(
    horizontal: rw(4),
    vertical: rh(1.5),
  );

  // Responsive margin
  EdgeInsets get sectionMargin => EdgeInsets.only(bottom: rh(2));

  // Responsive border radius
  double get borderRadius => isMobile ? 10.0 : 12.0;

  // Responsive grid cross axis count
  int get gridCount {
    if (screenWidth < 600) return 2;
    if (screenWidth < 900) return 3;
    if (screenWidth < 1200) return 4;
    return 5;
  }

  // Responsive scroll physics
  ScrollPhysics get scrollPhysics => isMobile
      ? const BouncingScrollPhysics()
      : const ClampingScrollPhysics();
}