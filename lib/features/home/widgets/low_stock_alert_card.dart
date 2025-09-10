import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../stock/screens/stock_screen.dart';

class LowStockAlertCard extends StatelessWidget {
  const LowStockAlertCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final stockItems = menuProvider.getStockItems();
        final lowStockItems = stockItems.where((item) => item.isLowStock).toList();
        final lowStockCount = lowStockItems.length;
        
        // Calculate critical items (very low stock - less than 2 units)
        final criticalItems = stockItems.where((item) => item.quantity <= 2.0).toList();
        final criticalCount = criticalItems.length;
        
        if (lowStockCount == 0) {
          return const SizedBox.shrink(); // Don't show if no low stock
        }
        
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: criticalCount > 0 ? AppColors.warning : AppColors.secondary.withOpacity(0.3),
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const StockScreen(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  // Alert Icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: criticalCount > 0 
                        ? AppColors.warning.withOpacity(0.1)
                        : AppColors.secondary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      criticalCount > 0 ? Icons.warning : Icons.inventory,
                      color: criticalCount > 0 ? AppColors.warning : AppColors.secondary,
                      size: 24,
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  // Alert Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          criticalCount > 0 
                            ? 'Critical Stock Alert!'
                            : 'Low Stock Alert',
                          style: ResponsiveTextStyles.getSubtitleStyle(context).copyWith(
                            color: criticalCount > 0 ? AppColors.warning : AppColors.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          criticalCount > 0
                            ? '$criticalCount items are critically low, $lowStockCount total low stock items'
                            : '$lowStockCount items are running low on stock',
                          style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                            color: AppColors.textPrimary.withOpacity(0.6),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Arrow Icon
                  Icon(
                    Icons.arrow_forward_ios,
                    color: AppColors.textPrimary.withOpacity(0.6),
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
