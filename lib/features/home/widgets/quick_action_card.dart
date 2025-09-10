import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/responsive_constants.dart';

class QuickActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ResponsiveWidgets.responsiveCard(
      context: context,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context)),
        child: Padding(
          padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
          child: ResponsiveWidgets.responsiveColumn(
            context: context,
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,  // Ensure horizontal centering
            children: [
              Container(
                padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context)),
                ),
                child: Icon(
                  icon,
                  size: ResponsiveUtils.isMobile(context) ? 20.0 : 24.0,
                  color: color,
                ),
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),  // Reduced spacing
              Text(
                title,
                textAlign: TextAlign.center,
                style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w600,
                  fontSize: ResponsiveUtils.isMobile(context) ? 12.0 : 14.0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
