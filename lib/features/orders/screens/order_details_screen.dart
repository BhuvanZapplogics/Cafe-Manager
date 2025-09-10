import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/database/models/order.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/app_provider.dart';
import 'package:intl/intl.dart';

class OrderDetailsScreen extends StatefulWidget {
  final Order order;

  const OrderDetailsScreen({super.key, required this.order});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {
  late Order _order;
  final _customerNotesController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _order = widget.order;
    _customerNotesController.text = _order.customerNotes ?? '';
  }

  @override
  void dispose() {
    _customerNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          (_order.customerName != null && _order.customerName!.trim().isNotEmpty)
              ? _order.customerName!.trim()
              : 'Order #${_order.id.substring(0, 8)}',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: _editOrder,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: ResponsiveUtils.getResponsivePaddingEdgeInsets(context),
        child: ResponsiveWidgets.responsiveColumn(
          context: context,
          children: [
            // Order Info Card
            ResponsiveWidgets.responsiveCard(
              context: context,
              child: ResponsiveWidgets.responsiveColumn(
                context: context,
                children: [
                  ResponsiveWidgets.responsiveRow(
                    context: context,
                    children: [
                      Expanded(
                        child: ResponsiveWidgets.responsiveColumn(
                          context: context,
                          children: [
                            Text(
                              'Order Details',
                              style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                                color: AppColors.primary,
                              ),
                            ),
                            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.25),
                            Text(
                              'Created: ${DateFormat('MMM dd, yyyy - HH:mm').format(_order.createdAt)}',
                              style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                                color: AppColors.textPrimary.withOpacity(0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      _buildStatusChip(),
                    ],
                  ),
                  
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
                  
                  // Status Change Buttons
                  if (_order.status != 'paid')
                    _buildStatusButtons(),
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
            
            // Order Items
            ResponsiveWidgets.responsiveCard(
              context: context,
              child: ResponsiveWidgets.responsiveColumn(
                context: context,
                children: [
                  Text(
                    'Order Items',
                    style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
                  if (_order.items.isNotEmpty) ...[
                    ..._order.items.map((item) => _buildOrderItem(context, item)),
                  ] else ...[
                    Container(
                      padding: EdgeInsets.all(ResponsiveUtils.getResponsiveSpacing(context)),
                      decoration: BoxDecoration(
                        color: AppColors.warning.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context)),
                        border: Border.all(color: AppColors.warning.withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: AppColors.warning,
                            size: 20,
                          ),
                          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                          Expanded(
                            child: Text(
                              'Order items data is unavailable. This may be due to a data storage issue.',
                              style: ResponsiveTextStyles.getBodyStyle(context).copyWith(
                                color: AppColors.warning,
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
            
            // Customer Notes
            ResponsiveWidgets.responsiveCard(
              context: context,
              child: ResponsiveWidgets.responsiveColumn(
                context: context,
                children: [
                  Text(
                    'Customer Notes',
                    style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
                  TextFormField(
                    controller: _customerNotesController,
                    decoration: InputDecoration(
                      hintText: 'No notes added',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          ResponsiveUtils.getResponsiveBorderRadius(context),
                        ),
                      ),
                    ),
                    maxLines: ResponsiveUtils.isMobile(context) ? 3 : 4,
                    onChanged: (value) {
                      setState(() {
                        _order = _order.copyWith(customerNotes: value);
                      });
                    },
                  ),
                ],
              ),
            ),
            
            SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context)),
            
            // Bill Summary
            ResponsiveWidgets.responsiveCard(
              context: context,
              child: ResponsiveWidgets.responsiveColumn(
                context: context,
                children: [
                  Text(
                    'Bill Summary',
                    style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                      color: AppColors.primary,
                    ),
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.75),
                  ResponsiveWidgets.responsiveRow(
                    context: context,
                    children: [
                      Text(
                        'Subtotal:',
                        style: ResponsiveTextStyles.getSubtitleStyle(context).copyWith(
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(_order.totalAmount, context.read<AppProvider>().currency),
                        style: ResponsiveTextStyles.getSubtitleStyle(context).copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
                  ResponsiveWidgets.responsiveRow(
                    context: context,
                    children: [
                      Text(
                        'Total:',
                        style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        CurrencyFormatter.format(_order.totalAmount, context.read<AppProvider>().currency),
                        style: ResponsiveTextStyles.getTitleStyle(context).copyWith(
                          color: AppColors.success,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusButtons() {
    if (ResponsiveUtils.isMobile(context)) {
      return ResponsiveWidgets.responsiveColumn(
        context: context,
        children: [
          ResponsiveWidgets.responsiveButton(
            context: context,
            onPressed: () => _updateStatus('pending'),
            backgroundColor: AppColors.pending,
            foregroundColor: AppColors.buttonText,
            child: Text('Mark Pending', style: ResponsiveTextStyles.getButtonStyle(context)),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          ResponsiveWidgets.responsiveButton(
            context: context,
            onPressed: () => _updateStatus('paid'),
            backgroundColor: AppColors.paid,
            foregroundColor: AppColors.buttonText,
            child: Text('Mark Paid', style: ResponsiveTextStyles.getButtonStyle(context)),
          ),
          SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          ResponsiveWidgets.responsiveButton(
            context: context,
            onPressed: () => _updateStatus('cancelled'),
            backgroundColor: AppColors.cancelled,
            foregroundColor: AppColors.buttonText,
            child: Text('Cancel', style: ResponsiveTextStyles.getButtonStyle(context)),
          ),
        ],
      );
    } else {
      return ResponsiveWidgets.responsiveRow(
        context: context,
        children: [
          Expanded(
            child: ResponsiveWidgets.responsiveButton(
              context: context,
              onPressed: () => _updateStatus('pending'),
              backgroundColor: AppColors.pending,
              foregroundColor: AppColors.buttonText,
              child: Text('Mark Pending', style: ResponsiveTextStyles.getButtonStyle(context)),
            ),
          ),
          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Expanded(
            child: ResponsiveWidgets.responsiveButton(
              context: context,
              onPressed: () => _updateStatus('paid'),
              backgroundColor: AppColors.paid,
              foregroundColor: AppColors.buttonText,
              child: Text('Mark Paid', style: ResponsiveTextStyles.getButtonStyle(context)),
            ),
          ),
          SizedBox(width: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
          Expanded(
            child: ResponsiveWidgets.responsiveButton(
              context: context,
              onPressed: () => _updateStatus('cancelled'),
              backgroundColor: AppColors.cancelled,
              foregroundColor: AppColors.buttonText,
              child: Text('Cancel', style: ResponsiveTextStyles.getButtonStyle(context)),
            ),
          ),
        ],
      );
    }
  }

  Widget _buildStatusChip() {
    Color chipColor;
    String statusText;
    
    switch (_order.status.toLowerCase()) {
      case 'pending':
        chipColor = AppColors.pending;
        statusText = AppStrings.pending;
        break;
      case 'paid':
        chipColor = AppColors.paid;
        statusText = AppStrings.paid;
        break;
      case 'cancelled':
        chipColor = AppColors.cancelled;
        statusText = AppStrings.cancelled;
        break;
      default:
        chipColor = AppColors.textPrimary;
        statusText = _order.status;
    }

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: ResponsiveUtils.getResponsiveSpacing(context) * 0.75,
        vertical: ResponsiveUtils.getResponsiveSpacing(context) * 0.375,
      ),
      decoration: BoxDecoration(
        color: chipColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(ResponsiveUtils.getResponsiveBorderRadius(context) * 2),
        border: Border.all(color: chipColor.withOpacity(0.3)),
      ),
      child: Text(
        statusText,
        style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
          color: chipColor,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, dynamic item) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: ResponsiveUtils.getResponsiveSpacing(context) * 0.5),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.textPrimary.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: ResponsiveWidgets.responsiveRow(
        context: context,
        children: [
          Expanded(
            child: ResponsiveWidgets.responsiveColumn(
              context: context,
              children: [
                Text(
                  item.menuItemName,
                  style: ResponsiveTextStyles.getSubtitleStyle(context).copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: ResponsiveUtils.getResponsiveSpacing(context) * 0.25),
                Text(
                  '${item.quantity}x ${CurrencyFormatter.format(item.price, context.read<AppProvider>().currency)} each',
                  style: ResponsiveTextStyles.getCaptionStyle(context).copyWith(
                    color: AppColors.textPrimary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Text(
            CurrencyFormatter.format(item.total, context.read<AppProvider>().currency),
            style: ResponsiveTextStyles.getSubtitleStyle(context).copyWith(
              color: AppColors.success,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _updateStatus(String status) async {
    try {
      await context.read<OrderProvider>().updateOrderStatus(_order.id, status);
      setState(() {
        _order = _order.copyWith(status: status);
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to $status'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppStrings.errorOccurred),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _editOrder() {
    // TODO: Implement order editing functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order editing coming soon!'),
      ),
    );
  }
}
