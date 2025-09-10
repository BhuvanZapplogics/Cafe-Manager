import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/app_provider.dart';

class DailySummaryCard extends StatelessWidget {
  const DailySummaryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final todayEarnings = orderProvider.getTodayEarnings();
        final totalOrders = orderProvider.getTotalOrdersCount();
        final paidOrders = orderProvider.getPaidOrdersCount();
        final pendingOrders = orderProvider.getPendingOrdersCount();

        return ResponsiveWidgets.responsiveCard(
          context: context,
          child: ResponsiveWidgets.responsiveColumn(
            context: context,
            children: [
              ResponsiveWidgets.responsiveRow(
                context: context,
                children: [
                  Icon(
                    Icons.today,
                    color: AppColors.primary,
                    size: ResponsiveUtils.getResponsiveIconSize(context),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                  Text(
                    'Today\'s Summary',
                    style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
              ResponsiveWidgets.responsiveRow(
                context: context,
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      context,
                      'Total Sales',
                      CurrencyFormatter.format(todayEarnings, context.read<AppProvider>().currency),
                      Icons.attach_money,
                      AppColors.success,
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
                  Expanded(
                    child: _buildSummaryItem(
                      context,
                      'Orders',
                      '$totalOrders',
                      Icons.receipt_long,
                      AppColors.info,
                    ),
                  ),
                ],
              ),
              SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
              ResponsiveWidgets.responsiveRow(
                context: context,
                children: [
                  Expanded(
                    child: _buildSummaryItem(
                      context,
                      'Paid',
                      '$paidOrders',
                      Icons.check_circle,
                      AppColors.success,
                    ),
                  ),
                  SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context)),
                  Expanded(
                    child: _buildSummaryItem(
                      context,
                      'Pending',
                      '$pendingOrders',
                      Icons.pending,
                      AppColors.warning,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSummaryItem(
    BuildContext context,
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context)),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: ResponsiveWidgets.responsiveColumn(
        context: context,
        children: [
          Icon(
            icon,
            color: color,
            size: ResponsiveUtils.getResponsiveIconSize(context),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Text(
            value,
            style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.25),
          Text(
            title,
            style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
