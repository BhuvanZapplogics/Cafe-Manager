import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../core/database/models/order.dart';
import '../widgets/order_item_list.dart';
import '../widgets/bill_summary.dart';

class OrderSummaryScreen extends StatefulWidget {
  final List<OrderItem> orderItems;

  const OrderSummaryScreen({
    super.key,
    required this.orderItems,
  });

  @override
  State<OrderSummaryScreen> createState() => _OrderSummaryScreenState();
}

class _OrderSummaryScreenState extends State<OrderSummaryScreen> {
  final _customerNameController = TextEditingController();
  final _customerNotesController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Check if customer name is provided
    final isCustomerNameValid = _customerNameController.text.trim().isNotEmpty;
    
    print('=== ORDER SUMMARY SCREEN BUILD ===');
    print('Received order items count: ${widget.orderItems.length}');
    print('Received order items: ${widget.orderItems.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    return Scaffold(
      appBar: AppBar(
        title: Text(
          isCustomerNameValid
              ? _customerNameController.text.trim()
              : 'Order Summary',
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.buttonText,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.shopping_cart,
                    color: AppColors.primary,
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Review Your Order',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.orderItems.length} items in your order',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textPrimary.withOpacity(0.7),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 24),
            
            // Order Items
            if (widget.orderItems.isNotEmpty) ...[
              OrderItemList(
                items: widget.orderItems,
                onQuantityChanged: (menuItemId, quantity) {
                  // This will be handled by the parent screen
                  Navigator.pop(context, {'action': 'update_quantity', 'menuItemId': menuItemId, 'quantity': quantity});
                },
                onRemoveItem: (menuItemId) {
                  // This will be handled by the parent screen
                  Navigator.pop(context, {'action': 'remove_item', 'menuItemId': menuItemId});
                },
              ),
              const SizedBox(height: 24),
            ],
            
            // Customer Information and Bill Summary
            BillSummary(
              items: widget.orderItems,
              customerName: _customerNameController.text,
              customerNotes: _customerNotesController.text,
              onNameChanged: (name) {
                setState(() {
                  _customerNameController.text = name;
                });
              },
              onNotesChanged: (notes) {
                setState(() {
                  _customerNotesController.text = notes;
                });
              },
            ),
            
            const SizedBox(height: 32),
            
            // Place Order Button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: widget.orderItems.isNotEmpty && !_isLoading && isCustomerNameValid ? _placeOrder : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: AppColors.buttonText,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: AppColors.buttonText,
                          strokeWidth: 2,
                        ),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.check_circle, size: 24),
                          const SizedBox(width: 12),
                          Text(
                            'Place Order',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            
            // Customer Name Required Message
            if (!isCustomerNameValid && widget.orderItems.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.error.withOpacity(0.3)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning,
                      color: AppColors.error,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Customer name is required to place the order',
                        style: TextStyle(
                          color: AppColors.error,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            
            const SizedBox(height: 16),
            
            // Cancel Button
            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton(
                onPressed: () => Navigator.pop(context),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  side: BorderSide(color: AppColors.textPrimary.withOpacity(0.3)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue Shopping',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _placeOrder() async {
    print('=== PLACING ORDER ===');
    print('Order items count: ${widget.orderItems.length}');
    print('Order items: ${widget.orderItems.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    if (widget.orderItems.isEmpty) {
      print('❌ ERROR: No items to place order');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      await context.read<OrderProvider>().createOrder(
        items: widget.orderItems,
        customerName: _customerNameController.text.trim().isEmpty
            ? null
            : _customerNameController.text.trim(),
        customerNotes: _customerNotesController.text.trim().isEmpty
            ? null
            : _customerNotesController.text.trim(),
      );

      print('✅ Order created successfully');

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order placed successfully!'),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
        
        // Navigate back to orders screen or home
        Navigator.pop(context, {'action': 'order_placed'});
      }
    } catch (e) {
      print('❌ ERROR creating order: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error placing order. Please try again.'),
            backgroundColor: AppColors.error,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
