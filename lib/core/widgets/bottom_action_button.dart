import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/responsive_constants.dart';

class BottomActionButton extends StatelessWidget {
  final VoidCallback onPressed;
  final String text;
  final IconData icon;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool isLoading;

  const BottomActionButton({
    super.key,
    required this.onPressed,
    required this.text,
    required this.icon,
    this.backgroundColor,
    this.foregroundColor,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        left: ResponsiveUtils.getResponsiveSpacing(context),
        right: ResponsiveUtils.getResponsiveSpacing(context),
        top: ResponsiveUtils.getResponsiveSpacing(context),
        bottom: ResponsiveUtils.getResponsiveSpacing(context) + MediaQuery.of(context).padding.bottom + 16, // Extra padding for navigation buttons
      ),
      decoration: BoxDecoration(
        color: AppColors.surface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
              child: ResponsiveWidgets.responsiveButton(
          context: context,
          onPressed: isLoading ? () {} : onPressed,
        backgroundColor: backgroundColor ?? AppColors.primary,
        foregroundColor: foregroundColor ?? AppColors.buttonText,
        child: isLoading
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: ResponsiveUtils.getResponsiveIconSize(context),
                    height: ResponsiveUtils.getResponsiveIconSize(context),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        foregroundColor ?? AppColors.buttonText,
                      ),
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                  Text(
                    'Loading...',
                    style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                      color: foregroundColor ?? AppColors.buttonText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: ResponsiveUtils.getResponsiveIconSize(context),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                  Text(
                    text,
                    style: ResponsiveTextStyles.getButtonStyle(context).copyWith(
                      color: foregroundColor ?? AppColors.buttonText,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
