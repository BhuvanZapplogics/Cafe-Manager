import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/constants/responsive_constants.dart';
import '../../../core/widgets/responsive_layout.dart';
import '../../../shared/providers/menu_provider.dart';
import '../../../shared/providers/order_provider.dart';
import '../../../shared/providers/app_provider.dart';
import '../../../core/database/models/menu_item.dart';
import '../../../core/database/models/order.dart';
import '../widgets/order_item_list.dart';
import '../widgets/bill_summary.dart';
import 'order_summary_screen.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final List<OrderItem> _orderItems = [];
  final _customerNameController = TextEditingController();
  final _customerNotesController = TextEditingController();
  String _selectedCategory = 'All';

  @override
  void initState() {
    super.initState();
    // Initialize providers
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MenuProvider>().initialize();
      context.read<OrderProvider>().initialize();
    });
  }

  @override
  void dispose() {
    _customerNameController.dispose();
    _customerNotesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ResponsiveLayout(
      mobile: _buildMobileLayout(),
      tablet: _buildTabletLayout(),
      desktop: _buildDesktopLayout(),
    );
  }

  Widget _buildMobileLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.buttonText,
        elevation: 0,
        actions: [
          // View Order Summary button
          if (_orderItems.isNotEmpty)
            IconButton(
              onPressed: () => _navigateToOrderSummary(),
              icon: const Icon(Icons.shopping_cart),
              tooltip: 'View Order Summary',
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with instructions
            _buildHeader(),
            
            // Category Filter
            _buildCategoryFilter(),
            
            // Menu Items List
            Consumer<MenuProvider>(
              builder: (context, menuProvider, child) {
                final availableItems = menuProvider.getAvailableMenuItems();
                final filteredItems = _selectedCategory == 'All'
                    ? availableItems
                    : availableItems.where((item) => item.category == _selectedCategory).toList();

                print('Available items: ${availableItems.length}');
                print('Filtered items: ${filteredItems.length}');
                print('Order items: ${_orderItems.length}');
                print('Selected category: $_selectedCategory');

                if (filteredItems.isEmpty) {
                  return _buildEmptyState();
                }

                return Column(
                  children: [
                    // Menu items list
                    ...filteredItems.map((menuItem) => _buildMenuItemCard(menuItem)),
                    const SizedBox(height: 20),
                  ],
                );
              },
            ),
            
            // Quick Order Summary (if items exist)
            if (_orderItems.isNotEmpty) ...[
              const SizedBox(height: 20),
              _buildQuickOrderSummary(),
              const SizedBox(height: 20),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTabletLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.buttonText,
        elevation: 0,
      ),
      body: Row(
        children: [
          // Left side - Menu items
          Expanded(
            flex: 2,
            child: Column(
              children: [
                _buildHeader(),
                _buildCategoryFilter(),
                Expanded(
                  child: Consumer<MenuProvider>(
                    builder: (context, menuProvider, child) {
                      final availableItems = menuProvider.getAvailableMenuItems();
                      final filteredItems = _selectedCategory == 'All'
                          ? availableItems
                          : availableItems.where((item) => item.category == _selectedCategory).toList();

                      if (filteredItems.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final menuItem = filteredItems[index];
                          return _buildMenuItemCard(menuItem);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Right side - Order summary
          if (_orderItems.isNotEmpty)
            Expanded(
              flex: 1,
              child: _buildOrderSummary(),
            ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create New Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.buttonText,
        elevation: 0,
      ),
      body: Row(
        children: [
          // Left side - Menu items
          Expanded(
            flex: 3,
            child: Column(
              children: [
                _buildHeader(),
                _buildCategoryFilter(),
                Expanded(
                  child: Consumer<MenuProvider>(
                    builder: (context, menuProvider, child) {
                      final availableItems = menuProvider.getAvailableMenuItems();
                      final filteredItems = _selectedCategory == 'All'
                          ? availableItems
                          : availableItems.where((item) => item.category == _selectedCategory).toList();

                      if (filteredItems.isEmpty) {
                        return _buildEmptyState();
                      }

                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) {
                          final menuItem = filteredItems[index];
                          return _buildMenuItemCard(menuItem);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Right side - Order summary
          if (_orderItems.isNotEmpty)
            Expanded(
              flex: 1,
              child: _buildOrderSummary(),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: AppColors.primary.withOpacity(0.1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.add_shopping_cart,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Select items to add to order',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap on any item to add it to your order. You can adjust quantities in the order summary below.',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryFilter() {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        // Standard categories that should always be available
        final standardCategories = <String>{
          'All',
          'Drinks',
          'Beverages', 
          'Food',
          'Snacks',
          'Desserts',
          'Mains',
          'Other',
        };
        
        // Get all unique categories from available menu items
        final availableItems = menuProvider.getAvailableMenuItems();
        final categories = <String>{...standardCategories};
        
        for (final item in availableItems) {
          if (item.category.isNotEmpty) {
            categories.add(item.category);
          }
        }
        
        final sortedCategories = categories.toList()..sort();
        
        return Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: sortedCategories.map((category) => _buildCategoryChip(category)).toList(),
          ),
        );
      },
    );
  }

  Widget _buildCategoryChip(String category) {
    final isSelected = _selectedCategory == category;
    return Container(
      margin: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(category),
        selected: isSelected,
        onSelected: (selected) {
          if (selected) {
            setState(() {
              _selectedCategory = category;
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
          color: isSelected ? AppColors.primary : AppColors.secondary.withOpacity(0.3),
          width: 1,
        ),
      ),
    );
  }

  Widget _buildMenuItemCard(MenuItem menuItem) {
    final existingItem = _orderItems.firstWhere(
      (item) => item.menuItemId == menuItem.id,
      orElse: () => OrderItem(
        menuItemId: menuItem.id,
        menuItemName: menuItem.name,
        price: menuItem.price,
        quantity: 0,
      ),
    );

    final quantity = existingItem.quantity;
    final isInOrder = quantity > 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isInOrder 
          ? const BorderSide(color: AppColors.primary, width: 2)
          : BorderSide.none,
      ),
      child: InkWell(
        onTap: () => _addItemToOrder(menuItem),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Item info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menuItem.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: AppColors.textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    
                    if (menuItem.description != null && menuItem.description!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        menuItem.description!,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.textPrimary.withOpacity(0.7),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                    
                    const SizedBox(height: 8),
                    
                    // Price and Stock Info
                    Row(
                      children: [
                        // Price
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            CurrencyFormatter.format(menuItem.price, context.read<AppProvider>().currency),
                            style: const TextStyle(
                              color: AppColors.success,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Stock indicator
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: menuItem.quantity <= 5 
                              ? AppColors.warning.withOpacity(0.1)
                              : AppColors.info.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                menuItem.quantity <= 5 ? Icons.warning : Icons.inventory,
                                size: 12,
                                color: menuItem.quantity <= 5 ? AppColors.warning : AppColors.info,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${menuItem.quantity} ${menuItem.unit}',
                                style: TextStyle(
                                  color: menuItem.quantity <= 5 ? AppColors.warning : AppColors.info,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              
              // Quantity controls and add button
              Column(
                children: [
                  if (isInOrder) ...[
                    // Quantity controls
                    Row(
                      children: [
                        // Minus button
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _updateItemQuantity(menuItem.id, quantity - 1);
                              },
                              borderRadius: BorderRadius.circular(6),
                              child: const Icon(
                                Icons.remove,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Quantity display
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '$quantity',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        
                        const SizedBox(width: 8),
                        
                        // Plus button
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              onTap: () {
                                _updateItemQuantity(menuItem.id, quantity + 1);
                              },
                              borderRadius: BorderRadius.circular(6),
                              child: const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ] else ...[
                    // Add to order button
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.add_shopping_cart,
                        color: AppColors.primary,
                        size: 20,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderSummary() {
    print('=== BUILDING ORDER SUMMARY ===');
    print('Order items count: ${_orderItems.length}');
    print('Order items: ${_orderItems.map((item) => '${item.menuItemName} (${item.quantity})').toList()}');
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header - Compact
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: const BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_cart,
                  color: AppColors.buttonText,
                  size: 20,
                ),
                const SizedBox(width: 6),
                const Text(
                  'Order Summary',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.buttonText,
                  ),
                ),
                const Spacer(),
                Text(
                  '(${_orderItems.length} items)',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.buttonText,
                  ),
                ),
              ],
            ),
          ),
          
          // Order items - No internal scrolling
          Padding(
            padding: const EdgeInsets.all(12),
            child: _orderItems.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 32,
                          color: AppColors.textPrimary,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No items in order yet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Tap on menu items to add them',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textPrimary,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : Column(
                    children: [
                      OrderItemList(
                        items: _orderItems,
                        onQuantityChanged: _updateItemQuantity,
                        onRemoveItem: _removeItem,
                      ),
                      const SizedBox(height: 12),
                      BillSummary(
                        items: _orderItems,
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
                      const SizedBox(height: 16),
                      // Place Order Button
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: _orderItems.isNotEmpty ? () => _createOrder() : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.success,
                            foregroundColor: AppColors.buttonText,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.check_circle),
                              SizedBox(width: 8),
                              Text(
                                'Place Order',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.restaurant_menu,
            size: 64,
            color: AppColors.textPrimary,
          ),
          SizedBox(height: 16),
          Text(
            'No menu items available',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Add some menu items first in the Menu section',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  void _addItemToOrder(MenuItem menuItem) {
    // Check if item has stock
    if (menuItem.quantity <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ ${menuItem.name} is out of stock!'),
          backgroundColor: AppColors.error,
          duration: const Duration(seconds: 2),
        ),
      );
      return;
    }

    setState(() {
      final existingIndex = _orderItems.indexWhere(
        (item) => item.menuItemId == menuItem.id,
      );

      if (existingIndex != -1) {
        // Check if adding one more would exceed stock
        final existingItem = _orderItems[existingIndex];
        final newQuantity = existingItem.quantity + 1;
        
        if (newQuantity > menuItem.quantity) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('❌ Only ${menuItem.quantity} ${menuItem.unit} of ${menuItem.name} available in stock!'),
              backgroundColor: AppColors.warning,
              duration: const Duration(seconds: 3),
            ),
          );
          return;
        }
        
        // Update existing item quantity
        _orderItems[existingIndex] = OrderItem(
          menuItemId: existingItem.menuItemId,
          menuItemName: existingItem.menuItemName,
          price: existingItem.price,
          quantity: newQuantity,
        );
        print('Updated item: ${menuItem.name} - Quantity: $newQuantity');
      } else {
        // Add new item
        _orderItems.add(OrderItem(
          menuItemId: menuItem.id,
          menuItemName: menuItem.name,
          price: menuItem.price,
          quantity: 1,
        ));
        print('Added new item: ${menuItem.name} - Price: ₹${menuItem.price}');
      }
      print('Total items in order: ${_orderItems.length}');
    });
  }

  void _updateItemQuantity(String menuItemId, int quantity) {
    // Get current menu item to check stock
    final menuProvider = context.read<MenuProvider>();
    final menuItem = menuProvider.getMenuItemById(menuItemId);
    
    if (menuItem == null) {
      print('❌ Menu item not found for ID: $menuItemId');
      return;
    }
    
    // Check if quantity exceeds available stock
    if (quantity > menuItem.quantity) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Only ${menuItem.quantity} ${menuItem.unit} of ${menuItem.name} available in stock!'),
          backgroundColor: AppColors.warning,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }
    
    setState(() {
      final index = _orderItems.indexWhere((item) => item.menuItemId == menuItemId);
      if (index != -1) {
        if (quantity <= 0) {
          final removedItem = _orderItems[index];
          _orderItems.removeAt(index);
          print('Removed item: ${removedItem.menuItemName} (quantity was 0)');
        } else {
          final item = _orderItems[index];
          _orderItems[index] = OrderItem(
            menuItemId: item.menuItemId,
            menuItemName: item.menuItemName,
            price: item.price,
            quantity: quantity,
          );
          print('Updated quantity: ${item.menuItemName} - New quantity: $quantity');
        }
      }
      print('Total items in order: ${_orderItems.length}');
    });
  }

  void _removeItem(String menuItemId) {
    setState(() {
      final itemToRemove = _orderItems.firstWhere((item) => item.menuItemId == menuItemId);
      _orderItems.removeWhere((item) => item.menuItemId == menuItemId);
      print('Removed item: ${itemToRemove.menuItemName}');
      print('Total items in order: ${_orderItems.length}');
    });
  }

  Future<void> _createOrder() async {
    if (_orderItems.isEmpty) return;

    try {
      await context.read<OrderProvider>().createOrder(
        items: _orderItems,
        customerNotes: _customerNotesController.text.trim().isEmpty
            ? null
            : _customerNotesController.text.trim(),
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Order created successfully!'),
            backgroundColor: AppColors.success,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Error creating order. Please try again.'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  void _navigateToOrderSummary() {
    print('=== NAVIGATING TO ORDER SUMMARY ===');
    print('Order items count: ${_orderItems.length}');
    print('Order items: ${_orderItems.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => OrderSummaryScreen(
          orderItems: _orderItems,
        ),
      ),
    ).then((result) {
      // Handle result from OrderSummaryScreen
      if (result != null && result is Map<String, dynamic>) {
        if (result['action'] == 'update_quantity') {
          _updateItemQuantity(result['menuItemId'], result['quantity']);
        } else if (result['action'] == 'remove_item') {
          _removeItem(result['menuItemId']);
        } else if (result['action'] == 'order_placed') {
          // Order was placed successfully, clear the order items
          setState(() {
            _orderItems.clear();
          });
        }
      }
    });
  }

  Widget _buildQuickOrderSummary() {
    final totalAmount = _orderItems.fold(0.0, (sum, item) => sum + item.total);
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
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
                Text(
                  '${_orderItems.length} items in cart',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Total: ${CurrencyFormatter.format(totalAmount, context.read<AppProvider>().currency)}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.success,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () => _navigateToOrderSummary(),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.buttonText,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'View Order',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
