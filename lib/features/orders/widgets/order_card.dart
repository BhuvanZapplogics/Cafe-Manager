import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/database/models/order.dart';
import '../../../shared/providers/app_provider.dart';
import 'package:intl/intl.dart';

class OrderCard extends StatelessWidget {
  final Order order;
  final VoidCallback onTap;
  final Function(String) onStatusChange;
  final VoidCallback onDelete;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    required this.onStatusChange,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: ResponsiveUtils.getResponsiveSpacing(context)),
      child: ResponsiveUtils.isMobile(context)
          ? _buildMobileCard(context)
          : _buildDesktopCard(context),
    );
  }

  Widget _buildMobileCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(order.status).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          order.customerName?.isNotEmpty == true 
                            ? order.customerName! 
                            : 'Order #${order.id.substring(0, 8)}',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          DateFormat('MMM dd, yyyy - HH:mm').format(order.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                        if (order.customerName?.isNotEmpty == true) ...[
                          SizedBox(height: 2),
                          Text(
                            'Order #${order.id.substring(0, 8)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textPrimary.withOpacity(0.5),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _buildStatusChip(context),
                ],
              ),
              
              SizedBox(height: 12),
              
              // Order Items Summary
              if (order.items.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_long,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          SizedBox(width: 8),
                          Text(
                            '${order.items.length} item${order.items.length == 1 ? '' : 's'}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                      
                      SizedBox(height: 8),
                      
                      // Items list (show first 3 items)
                      ...order.items.take(3).map((item) => Padding(
                        padding: EdgeInsets.only(bottom: 4),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                '• ${item.menuItemName}',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textPrimary.withOpacity(0.8),
                                ),
                              ),
                            ),
                            Text(
                              '${item.quantity}x ${CurrencyFormatter.format(item.price, context.read<AppProvider>().currency)}',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                      )),
                      
                      if (order.items.length > 3) ...[
                        Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text(
                            '+${order.items.length - 3} more items',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.textPrimary.withOpacity(0.6),
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
              
              SizedBox(height: 12),
              
              // Customer Notes
              if (order.customerNotes != null && order.customerNotes!.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: AppColors.warning.withOpacity(0.2),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.note,
                        size: 16,
                        color: AppColors.warning,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.customerNotes!,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textPrimary.withOpacity(0.8),
                            fontStyle: FontStyle.italic,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 12),
              ],
              
              // Bottom Row
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                        Text(
                          CurrencyFormatter.format(order.totalAmount, context.read<AppProvider>().currency),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildActionButtons(context),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopCard(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: _getStatusColor(order.status).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(16),
          child: Row(
            children: [
              // Order Info
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            order.customerName?.isNotEmpty == true 
                              ? order.customerName! 
                              : 'Order #${order.id.substring(0, 8)}',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                        _buildStatusChip(context),
                      ],
                    ),
                    
                    SizedBox(height: 4),
                    
                    Text(
                      DateFormat('MMM dd, yyyy - HH:mm').format(order.createdAt),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textPrimary.withOpacity(0.7),
                      ),
                    ),
                    
                    if (order.customerName?.isNotEmpty == true) ...[
                      SizedBox(height: 2),
                      Text(
                        'Order #${order.id.substring(0, 8)}',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textPrimary.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              
              // Items Summary
              Expanded(
                flex: 3,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.receipt_long,
                          size: 14,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 6),
                        Text(
                          '${order.items.length} item${order.items.length == 1 ? '' : 's'}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 4),
                    
                    if (order.items.isNotEmpty) ...[
                      Text(
                        order.items.take(2).map((item) => '${item.quantity}x ${item.menuItemName}').join(', '),
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textPrimary.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      
                      if (order.items.length > 2) ...[
                        Text(
                          '+${order.items.length - 2} more items',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textPrimary.withOpacity(0.6),
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ],
                    
                    if (order.customerNotes != null && order.customerNotes!.isNotEmpty) ...[
                      SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.note,
                            size: 12,
                            color: AppColors.warning,
                          ),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              order.customerNotes!,
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textPrimary.withOpacity(0.7),
                                fontStyle: FontStyle.italic,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              
              // Total Amount
              Expanded(
                flex: 1,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Total',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.textPrimary.withOpacity(0.7),
                      ),
                    ),
                    Text(
                      CurrencyFormatter.format(order.totalAmount, context.read<AppProvider>().currency),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Action Buttons
              _buildActionButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context) {
    Color chipColor = _getStatusColor(order.status);
    String statusText = _getStatusText(order.status);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: chipColor.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(order.status),
            size: 12,
            color: chipColor,
          ),
          SizedBox(width: 4),
          Text(
            statusText,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: chipColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Status change button
        if (order.status != 'paid')
          Container(
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: IconButton(
              onPressed: () => _showStatusChangeDialog(context),
              icon: Icon(
                Icons.edit_outlined,
                color: AppColors.primary,
                size: 18,
              ),
              tooltip: 'Change status',
              padding: EdgeInsets.all(8),
              constraints: BoxConstraints(minWidth: 32, minHeight: 32),
            ),
          ),
        
        SizedBox(width: 8),
        
        // Delete button
        Container(
          decoration: BoxDecoration(
            color: AppColors.error.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: IconButton(
            onPressed: onDelete,
            icon: Icon(
              Icons.delete_outline,
              color: AppColors.error,
              size: 18,
            ),
            tooltip: 'Delete order',
            padding: EdgeInsets.all(8),
            constraints: BoxConstraints(minWidth: 32, minHeight: 32),
          ),
        ),
      ],
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppColors.pending;
      case 'paid':
        return AppColors.paid;
      case 'cancelled':
        return AppColors.cancelled;
      default:
        return AppColors.textPrimary;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return AppStrings.pending;
      case 'paid':
        return AppStrings.paid;
      case 'cancelled':
        return AppStrings.cancelled;
      default:
        return status;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Icons.schedule;
      case 'paid':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  void _showStatusChangeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Change Order Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: Text('Pending'),
              leading: Radio<String>(
                value: 'pending',
                groupValue: order.status,
                onChanged: (value) {
                  onStatusChange(value!);
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: Text('Paid'),
              leading: Radio<String>(
                value: 'paid',
                groupValue: order.status,
                onChanged: (value) {
                  onStatusChange(value!);
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: Text('Cancelled'),
              leading: Radio<String>(
                value: 'cancelled',
                groupValue: order.status,
                onChanged: (value) {
                  onStatusChange(value!);
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
