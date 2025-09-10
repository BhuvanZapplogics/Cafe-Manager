import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/app_provider.dart';
import '../../../core/database/models/order.dart';
import '../../../core/database/hive_service.dart';
import '../widgets/order_card.dart';
import 'create_order_screen.dart';
import 'order_details_screen.dart';
import 'package:hive/hive.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with WidgetsBindingObserver {
  String _selectedStatus = 'All';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Initialize the OrderProvider when the screen loads
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      print('=== ORDERS SCREEN INITIALIZATION ===');
      try {
        await context.read<OrderProvider>().initialize();
        print('✅ OrderProvider initialized successfully');
        
        // Verify orders loaded properly
        final orderProvider = context.read<OrderProvider>();
        print('Orders loaded on startup: ${orderProvider.orders.length}');
        
        // If no orders loaded but Hive has data, try recovery
        if (orderProvider.orders.isEmpty) {
          print('⚠️ No orders loaded, checking Hive for recovery...');
          await _attemptDataRecovery();
        }
        
      } catch (e) {
        print('❌ Error initializing OrderProvider: $e');
        // Try recovery on error
        await _attemptDataRecovery();
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    
    if (state == AppLifecycleState.resumed) {
      print('=== APP RESUMED - RELOADING ORDERS ===');
      // Reload orders when app comes back from background
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        try {
          await context.read<OrderProvider>().forceRefresh();
          print('✅ Orders reloaded after app resume');
        } catch (e) {
          print('❌ Error reloading orders after resume: $e');
        }
      });
    }
  }

  // Attempt to recover corrupted data
  Future<void> _attemptDataRecovery() async {
    print('=== ATTEMPTING DATA RECOVERY ===');
    try {
      final hiveBox = HiveService.ordersBox;
      print('Hive box length: ${hiveBox.length}');
      
      if (hiveBox.length > 0) {
        print('Found ${hiveBox.length} orders in Hive, attempting recovery...');
        
        // Force a complete reload
        await context.read<OrderProvider>().forceRefresh();
        
        final orderProvider = context.read<OrderProvider>();
        print('After recovery attempt: ${orderProvider.orders.length} orders loaded');
        
        if (orderProvider.orders.isNotEmpty) {
          print('✅ Recovery successful!');
        } else {
          print('❌ Recovery failed - orders still not loading');
        }
      } else {
        print('No orders found in Hive - nothing to recover');
      }
    } catch (e) {
      print('❌ Error during recovery: $e');
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.orders),
        actions: [
          // Debug button to check current state
          // IconButton(
          //   onPressed: () async {
          //     print('=== DEBUG: CHECKING CURRENT STATE ===');
          //     final orderProvider = context.read<OrderProvider>();
          //     print('OrderProvider orders count: ${orderProvider.orders.length}');
          //     print('OrderProvider orders: ${orderProvider.orders.map((o) => '${o.id} (${o.items.length} items)').toList()}');
          //     
          //     // Check Hive directly using HiveService
          //     final hiveBox = HiveService.ordersBox;
          //     print('Hive box length: ${hiveBox.length}');
          //     print('Hive box keys: ${hiveBox.keys.toList()}');
          //     
          //     // Try to load orders directly from Hive
          //     for (int i = 0; i < hiveBox.length; i++) {
          //       final order = hiveBox.getAt(i);
          //       print('Hive order $i: ${order?.id} with ${order?.items.length} items');
          //       if (order != null) {
          //         print('  - Order items: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
          //       }
          //     }
          //     
          //     ScaffoldMessenger.of(context).showSnackBar(
          //       SnackBar(
          //         content: Text('Debug: ${orderProvider.orders.length} orders in provider, ${hiveBox.length} in Hive'),
          //         duration: const Duration(seconds: 3),
          //       ),
          //     );
          //   },
          //   icon: const Icon(Icons.bug_report),
          //   tooltip: 'Debug State',
          // ),
          // // Refresh button to reload orders
          // IconButton(
          //   onPressed: () async {
          //     print('=== MANUAL REFRESH TRIGGERED ===');
          //     setState(() {
          //       _isLoading = true;
          //     });
          //     try {
          //       await context.read<OrderProvider>().forceRefresh();
          //       print('✅ Manual refresh completed');
          //     } catch (e) {
          //       print('❌ Error during manual refresh: $e');
          //     } finally {
          //       if (mounted) {
          //         setState(() {
          //           _isLoading = false;
          //         });
          //       }
          //     }
          //     ScaffoldMessenger.of(context).showSnackBar(
          //       const SnackBar(
          //         content: Text('Orders refreshed'),
          //         duration: Duration(seconds: 1),
          //       ),
          //     );
          //   },
          //   icon: const Icon(Icons.refresh),
          //   tooltip: 'Refresh Orders',
          // ),
          // // Test button to create a sample order
          // IconButton(
          //   onPressed: () async {
          //     await _createTestOrder();
          //   },
          //   icon: const Icon(Icons.add),
          //   tooltip: 'Create Test Order',
          // ),
          // Temporary button to fix "Items data unavailable" issue
          // IconButton(
          //   onPressed: () async {
          //     // Clear all corrupted data and test fresh
          //     await context.read<OrderProvider>().clearAndReinitialize();
          //     
          //     // Reset onboarding to show the fix worked
          //     await context.read<AppProvider>().resetOnboarding();
          //     
          //     ScaffoldMessenger.of(context).showSnackBar(
          //       const SnackBar(
          //         content: Text('Data cleared! Restart app to see onboarding, then create new orders.'),
          //         duration: Duration(seconds: 4),
          //       ),
          //     );
          //   },
          //   icon: const Icon(Icons.refresh),
          //   tooltip: 'Clear Corrupted Data',
          // ),
        ],
      ),
      body: Column(
        children: [
          // Status Filter
          Container(
            height: 50,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                _buildStatusChip('All'),
                _buildStatusChip(AppStrings.pending),
                _buildStatusChip(AppStrings.paid),
                _buildStatusChip(AppStrings.cancelled),
              ],
            ),
          ),
          
          // Orders List
          Expanded(
            child: _isLoading 
              ? const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Loading orders...'),
                    ],
                  ),
                )
              : Consumer<OrderProvider>(
                  builder: (context, orderProvider, child) {
                    print('=== ORDERS SCREEN CONSUMER BUILD ===');
                    print('OrderProvider orders count: ${orderProvider.orders.length}');
                    print('Selected status: $_selectedStatus');
                    
                    final orders = _getFilteredOrders(orderProvider);
                    print('Filtered orders count: ${orders.length}');
                    
                    if (orders.isNotEmpty) {
                      print('Orders details:');
                      for (int i = 0; i < orders.length; i++) {
                        final order = orders[i];
                        print('  Order $i: ID=${order.id}, Items=${order.items.length}, Status=${order.status}');
                      }
                    }

                    if (orders.isEmpty) {
                      print('❌ No orders found - showing empty state');
                      return _buildEmptyState();
                    }

                    print('✅ Showing ${orders.length} orders');
                    return ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: orders.length,
                      itemBuilder: (context, index) {
                        final order = orders[index];
                        return OrderCard(
                          order: order,
                          onTap: () => _viewOrderDetails(order),
                          onStatusChange: (status) => _updateOrderStatus(order, status),
                          onDelete: () => _deleteOrder(order),
                        );
                      },
                    );
                  },
                ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createOrder,
        backgroundColor: AppColors.action,
        child: const Icon(Icons.add, color: AppColors.buttonText),
      ),
    );
  }

  Widget _buildStatusChip(String status) {
    final isSelected = _selectedStatus == status;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(status),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedStatus = status;
            });
          }
        },
        backgroundColor: AppColors.surface,
        selectedColor: AppColors.primary.withOpacity(0.2),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textPrimary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primary : AppColors.secondary,
          width: 1,
        ),
      ),
    );
  }

  List<dynamic> _getFilteredOrders(OrderProvider orderProvider) {
    List<dynamic> orders;
    if (_selectedStatus == 'All') {
      orders = List.from(orderProvider.orders); // Create a new list
    } else {
      orders = List.from(orderProvider.getOrdersByStatus(_selectedStatus.toLowerCase())); // Create a new list
    }
    
    // Sort orders by creation date (newest first)
    orders.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return orders;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.receipt_long,
            size: 64,
            color: AppColors.textPrimary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'No orders yet',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              color: AppColors.textPrimary.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap the + button to create your first order',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textPrimary.withOpacity(0.5),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _createOrder() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CreateOrderScreen(),
      ),
    );
  }

  void _viewOrderDetails(dynamic order) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderDetailsScreen(order: order),
      ),
    );
  }

  void _updateOrderStatus(dynamic order, String status) async {
    print('=== _updateOrderStatus CALLED ===');
    print('Order ID: ${order.id}');
    print('New Status: $status');
    print('Current Status: ${order.status}');
    print('Order items BEFORE update: ${order.items.length}');
    print('Order items details: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    try {
      // Update the order status (this will automatically handle stock reduction if status is 'paid')
      print('Updating order status in OrderProvider...');
      await context.read<OrderProvider>().updateOrderStatus(order.id, status);
      print('✅ Order status updated successfully');
      
      // Get the updated order to verify
      final updatedOrder = context.read<OrderProvider>().getOrderById(order.id);
      print('Order items AFTER update: ${updatedOrder?.items.length ?? 0}');
      print('Updated order items details: ${updatedOrder?.items.map((e) => '${e.menuItemName} (${e.quantity})').toList() ?? []}');
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Order status updated to: $status'),
            backgroundColor: status == 'paid' ? AppColors.success : AppColors.info,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ ERROR in _updateOrderStatus: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating order status: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }

  void _deleteOrder(dynamic order) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Order'),
        content: Text('Are you sure you want to delete this order?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () {
              context.read<OrderProvider>().deleteOrder(order.id);
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }

  // Removed: Unused method _showStatusFilter()
  /*
  void _showStatusFilter() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Orders'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              title: const Text('All Orders'),
              leading: Radio<String>(
                value: 'All',
                groupValue: _selectedStatus,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Pending'),
              leading: Radio<String>(
                value: AppStrings.pending,
                groupValue: _selectedStatus,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Paid'),
              leading: Radio<String>(
                value: AppStrings.paid,
                groupValue: _selectedStatus,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
            ListTile(
              title: const Text('Cancelled'),
              leading: Radio<String>(
                value: AppStrings.cancelled,
                groupValue: _selectedStatus,
                onChanged: (value) {
                  setState(() {
                    _selectedStatus = value!;
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
  */

  // Removed: Unused method _clearAllOrders()
  /*
  void _clearAllOrders() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Orders'),
        content: const Text('Are you sure you want to clear all orders? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(AppStrings.cancel),
          ),
          TextButton(
            onPressed: () async {
              await context.read<OrderProvider>().clearAllOrders();
              Navigator.pop(context);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All orders cleared successfully!'),
                    backgroundColor: AppColors.success,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text(AppStrings.delete),
          ),
        ],
      ),
    );
  }
  */

  // Test method to create a sample order
  Future<void> _createTestOrder() async {
    try {
      print('=== CREATING TEST ORDER ===');
      
      // Create test order items
      final testItems = [
        OrderItem(
          menuItemId: 'test-1',
          menuItemName: 'Test Coffee',
          price: 50.0,
          quantity: 2,
        ),
        OrderItem(
          menuItemId: 'test-2',
          menuItemName: 'Test Sandwich',
          price: 100.0,
          quantity: 1,
        ),
      ];

      print('Created test items: ${testItems.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');

      // Create the order
      await context.read<OrderProvider>().createOrder(
        items: testItems,
        customerName: 'Test Customer',
        customerNotes: 'This is a test order',
      );

      print('✅ Order created via OrderProvider');

      // Immediately check Hive storage
      final hiveBox = HiveService.ordersBox;
      print('Hive box length after creation: ${hiveBox.length}');
      
      if (hiveBox.length > 0) {
        final lastOrder = hiveBox.values.last;
        print('Last order in Hive: ${lastOrder.id} with ${lastOrder.items.length} items');
        print('Last order items: ${lastOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      }

      // Force refresh the provider
      await context.read<OrderProvider>().forceRefresh();
      
      final orderProvider = context.read<OrderProvider>();
      print('OrderProvider orders after refresh: ${orderProvider.orders.length}');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Test order created successfully!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('❌ Error creating test order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating test order: $e'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
