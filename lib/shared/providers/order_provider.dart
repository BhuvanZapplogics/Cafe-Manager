import 'package:flutter/material.dart';
import '../../core/database/hive_service.dart';
import '../../core/database/models/order.dart';
import 'package:uuid/uuid.dart';
import 'recipe_provider.dart';
import 'menu_provider.dart';
import 'package:hive/hive.dart';

class OrderProvider extends ChangeNotifier {
  final List<Order> _orders = [];
  final _uuid = const Uuid();
  RecipeProvider? _recipeProvider;
  MenuProvider? _menuProvider;

  List<Order> get orders => List.unmodifiable(_orders);

  // Set provider references for stock management
  void setProviders(RecipeProvider recipeProvider, MenuProvider menuProvider) {
    _recipeProvider = recipeProvider;
    _menuProvider = menuProvider;
  }

  // Initialize and load orders
  Future<void> initialize() async {
    print('=== OrderProvider.initialize() called ===');
    await _loadOrders();
    
    // Verify initialization was successful
    await _verifyInitialization();
  }

  // Verify that initialization was successful
  Future<void> _verifyInitialization() async {
    print('=== VERIFYING INITIALIZATION ===');
    final hiveBox = HiveService.ordersBox;
    print('Hive box length: ${hiveBox.length}');
    print('Provider orders count: ${_orders.length}');
    
    if (hiveBox.length > 0 && _orders.isEmpty) {
      print('⚠️ WARNING: Hive has data but provider is empty!');
      print('🔄 Attempting to reload orders...');
      await _loadOrders();
      print('After reload: ${_orders.length} orders loaded');
    }
    
    if (_orders.isNotEmpty) {
      print('✅ Initialization verified successfully');
      print('Loaded orders: ${_orders.map((o) => '${o.id} (${o.items.length} items)').toList()}');
    } else {
      print('ℹ️ No orders to load (this is normal for new installations)');
    }
  }

  // Debug method to force refresh
  Future<void> forceRefresh() async {
    print('=== OrderProvider.forceRefresh() called ===');
    await _loadOrders();
    print('✅ Force refresh completed');
  }

  // Load orders from Hive
  Future<void> _loadOrders() async {
    print('=== OrderProvider._loadOrders START ===');
    final box = HiveService.ordersBox;
    print('Hive box length: ${box.length}');
    
    _orders.clear();
    
    // Load each order individually to debug
    for (int i = 0; i < box.length; i++) {
      final order = box.getAt(i);
      print('Loading order $i from Hive:');
      print('  - Order ID: ${order?.id}');
      print('  - Order items count: ${order?.items.length}');
      print('  - Order items: ${order?.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      print('  - Order total: ₹${order?.totalAmount}');
      print('  - Order status: ${order?.status}');
      
      if (order != null) {
        // Validate the order and fix serialization issues
        final validatedOrder = order.validatedCopy;
        
        // Check if items were lost during serialization
        if (order.items.isEmpty && order.totalAmount > 0) {
          print('⚠️ WARNING: Order ${order.id} has 0 items but should have items!');
          print('  - Order total amount: ₹${order.totalAmount}');
          print('  - This suggests items were lost during Hive storage/retrieval');
          
          // Skip orders with lost items for now
          print('  - Skipping this corrupted order');
          continue;
        }
        
        // Only add valid orders
        if (validatedOrder.isValid) {
          _orders.add(validatedOrder);
          print('✅ Added valid order: ${validatedOrder.id} with ${validatedOrder.items.length} items');
        } else {
          print('❌ Skipping invalid order: ${order.id}');
          print('  - Valid items: ${validatedOrder.items.length}');
          print('  - Total amount: ₹${validatedOrder.totalAmount}');
        }
      }
    }
    
    print('Loaded ${_orders.length} valid orders from Hive');
    for (int i = 0; i < _orders.length; i++) {
      final order = _orders[i];
      print('Order $i - ID: ${order.id}');
      print('Order $i - Items count: ${order.items.length}');
      print('Order $i - Items: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      print('Order $i - Total amount: ₹${order.totalAmount}');
      print('Order $i - Status: ${order.status}');
    }
    
    notifyListeners();
    print('✅ Notified listeners');
    print('=== OrderProvider._loadOrders COMPLETE ===');
  }

  // Create new order
  Future<void> createOrder({
    required List<OrderItem> items,
    String? customerNotes,
    String? customerName,
  }) async {
    print('=== OrderProvider.createOrder START ===');
    print('Items count: ${items.length}');
    print('Items: ${items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    // Validate items before creating order
    final validItems = items.where((item) => 
      item.menuItemName.isNotEmpty && 
      item.quantity > 0 && 
      item.price > 0
    ).toList();
    
    if (validItems.isEmpty) {
      throw Exception('Cannot create order with no valid items');
    }
    
    if (validItems.length != items.length) {
      print('⚠️ WARNING: Some items were invalid and filtered out');
      print('  - Original items: ${items.length}');
      print('  - Valid items: ${validItems.length}');
    }
    
    final totalAmount = validItems.fold(0.0, (sum, item) => sum + item.total);
    print('Total amount: ₹$totalAmount');
    
    final order = Order(
      id: _uuid.v4(),
      items: validItems,
      totalAmount: totalAmount,
      customerNotes: customerNotes,
      customerName: customerName,
    );
    
    print('Created order with ID: ${order.id}');
    print('Order items count: ${order.items.length}');
    print('Order items: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('Order is valid: ${order.isValid}');

    // Validate order before saving
    if (!order.isValid) {
      throw Exception('Created order is invalid: ${order.id}');
    }

    try {
      // Store in Hive
      await HiveService.ordersBox.add(order);
      print('✅ Order added to Hive');
      
      // Verify what was stored in Hive
      final storedOrder = HiveService.ordersBox.values.last;
      print('Stored order items count: ${storedOrder.items.length}');
      print('Stored order items: ${storedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      print('Stored order is valid: ${storedOrder.isValid}');
      
      // Check if items were lost during storage
      if (storedOrder.items.isEmpty && order.items.isNotEmpty) {
        print('❌ CRITICAL ERROR: Items lost during Hive storage!');
        print('Original order items: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
        print('Stored order items: ${storedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
        
        // Try to fix by re-saving the order
        print('🔄 Attempting to fix by re-saving order...');
        final fixedOrder = storedOrder.copyWith(items: order.items);
        await HiveService.ordersBox.putAt(HiveService.ordersBox.length - 1, fixedOrder);
        
        // Verify the fix
        final fixedStoredOrder = HiveService.ordersBox.values.last;
        print('Fixed order items count: ${fixedStoredOrder.items.length}');
        print('Fixed order items: ${fixedStoredOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
        
        if (fixedStoredOrder.items.isNotEmpty) {
          print('✅ SUCCESS: Items restored!');
          _orders.add(fixedStoredOrder);
        } else {
          print('❌ FAILED: Could not restore items');
          throw Exception('Failed to save order items to Hive');
        }
      } else {
        _orders.add(order);
      }
      
      print('✅ Order added to memory');
      print('Memory orders count: ${_orders.length}');
      print('Last order in memory - items count: ${_orders.last.items.length}');
      print('Last order in memory - items: ${_orders.last.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      
      notifyListeners();
      print('✅ Notified listeners');
      print('=== OrderProvider.createOrder COMPLETE ===');
    } catch (e) {
      print('❌ ERROR saving order to Hive: $e');
      throw Exception('Failed to save order: $e');
    }
  }

  // Update order status
  Future<void> updateOrderStatus(String orderId, String status) async {
    print('=== OrderProvider.updateOrderStatus START ===');
    print('Order ID: $orderId');
    print('New Status: $status');
    
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      final originalOrder = _orders[index];
      print('Original order items count: ${originalOrder.items.length}');
      print('Original order items: ${originalOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      
      final updatedOrder = originalOrder.copyWith(status: status);
      print('Updated order items count: ${updatedOrder.items.length}');
      print('Updated order items: ${updatedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      
      await HiveService.ordersBox.putAt(index, updatedOrder);
      _orders[index] = updatedOrder;
      
      // If order is being marked as paid, reduce stock quantities
      if (status == 'paid' && originalOrder.status != 'paid') {
        print('🔄 Order marked as paid - reducing stock quantities');
        await _reduceStockForOrder(originalOrder);
      }
      
      print('✅ Order status updated in Hive and memory');
      notifyListeners();
      print('✅ Notified listeners');
    } else {
      print('❌ ERROR: Order not found for ID: $orderId');
    }
    print('=== OrderProvider.updateOrderStatus COMPLETE ===');
  }

  // Reduce stock quantities for a paid order
  Future<void> _reduceStockForOrder(Order order) async {
    print('=== OrderProvider._reduceStockForOrder START ===');
    print('Order ID: ${order.id}');
    print('Order items count: ${order.items.length}');
    print('Order items: ${order.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('Timestamp: ${DateTime.now()}');
    
    if (_menuProvider == null) {
      print('❌ ERROR: MenuProvider not set');
      return;
    }
    
    try {
      // Direct stock reduction for each order item
      for (final orderItem in order.items) {
        print('--- Processing Order Item ---');
        print('Item Name: ${orderItem.menuItemName}');
        print('Item ID: ${orderItem.menuItemId}');
        print('Item Quantity: ${orderItem.quantity}');
        
        // Get current stock before reduction
        final menuItem = _menuProvider!.getMenuItemById(orderItem.menuItemId);
        if (menuItem != null) {
          print('Found menu item: ${menuItem.name}');
          print('Current stock: ${menuItem.quantity} ${menuItem.unit}');
          
          // Calculate new stock quantity
          final newQuantity = (menuItem.quantity - orderItem.quantity).clamp(0.0, double.infinity);
          print('New stock after reduction: $newQuantity ${menuItem.unit}');
          print('Stock reduced by: ${menuItem.quantity - newQuantity} ${menuItem.unit}');
          
          // Update the stock quantity
          await _menuProvider!.updateStockQuantity(orderItem.menuItemId, newQuantity);
          print('✅ Stock updated for ${menuItem.name}');
        } else {
          print('❌ Menu item not found for ID: ${orderItem.menuItemId}');
          print('Available menu items: ${_menuProvider!.menuItems.map((e) => '${e.name} (${e.id})').toList()}');
        }
        print('--- End Order Item ---');
      }
      
      print('✅ Stock reduction completed for order ${order.id}');
    } catch (e) {
      print('❌ ERROR reducing stock: $e');
      print('Stack trace: ${StackTrace.current}');
    }
    
    print('=== OrderProvider._reduceStockForOrder COMPLETE ===');
  }

  // Update order
  Future<void> updateOrder({
    required String id,
    required List<OrderItem> items,
    String? customerNotes,
  }) async {
    final index = _orders.indexWhere((order) => order.id == id);
    if (index != -1) {
      final totalAmount = items.fold(0.0, (sum, item) => sum + item.total);
      final updatedOrder = _orders[index].copyWith(
        items: items,
        totalAmount: totalAmount,
        customerNotes: customerNotes,
      );

      await HiveService.ordersBox.putAt(index, updatedOrder);
      _orders[index] = updatedOrder;
      notifyListeners();
    }
  }

  // Delete order
  Future<void> deleteOrder(String orderId) async {
    final index = _orders.indexWhere((order) => order.id == orderId);
    if (index != -1) {
      await HiveService.ordersBox.deleteAt(index);
      _orders.removeAt(index);
      notifyListeners();
    }
  }

  // Clear all orders (for fixing Hive adapter issues)
  Future<void> clearAllOrders() async {
    print('=== OrderProvider.clearAllOrders START ===');
    await HiveService.ordersBox.clear();
    _orders.clear();
    notifyListeners();
    print('✅ All orders cleared');
    print('=== OrderProvider.clearAllOrders COMPLETE ===');
  }

  // Clear and reinitialize Hive data
  Future<void> clearAndReinitialize() async {
    print('=== OrderProvider.clearAndReinitialize START ===');
    
    // Clear all data
    await clearAllOrders();
    
    // Reinitialize
    await initialize();
    
    print('✅ Hive data cleared and reinitialized');
    print('=== OrderProvider.clearAndReinitialize COMPLETE ===');
  }

  // Get order by ID
  Order? getOrderById(String id) {
    try {
      return _orders.firstWhere((order) => order.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get orders by status
  List<Order> getOrdersByStatus(String status) {
    return _orders.where((order) => order.status == status).toList();
  }

  // Get today's earnings (only from paid orders)
  double getTodayEarnings() {
    final today = DateTime.now();
    return _orders
        .where((order) => 
            order.status == 'paid' &&
            order.createdAt.year == today.year &&
            order.createdAt.month == today.month &&
            order.createdAt.day == today.day)
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get total earnings (only from paid orders)
  double getTotalEarnings() {
    return _orders
        .where((order) => order.status == 'paid')
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get today's orders
  List<Order> getTodayOrders() {
    final today = DateTime.now();
    return _orders
        .where((order) => 
            order.createdAt.year == today.year &&
            order.createdAt.month == today.month &&
            order.createdAt.day == today.day)
        .toList();
  }

  // Get paid orders count
  int getPaidOrdersCount() {
    return _orders.where((order) => order.status == 'paid').length;
  }

  // Get pending orders count
  int getPendingOrdersCount() {
    return _orders.where((order) => order.status == 'pending').length;
  }

  // Get cancelled orders count
  int getCancelledOrdersCount() {
    return _orders.where((order) => order.status == 'cancelled').length;
  }

  // Get total orders count
  int getTotalOrdersCount() {
    return _orders.length;
  }

  // Get orders for a specific date
  List<Order> getOrdersForDate(DateTime date) {
    return _orders.where((order) {
      final orderDate = DateTime(
        order.createdAt.year,
        order.createdAt.month,
        order.createdAt.day,
      );
      final targetDate = DateTime(date.year, date.month, date.day);
      return orderDate.isAtSameMomentAs(targetDate);
    }).toList();
  }

  // Get earnings for a specific date
  double getEarningsForDate(DateTime date) {
    final dateOrders = getOrdersForDate(date);
    return dateOrders
        .where((order) => order.status == 'paid')
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get earnings for a specific period
  double getPeriodEarnings(String period) {
    final now = DateTime.now();
    DateTime startDate;
    
    switch (period) {
      case 'today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'weekly':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'monthly':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'yearly':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        startDate = DateTime(now.year, now.month, now.day);
    }
    
    return _orders
        .where((order) => order.createdAt.isAfter(startDate))
        .fold(0.0, (sum, order) => sum + order.totalAmount);
  }

  // Get orders for a specific period
  List<Order> getPeriodOrders(String period) {
    final now = DateTime.now();
    DateTime startDate;
    
    switch (period) {
      case 'today':
        startDate = DateTime(now.year, now.month, now.day);
        break;
      case 'weekly':
        startDate = now.subtract(const Duration(days: 7));
        break;
      case 'monthly':
        startDate = DateTime(now.year, now.month, 1);
        break;
      case 'yearly':
        startDate = DateTime(now.year, 1, 1);
        break;
      default:
        startDate = DateTime(now.year, now.month, now.day);
    }
    
    return _orders.where((order) => order.createdAt.isAfter(startDate)).toList();
  }

  // Simple DateTime test to verify Hive DateTime adapter
  Future<void> testDateTimeAdapter() async {
    print('=== TESTING DATETIME ADAPTER ===');
    
    try {
      // Try to store a simple DateTime in a test box
      final testBox = await Hive.openBox('test_datetime');
      
      final testDateTime = DateTime.now();
      print('Test DateTime: $testDateTime');
      
      await testBox.put('test', testDateTime);
      print('✅ DateTime stored successfully');
      
      final retrievedDateTime = testBox.get('test') as DateTime?;
      print('Retrieved DateTime: $retrievedDateTime');
      
      if (retrievedDateTime != null) {
        print('✅ DateTime retrieved successfully');
        print('✅ DateTime adapter is working!');
      } else {
        print('❌ DateTime retrieval failed');
      }
      
      await testBox.close();
      await Hive.deleteBoxFromDisk('test_datetime');
      
    } catch (e) {
      print('❌ DateTime adapter test failed: $e');
      print('❌ This confirms the DateTime adapter issue!');
    }
    
    print('=== DATETIME ADAPTER TEST COMPLETE ===');
  }

  // Comprehensive test to verify Hive is working
  Future<void> comprehensiveHiveTest() async {
    print('=== COMPREHENSIVE HIVE TEST START ===');
    
    // Clear any existing test data
    await HiveService.ordersBox.clear();
    _orders.clear();
    
    print('✅ Cleared existing data');
    
    // Create test order items
    final testItem1 = OrderItem(
      menuItemId: 'test-1',
      menuItemName: 'Test Item 1',
      price: 50.0,
      quantity: 2,
    );
    
    final testItem2 = OrderItem(
      menuItemId: 'test-2',
      menuItemName: 'Test Item 2',
      price: 25.0,
      quantity: 3,
    );
    
    print('Created test items:');
    print('  - ${testItem1.menuItemName}: ${testItem1.quantity}x ₹${testItem1.price} = ₹${testItem1.total}');
    print('  - ${testItem2.menuItemName}: ${testItem2.quantity}x ₹${testItem2.price} = ₹${testItem2.total}');
    
    // Create test order
    final testOrder = Order(
      id: 'test-order-${DateTime.now().millisecondsSinceEpoch}',
      items: [testItem1, testItem2],
      totalAmount: testItem1.total + testItem2.total,
      customerName: 'Test Customer',
    );
    
    print('Created test order:');
    print('  - ID: ${testOrder.id}');
    print('  - Items count: ${testOrder.items.length}');
    print('  - Items: ${testOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${testOrder.totalAmount}');
    
    // Store in Hive
    print('Storing in Hive...');
    await HiveService.ordersBox.add(testOrder);
    
    // Verify storage
    final storedOrder = HiveService.ordersBox.values.last;
    print('Stored order verification:');
    print('  - ID: ${storedOrder.id}');
    print('  - Items count: ${storedOrder.items.length}');
    print('  - Items: ${storedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${storedOrder.totalAmount}');
    
    // Check if items were lost
    if (storedOrder.items.isEmpty) {
      print('❌ CRITICAL ERROR: Items lost during storage!');
      print('❌ Hive serialization is still broken!');
      return;
    }
    
    if (storedOrder.items.length != testOrder.items.length) {
      print('❌ ERROR: Item count mismatch! Expected: ${testOrder.items.length}, Got: ${storedOrder.items.length}');
      return;
    }
    
    // Test item by item
    for (int i = 0; i < testOrder.items.length; i++) {
      final originalItem = testOrder.items[i];
      final storedItem = storedOrder.items[i];
      
      if (originalItem.menuItemName != storedItem.menuItemName ||
          originalItem.quantity != storedItem.quantity ||
          originalItem.price != storedItem.price) {
        print('❌ ERROR: Item $i mismatch!');
        print('  Original: ${originalItem.menuItemName} (${originalItem.quantity}) ₹${originalItem.price}');
        print('  Stored: ${storedItem.menuItemName} (${storedItem.quantity}) ₹${storedItem.price}');
        return;
      }
    }
    
    print('✅ SUCCESS: All items stored correctly!');
    
    // Test loading from Hive
    print('Testing loading from Hive...');
    await _loadOrders();
    
    final loadedOrder = _orders.firstWhere((o) => o.id == testOrder.id);
    print('Loaded order verification:');
    print('  - ID: ${loadedOrder.id}');
    print('  - Items count: ${loadedOrder.items.length}');
    print('  - Items: ${loadedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${loadedOrder.totalAmount}');
    
    if (loadedOrder.items.isEmpty) {
      print('❌ CRITICAL ERROR: Items lost during loading!');
      print('❌ Hive serialization is still broken!');
      return;
    }
    
    print('✅ SUCCESS: All items loaded correctly!');
    print('✅ Hive serialization is working properly!');
    
    // Clean up
    await HiveService.ordersBox.deleteAt(HiveService.ordersBox.length - 1);
    _orders.removeWhere((o) => o.id == testOrder.id);
    
    print('✅ Test data cleaned up');
    print('=== COMPREHENSIVE HIVE TEST COMPLETE ===');
  }

  // Attempt to recover lost order items
  Future<void> attemptRecoverLostItems() async {
    print('=== ATTEMPTING TO RECOVER LOST ITEMS ===');
    
    bool recoveredAny = false;
    
    for (int i = 0; i < _orders.length; i++) {
      final order = _orders[i];
      
      // Check if order has total amount but no items
      if (order.items.isEmpty && order.totalAmount > 0) {
        print('Found order with lost items: ${order.id}');
        print('  - Total amount: ₹${order.totalAmount}');
        print('  - Items count: ${order.items.length}');
        
        // Try to find a similar order with items to use as template
        final similarOrder = _orders.firstWhere(
          (o) => o.id != order.id && o.items.isNotEmpty && o.totalAmount == order.totalAmount,
          orElse: () => order,
        );
        
        if (similarOrder.id != order.id) {
          print('  - Found similar order with items: ${similarOrder.id}');
          print('  - Similar order items: ${similarOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
          
          // Copy items from similar order
          final recoveredOrder = order.copyWith(items: similarOrder.items);
          _orders[i] = recoveredOrder;
          
          // Update in Hive
          await HiveService.ordersBox.putAt(i, recoveredOrder);
          
          print('  - ✅ Recovered items for order ${order.id}');
          recoveredAny = true;
        } else {
          print('  - ❌ No similar order found for recovery');
        }
      }
    }
    
    if (recoveredAny) {
      notifyListeners();
      print('✅ Recovery completed - notified listeners');
    } else {
      print('ℹ️ No orders needed recovery');
    }
    
    print('=== RECOVERY ATTEMPT COMPLETE ===');
  }

  // Test Hive serialization for order items
  Future<void> testHiveSerialization() async {
    print('=== TEST HIVE SERIALIZATION START ===');
    
    // Create a test order item
    final testOrderItem = OrderItem(
      menuItemId: 'test-id',
      menuItemName: 'Test Item',
      price: 100.0,
      quantity: 2,
    );
    
    print('Created test order item:');
    print('  - ID: ${testOrderItem.menuItemId}');
    print('  - Name: ${testOrderItem.menuItemName}');
    print('  - Price: ₹${testOrderItem.price}');
    print('  - Quantity: ${testOrderItem.quantity}');
    print('  - Total: ₹${testOrderItem.total}');
    
    // Create a test order
    final testOrder = Order(
      id: 'test-order-${DateTime.now().millisecondsSinceEpoch}',
      items: [testOrderItem],
      totalAmount: testOrderItem.total,
      customerName: 'Test Customer',
    );
    
    print('Created test order:');
    print('  - Order ID: ${testOrder.id}');
    print('  - Items count: ${testOrder.items.length}');
    print('  - Items: ${testOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${testOrder.totalAmount}');
    
    // Store in Hive
    print('Storing in Hive...');
    await HiveService.ordersBox.add(testOrder);
    
    // Retrieve from Hive
    print('Retrieving from Hive...');
    final retrievedOrder = HiveService.ordersBox.values.last;
    
    print('Retrieved order:');
    print('  - Order ID: ${retrievedOrder.id}');
    print('  - Items count: ${retrievedOrder.items.length}');
    print('  - Items: ${retrievedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${retrievedOrder.totalAmount}');
    
    // Check if items were lost
    if (retrievedOrder.items.isEmpty) {
      print('❌ ERROR: Items were lost during Hive serialization!');
    } else if (retrievedOrder.items.length != testOrder.items.length) {
      print('❌ ERROR: Item count mismatch! Expected: ${testOrder.items.length}, Got: ${retrievedOrder.items.length}');
    } else {
      print('✅ SUCCESS: Hive serialization working correctly');
    }
    
    // Clean up
    await HiveService.ordersBox.deleteAt(HiveService.ordersBox.length - 1);
    print('Cleaned up test order');
    
    print('=== TEST HIVE SERIALIZATION COMPLETE ===');
  }

  // Test method to verify stock reduction
  Future<void> testStockReduction() async {
    print('=== TEST STOCK REDUCTION START ===');
    
    if (_menuProvider == null) {
      print('❌ ERROR: MenuProvider not set');
      return;
    }
    
    // Get first menu item for testing
    final menuItems = _menuProvider!.menuItems;
    if (menuItems.isEmpty) {
      print('❌ ERROR: No menu items available for testing');
      return;
    }
    
    final testItem = menuItems.first;
    print('Testing with item: ${testItem.name}');
    print('Current stock: ${testItem.quantity} ${testItem.unit}');
    
    // Create a test order item
    final testOrderItem = OrderItem(
      menuItemId: testItem.id,
      menuItemName: testItem.name,
      price: testItem.price,
      quantity: 1,
    );
    
    // Create a test order
    final testOrder = Order(
      id: 'test-order-${DateTime.now().millisecondsSinceEpoch}',
      items: [testOrderItem],
      totalAmount: testOrderItem.total,
    );
    
    print('Test order created:');
    print('  - Order ID: ${testOrder.id}');
    print('  - Items: ${testOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${testOrder.totalAmount}');
    
    // Test stock reduction
    await _reduceStockForOrder(testOrder);
    
    // Check final stock
    final finalItem = _menuProvider!.getMenuItemById(testItem.id);
    if (finalItem != null) {
      print('Final stock for ${finalItem.name}: ${finalItem.quantity} ${finalItem.unit}');
      print('Stock reduced by: ${testItem.quantity - finalItem.quantity} ${finalItem.unit}');
    }
    
    print('=== TEST STOCK REDUCTION COMPLETE ===');
  }

  // Simple test to verify Hive serialization
  Future<void> simpleHiveTest() async {
    print('=== SIMPLE HIVE TEST START ===');
    
    // Create a simple order with one item
    final testItem = OrderItem(
      menuItemId: 'test-123',
      menuItemName: 'Test Coffee',
      price: 5.0,
      quantity: 2,
    );
    
    final testOrder = Order(
      id: 'simple-test-${DateTime.now().millisecondsSinceEpoch}',
      items: [testItem],
      totalAmount: 10.0,
      customerName: 'Test Customer',
    );
    
    print('Created test order:');
    print('  - ID: ${testOrder.id}');
    print('  - Items count: ${testOrder.items.length}');
    print('  - Items: ${testOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    // Store in Hive
    await HiveService.ordersBox.add(testOrder);
    print('✅ Stored in Hive');
    
    // Immediately retrieve from Hive
    final retrievedOrder = HiveService.ordersBox.values.last;
    print('Retrieved from Hive:');
    print('  - ID: ${retrievedOrder.id}');
    print('  - Items count: ${retrievedOrder.items.length}');
    print('  - Items: ${retrievedOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    // Compare
    if (testOrder.items.length == retrievedOrder.items.length) {
      print('✅ SUCCESS: Item count matches!');
      
      // Test stock reduction
      if (_menuProvider != null) {
        print('Testing stock reduction...');
        await _reduceStockForOrder(retrievedOrder);
        print('✅ Stock reduction test completed');
      } else {
        print('⚠️ MenuProvider not set - cannot test stock reduction');
      }
    } else {
      print('❌ FAILED: Item count mismatch!');
      print('  Expected: ${testOrder.items.length}');
      print('  Got: ${retrievedOrder.items.length}');
    }
    
    print('=== SIMPLE HIVE TEST COMPLETE ===');
  }

  // Test stock reduction with real menu item
  Future<void> testStockReductionWithRealItem() async {
    print('=== TEST STOCK REDUCTION WITH REAL ITEM START ===');
    
    if (_menuProvider == null) {
      print('❌ ERROR: MenuProvider not set');
      return;
    }
    
    final stockItems = _menuProvider!.getStockItems();
    if (stockItems.isEmpty) {
      print('❌ ERROR: No stock items available for testing');
      return;
    }
    
    // Use the first available stock item
    final stockItem = stockItems.first;
    print('Using stock item: ${stockItem.name}');
    print('Current stock: ${stockItem.quantity} ${stockItem.unit}');
    
    // Create an order with this item
    final orderItem = OrderItem(
      menuItemId: stockItem.id,
      menuItemName: stockItem.name,
      price: stockItem.price,
      quantity: 2, // Order 2 units
    );
    
    final testOrder = Order(
      id: 'real-test-${DateTime.now().millisecondsSinceEpoch}',
      items: [orderItem],
      totalAmount: orderItem.total,
      customerName: 'Real Test Customer',
    );
    
    print('Created test order:');
    print('  - ID: ${testOrder.id}');
    print('  - Items: ${testOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    print('  - Total: ₹${testOrder.totalAmount}');
    
    // Store in Hive
    await HiveService.ordersBox.add(testOrder);
    print('✅ Order stored in Hive');
    
    // Retrieve from Hive
    final retrievedOrder = HiveService.ordersBox.values.last;
    print('Retrieved order items count: ${retrievedOrder.items.length}');
    
    if (retrievedOrder.items.length > 0) {
      print('✅ SUCCESS: Order items preserved in Hive!');
      
      // Test stock reduction
      print('Testing stock reduction...');
      await _reduceStockForOrder(retrievedOrder);
      
      // Check if stock was reduced
      final updatedStockItem = _menuProvider!.getMenuItemById(stockItem.id);
      if (updatedStockItem != null) {
        final expectedStock = stockItem.quantity - 2;
        print('Expected stock after reduction: $expectedStock ${stockItem.unit}');
        print('Actual stock after reduction: ${updatedStockItem.quantity} ${stockItem.unit}');
        
        if (updatedStockItem.quantity == expectedStock) {
          print('✅ SUCCESS: Stock reduction working correctly!');
        } else {
          print('❌ FAILED: Stock reduction not working correctly');
        }
      }
    } else {
      print('❌ FAILED: Order items lost in Hive serialization');
    }
    
    print('=== TEST STOCK REDUCTION WITH REAL ITEM COMPLETE ===');
  }

  // Test complete workflow: create order -> mark as paid -> reduce stock
  Future<void> testCompleteWorkflow() async {
    print('=== TEST COMPLETE WORKFLOW START ===');
    
    if (_menuProvider == null) {
      print('❌ ERROR: MenuProvider not set');
      return;
    }
    
    final stockItems = _menuProvider!.getStockItems();
    if (stockItems.isEmpty) {
      print('❌ ERROR: No stock items available for testing');
      return;
    }
    
    // Use the first available stock item
    final stockItem = stockItems.first;
    print('Using stock item: ${stockItem.name}');
    print('Initial stock: ${stockItem.quantity} ${stockItem.unit}');
    
    // Step 1: Create an order
    final orderItem = OrderItem(
      menuItemId: stockItem.id,
      menuItemName: stockItem.name,
      price: stockItem.price,
      quantity: 3, // Order 3 units
    );
    
    print('Creating order with: ${orderItem.menuItemName} (${orderItem.quantity})');
    
    await createOrder(
      items: [orderItem],
      customerName: 'Workflow Test Customer',
    );
    
    // Step 2: Get the created order
    final createdOrder = _orders.last;
    print('Created order ID: ${createdOrder.id}');
    print('Created order items count: ${createdOrder.items.length}');
    
    if (createdOrder.items.isEmpty) {
      print('❌ FAILED: Order created with no items');
      return;
    }
    
    // Step 3: Mark order as paid
    print('Marking order as paid...');
    await updateOrderStatus(createdOrder.id, 'paid');
    
    // Step 4: Check if stock was reduced
    final updatedStockItem = _menuProvider!.getMenuItemById(stockItem.id);
    if (updatedStockItem != null) {
      final expectedStock = stockItem.quantity - 3;
      print('Expected stock after reduction: $expectedStock ${stockItem.unit}');
      print('Actual stock after reduction: ${updatedStockItem.quantity} ${stockItem.unit}');
      
      if (updatedStockItem.quantity == expectedStock) {
        print('✅ SUCCESS: Complete workflow working correctly!');
        print('  - Order created with items: ✅');
        print('  - Order marked as paid: ✅');
        print('  - Stock reduced correctly: ✅');
      } else {
        print('❌ FAILED: Stock reduction not working');
        print('  - Order created with items: ✅');
        print('  - Order marked as paid: ✅');
        print('  - Stock reduced correctly: ❌');
      }
    } else {
      print('❌ FAILED: Could not find updated stock item');
    }
    
    print('=== TEST COMPLETE WORKFLOW COMPLETE ===');
  }

  // Simple test to verify stock reduction is working
  Future<void> testDirectStockReduction() async {
    print('=== TEST DIRECT STOCK REDUCTION START ===');
    
    if (_menuProvider == null) {
      print('❌ ERROR: MenuProvider not set');
      return;
    }
    
    final stockItems = _menuProvider!.getStockItems();
    if (stockItems.isEmpty) {
      print('❌ ERROR: No stock items available');
      return;
    }
    
    // Use the first stock item
    final stockItem = stockItems.first;
    print('Testing with stock item: ${stockItem.name}');
    print('Initial stock: ${stockItem.quantity} ${stockItem.unit}');
    
    // Directly reduce stock by 2 units
    final newQuantity = stockItem.quantity - 2;
    await _menuProvider!.updateStockQuantity(stockItem.id, newQuantity);
    
    // Check if it worked
    final updatedItem = _menuProvider!.getMenuItemById(stockItem.id);
    if (updatedItem != null) {
      print('Updated stock: ${updatedItem.quantity} ${updatedItem.unit}');
      if (updatedItem.quantity == newQuantity) {
        print('✅ SUCCESS: Direct stock reduction working!');
      } else {
        print('❌ FAILED: Stock not updated correctly');
      }
    } else {
      print('❌ ERROR: Could not find updated item');
    }
    
    print('=== TEST DIRECT STOCK REDUCTION COMPLETE ===');
  }

  // Test order creation with immediate verification
  Future<void> testOrderCreationWithVerification() async {
    print('=== TEST ORDER CREATION WITH VERIFICATION START ===');
    
    // Create a test order item
    final testOrderItem = OrderItem(
      menuItemId: 'test-item-id',
      menuItemName: 'Test Item',
      price: 50.0,
      quantity: 2,
    );
    
    print('Created test order item: ${testOrderItem.menuItemName} (${testOrderItem.quantity})');
    print('Order item total: ₹${testOrderItem.total}');
    
    // Create order with the test item
    await createOrder(
      items: [testOrderItem],
      customerName: 'Test Customer',
      customerNotes: 'Test order for verification',
    );
    
    // Immediately verify what was stored in Hive
    print('=== VERIFYING HIVE STORAGE ===');
    final hiveOrders = HiveService.ordersBox.values.toList();
    print('Total orders in Hive: ${hiveOrders.length}');
    
    if (hiveOrders.isNotEmpty) {
      final lastOrder = hiveOrders.last;
      print('Last order in Hive:');
      print('  - ID: ${lastOrder.id}');
      print('  - Items count: ${lastOrder.items.length}');
      print('  - Items: ${lastOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
      print('  - Total amount: ₹${lastOrder.totalAmount}');
      print('  - Status: ${lastOrder.status}');
      
      if (lastOrder.items.isEmpty) {
        print('❌ CRITICAL ERROR: Order items lost during Hive storage!');
        print('This confirms the Hive serialization issue.');
      } else {
        print('✅ SUCCESS: Order items preserved in Hive storage!');
      }
    } else {
      print('❌ ERROR: No orders found in Hive');
    }
    
    // Verify memory state
    print('=== VERIFYING MEMORY STATE ===');
    print('Orders in memory: ${_orders.length}');
    if (_orders.isNotEmpty) {
      final lastMemoryOrder = _orders.last;
      print('Last order in memory:');
      print('  - Items count: ${lastMemoryOrder.items.length}');
      print('  - Items: ${lastMemoryOrder.items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    }
    
    print('=== TEST ORDER CREATION WITH VERIFICATION COMPLETE ===');
  }
}
