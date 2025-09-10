import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../../shared/providers/app_provider.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  String _selectedPeriod = 'today'; // today, weekly, monthly, yearly

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.reports),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareReport(context),
            tooltip: 'Share Report',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Time Period Selector
            _buildTimePeriodSelector(),
            
            const SizedBox(height: 24),
            
            // Summary based on selected period
            _buildPeriodSummary(context),
            
            const SizedBox(height: 24),
            
            // Stock Summary
            _buildStockSummary(context),
            
            const SizedBox(height: 24),
            
            // Recent Orders
            _buildRecentOrders(context),
          ],
        ),
      ),
    );
  }

  Widget _buildTimePeriodSelector() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildPeriodButton('Today', 'today', _selectedPeriod),
        const SizedBox(width: 10),
        _buildPeriodButton('Weekly', 'weekly', _selectedPeriod),
        const SizedBox(width: 10),
        _buildPeriodButton('Monthly', 'monthly', _selectedPeriod),
        const SizedBox(width: 10),
        _buildPeriodButton('Yearly', 'yearly', _selectedPeriod),
      ],
    );
  }

  Widget _buildPeriodButton(String label, String value, String selectedPeriod) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _selectedPeriod = value;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: _selectedPeriod == value ? AppColors.primary : AppColors.surface,
        foregroundColor: _selectedPeriod == value ? Colors.white : AppColors.textPrimary,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      child: Text(label),
    );
  }

  Widget _buildPeriodSummary(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final periodEarnings = orderProvider.getPeriodEarnings(_selectedPeriod);
        final periodOrders = orderProvider.getPeriodOrders(_selectedPeriod);
        final paidOrders = orderProvider.getPaidOrdersCount();
        final pendingOrders = orderProvider.getPendingOrdersCount();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.trending_up,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_selectedPeriod.toUpperCase()} Summary',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryItem(
                        context,
                        'Total Earnings',
                        CurrencyFormatter.format(periodEarnings, context.read<AppProvider>().currency),
                        Icons.attach_money,
                        AppColors.success,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryItem(
                        context,
                        'Orders',
                        '${periodOrders.length}',
                        Icons.receipt_long,
                        AppColors.info,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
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
                    const SizedBox(width: 16),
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
          ),
        );
      },
    );
  }

  Widget _buildStockSummary(BuildContext context) {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final stockItems = menuProvider.getStockItems();
        final totalItems = stockItems.length;
        final lowStockItems = stockItems.where((item) => item.isLowStock).toList();
        final lowStockCount = lowStockItems.length;

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.inventory,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Stock Summary',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildSummaryItem(
                        context,
                        'Total Items',
                        '$totalItems',
                        Icons.category,
                        AppColors.info,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildSummaryItem(
                        context,
                        'Low Stock',
                        '$lowStockCount',
                        Icons.warning,
                        AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecentOrders(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final recentOrders = orderProvider.orders.take(5).toList();

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.history,
                      color: AppColors.primary,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      'Recent Orders',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (recentOrders.isEmpty)
                  Center(
                    child: Text(
                      'No orders yet',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textPrimary.withOpacity(0.5),
                      ),
                    ),
                  )
                else
                  ...recentOrders.map((order) => _buildOrderItem(context, order)),
              ],
            ),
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color: color,
            size: 24,
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(BuildContext context, dynamic order) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppColors.textPrimary.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.customerName?.isNotEmpty == true 
                      ? order.customerName!
                      : 'Customer #${order.id.substring(0, 8)}',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('MMM dd, HH:mm').format(order.createdAt),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                CurrencyFormatter.format(order.totalAmount, context.read<AppProvider>().currency),
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: order.status == 'paid' ? AppColors.success : AppColors.textPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  order.status.toUpperCase(),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: _getStatusColor(order.status),
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () => _showDeleteConfirmation(context, order),
            tooltip: 'Delete Order',
            iconSize: 20,
          ),
        ],
      ),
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

  void _shareReport(BuildContext context) async {
    try {
      // Show loading indicator
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
              SizedBox(width: 12),
              Text('Generating report...'),
            ],
          ),
          duration: Duration(seconds: 2),
        ),
      );
      
      // Get data from providers
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final menuProvider = Provider.of<MenuProvider>(context, listen: false);
      
      // Generate report content
      final reportContent = _generateReportContent(context, orderProvider, menuProvider);
      
      // Share the report
      await Share.share(
        reportContent,
        subject: 'Café Manager Lite - Daily Report',
      );
      
      // Show success message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Report shared successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
      }
    } catch (e) {
      // Show error message
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error sharing report: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  String _generateReportContent(BuildContext context, OrderProvider orderProvider, MenuProvider menuProvider) {
    final now = DateTime.now();
    final dateFormat = DateFormat('EEEE, MMMM d, yyyy');
    final timeFormat = DateFormat('h:mm a');
    
    // Get period data
    final periodEarnings = orderProvider.getPeriodEarnings(_selectedPeriod);
    final periodOrders = orderProvider.getPeriodOrders(_selectedPeriod);
    final paidOrders = orderProvider.getPaidOrdersCount();
    final pendingOrders = orderProvider.getPendingOrdersCount();
    
    // Get period title
    String periodTitle;
    switch (_selectedPeriod) {
      case 'today':
        periodTitle = 'TODAY\'S';
        break;
      case 'weekly':
        periodTitle = 'WEEKLY (Last 7 Days)';
        break;
      case 'monthly':
        periodTitle = 'MONTHLY (${DateFormat('MMMM yyyy').format(now)})';
        break;
      case 'yearly':
        periodTitle = 'YEARLY (${now.year})';
        break;
      default:
        periodTitle = 'TODAY\'S';
    }
    
    // Get stock data
    final stockItems = menuProvider.getStockItems();
    final lowStockItems = stockItems.where((item) => item.isLowStock).toList();
    
    // Generate report
    final report = '''
🍽️ CAFÉ MANAGER LITE - $periodTitle REPORT
📅 ${dateFormat.format(now)}
⏰ Generated at ${timeFormat.format(now)}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

💰 $periodTitle EARNINGS
• Total Earnings: ₹${periodEarnings.toStringAsFixed(2)}
• Total Orders: ${periodOrders.length}
• Paid Orders: $paidOrders
• Pending Orders: $pendingOrders

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📦 STOCK SUMMARY
• Total Items: ${stockItems.length}
• Low Stock Items: ${lowStockItems.length}

${lowStockItems.isNotEmpty ? '''
⚠️ LOW STOCK ALERTS:
${lowStockItems.map((item) => '• ${item.name}: ${item.quantity} ${item.unit}').join('\n')}
''' : '✅ All items are well stocked!'}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📋 RECENT ORDERS (Last 5)
${periodOrders.take(5).map((order) => '''
• ${order.customerName?.isNotEmpty == true ? order.customerName! : 'Unknown Customer'}
  Amount: ${CurrencyFormatter.format(order.totalAmount, context.read<AppProvider>().currency)}
  Status: ${order.status.toUpperCase()}
  Items: ${order.items.length}
''').join('')}

━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Generated by Café Manager Lite
''';
    
    return report;
  }

  void _showDeleteConfirmation(BuildContext context, dynamic order) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Row(
            children: [
              Icon(
                Icons.warning,
                color: AppColors.error,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text('Delete Order'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Are you sure you want to delete this order?',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Customer: ${order.customerName?.isNotEmpty == true ? order.customerName! : 'Unknown'}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textPrimary.withOpacity(0.7),
                ),
              ),
              Text(
                'Amount: ${CurrencyFormatter.format(order.totalAmount, context.read<AppProvider>().currency)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textPrimary.withOpacity(0.7),
                ),
              ),
              Text(
                'Status: ${order.status.toUpperCase()}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: _getStatusColor(order.status),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'This action cannot be undone.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                _deleteOrder(context, order);
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
  }

  void _deleteOrder(BuildContext context, dynamic order) {
    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      orderProvider.deleteOrder(order.id);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Order deleted successfully'),
          backgroundColor: AppColors.success,
          duration: const Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error deleting order: $e'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }
}
