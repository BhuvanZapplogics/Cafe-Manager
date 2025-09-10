import 'package:flutter/material.dart';

class ResponsiveConstants {
  // Breakpoints for different screen sizes
  static const double mobileBreakpoint = 600;
  static const double tabletBreakpoint = 900;
  static const double desktopBreakpoint = 1200;

  // Responsive padding values
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;

  // Responsive spacing values
  static const double spacingXS = 4.0;
  static const double spacingS = 8.0;
  static const double spacingM = 16.0;
  static const double spacingL = 24.0;
  static const double spacingXL = 32.0;
  static const double spacingXXL = 48.0;

  // Responsive border radius values
  static const double radiusS = 4.0;
  static const double radiusM = 8.0;
  static const double radiusL = 12.0;
  static const double radiusXL = 16.0;
  static const double radiusXXL = 24.0;

  // Responsive font sizes
  static const double fontSizeXS = 10.0;
  static const double fontSizeS = 12.0;
  static const double fontSizeM = 14.0;
  static const double fontSizeL = 16.0;
  static const double fontSizeXL = 18.0;
  static const double fontSizeXXL = 20.0;
  static const double fontSizeXXXL = 24.0;
  static const double fontSizeHeadline = 28.0;
  static const double fontSizeDisplay = 32.0;

  // Responsive icon sizes
  static const double iconSizeS = 16.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;

  // Responsive button heights
  static const double buttonHeightS = 36.0;
  static const double buttonHeightM = 48.0;
  static const double buttonHeightL = 56.0;

  // Responsive card heights
  static const double cardHeightS = 80.0;
  static const double cardHeightM = 120.0;
  static const double cardHeightL = 160.0;

  // Responsive grid configurations
  static const int gridColumnsMobile = 2;  // Changed from 1 to 2
  static const int gridColumnsTablet = 2;
  static const int gridColumnsDesktop = 3;
  static const int gridColumnsWide = 4;

  // Responsive aspect ratios
  static const double aspectRatioWide = 16.0 / 9.0;
  static const double aspectRatioSquare = 1.0;
  static const double aspectRatioPortrait = 3.0 / 4.0;
}

class ResponsiveUtils {
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < ResponsiveConstants.mobileBreakpoint;
  }

  static bool isTablet(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= ResponsiveConstants.mobileBreakpoint && 
           width < ResponsiveConstants.tabletBreakpoint;
  }

  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= ResponsiveConstants.desktopBreakpoint;
  }

  static bool isWideScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= ResponsiveConstants.desktopBreakpoint;
  }

  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.height < 600;
  }

  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }

  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }

  static double getResponsivePadding(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.paddingM;
    if (isTablet(context)) return ResponsiveConstants.paddingL;
    return ResponsiveConstants.paddingXL;
  }

  static double getResponsiveSpacing(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.spacingM;
    if (isTablet(context)) return ResponsiveConstants.spacingL;
    return ResponsiveConstants.spacingXL;
  }

  static double getKeyboardAwareSpacing(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final isKeyboardVisible = keyboardHeight > 0;
    final baseSpacing = getResponsiveSpacing(context);
    
    if (isKeyboardVisible && isSmallScreen(context)) {
      return baseSpacing * 0.6; // Reduce spacing when keyboard is visible on small screens
    }
    return baseSpacing;
  }

  static int getGridColumns(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.gridColumnsMobile;
    if (isTablet(context)) return ResponsiveConstants.gridColumnsTablet;
    if (isDesktop(context)) return ResponsiveConstants.gridColumnsDesktop;
    return ResponsiveConstants.gridColumnsWide;
  }

  static double getResponsiveFontSize(BuildContext context, double baseSize) {
    if (isMobile(context)) return baseSize;
    if (isTablet(context)) return baseSize * 1.1;
    return baseSize * 1.2;
  }

  static double getResponsiveIconSize(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.iconSizeM;
    if (isTablet(context)) return ResponsiveConstants.iconSizeL;
    return ResponsiveConstants.iconSizeXL;
  }

  static double getResponsiveButtonHeight(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.buttonHeightM;
    if (isTablet(context)) return ResponsiveConstants.buttonHeightL;
    return ResponsiveConstants.buttonHeightL;
  }

  static EdgeInsets getResponsivePaddingEdgeInsets(BuildContext context) {
    final padding = getResponsivePadding(context);
    return EdgeInsets.all(padding);
  }

  static EdgeInsets getResponsiveHorizontalPadding(BuildContext context) {
    final padding = getResponsivePadding(context);
    return EdgeInsets.symmetric(horizontal: padding);
  }

  static EdgeInsets getResponsiveVerticalPadding(BuildContext context) {
    final padding = getResponsivePadding(context);
    return EdgeInsets.symmetric(vertical: padding);
  }

  static double getResponsiveBorderRadius(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.radiusM;
    if (isTablet(context)) return ResponsiveConstants.radiusL;
    return ResponsiveConstants.radiusXL;
  }

  static double getResponsiveCardHeight(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.cardHeightM;
    if (isTablet(context)) return ResponsiveConstants.cardHeightL;
    return ResponsiveConstants.cardHeightL;
  }

  static double getResponsiveAspectRatio(BuildContext context) {
    if (isMobile(context)) return ResponsiveConstants.aspectRatioSquare;
    if (isTablet(context)) return ResponsiveConstants.aspectRatioPortrait;
    return ResponsiveConstants.aspectRatioWide;
  }
}

class ResponsiveTextStyles {
  static TextStyle getHeadlineStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeHeadline),
      fontWeight: FontWeight.bold,
    );
  }

  static TextStyle getTitleStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeXXL),
      fontWeight: FontWeight.w600,
    );
  }

  static TextStyle getSubtitleStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeXL),
      fontWeight: FontWeight.w500,
    );
  }

  static TextStyle getBodyStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeL),
    );
  }

  static TextStyle getCaptionStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeM),
    );
  }

  static TextStyle getButtonStyle(BuildContext context) {
    return TextStyle(
      fontSize: ResponsiveUtils.getResponsiveFontSize(context, ResponsiveConstants.fontSizeM),
      fontWeight: FontWeight.w600,
    );
  }
}

class ResponsiveWidgets {
  static Widget responsiveContainer({
    required BuildContext context,
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    double? width,
    double? height,
    BoxDecoration? decoration,
  }) {
    return Container(
      width: width,
      height: height,
      padding: padding ?? ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
      margin: margin ?? EdgeInsets.zero,
      decoration: decoration,
      child: child,
    );
  }

  static Widget responsiveCard({
    required BuildContext context,
    required Widget child,
    EdgeInsets? padding,
    EdgeInsets? margin,
    Color? color,
    double? elevation,
  }) {
    return Card(
      margin: margin ?? EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
      color: color,
      elevation: elevation ?? 2.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(
          ResponsiveUtils.getResponsiveBorderRadius(context),
        ),
      ),
      child: Padding(
        padding: padding ?? ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        child: child,
      ),
    );
  }

  static Widget responsiveButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required Widget child,
    Color? backgroundColor,
    Color? foregroundColor,
    EdgeInsets? padding,
    double? height,
  }) {
    return SizedBox(
      height: height ?? ResponsiveUtils.getResponsiveButtonHeight(context),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: foregroundColor,
          padding: padding ?? ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              ResponsiveUtils.getResponsiveBorderRadius(context),
            ),
          ),
        ),
        child: child,
      ),
    );
  }

  static Widget responsiveGrid({
    required BuildContext context,
    required List<Widget> children,
    int? crossAxisCount,
    double? childAspectRatio,
    double? crossAxisSpacing,
    double? mainAxisSpacing,
  }) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: crossAxisCount ?? ResponsiveUtils.getGridColumns(context),
      childAspectRatio: childAspectRatio ?? ResponsiveUtils.getResponsiveAspectRatio(context),
      crossAxisSpacing: crossAxisSpacing ?? ResponsiveUtils.getResponsiveSpacing(context),
      mainAxisSpacing: mainAxisSpacing ?? ResponsiveUtils.getResponsiveSpacing(context),
      children: children,
    );
  }

  static Widget responsiveRow({
    required BuildContext context,
    required List<Widget> children,
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
    MainAxisSize? mainAxisSize,
  }) {
    return Row(
      mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.center,
      mainAxisSize: mainAxisSize ?? MainAxisSize.max,
      children: children,
    );
  }

  static Widget responsiveColumn({
    required BuildContext context,
    required List<Widget> children,
    MainAxisAlignment? mainAxisAlignment,
    CrossAxisAlignment? crossAxisAlignment,
    MainAxisSize? mainAxisSize,
  }) {
    return Column(
      mainAxisAlignment: mainAxisAlignment ?? MainAxisAlignment.start,
      crossAxisAlignment: crossAxisAlignment ?? CrossAxisAlignment.start,
      mainAxisSize: mainAxisSize ?? MainAxisSize.max,
      children: children,
    );
  }
}
