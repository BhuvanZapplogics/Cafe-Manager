import 'package:flutter/material.dart';
import '../../core/database/hive_service.dart';
import '../../core/database/models/menu_item.dart';
import '../../core/database/models/ingredient.dart';
import 'stock_provider.dart';
import 'recipe_provider.dart';
import 'package:uuid/uuid.dart';

class MenuProvider extends ChangeNotifier {
  final List<MenuItem> _menuItems = [];
  final _uuid = const Uuid();
  StockProvider? _stockProvider;
  RecipeProvider? _recipeProvider;

  List<MenuItem> get menuItems => List.unmodifiable(_menuItems);

  // Set stock provider reference for syncing
  void setStockProvider(StockProvider stockProvider) {
    _stockProvider = stockProvider;
  }

  // Set recipe provider reference for recipe management
  void setRecipeProvider(RecipeProvider recipeProvider) {
    _recipeProvider = recipeProvider;
    
    // Create recipes for existing menu items if we already have them loaded
    if (_menuItems.isNotEmpty) {
      _createRecipesForExistingItems();
    }
  }

  // Initialize and load menu items
  Future<void> initialize() async {
    await _loadMenuItems();
    
    // Create simple recipes for existing menu items that don't have recipes
    if (_recipeProvider != null) {
      await _createRecipesForExistingItems();
    }
  }

  // Create recipes for existing menu items
  Future<void> _createRecipesForExistingItems() async {
    print('=== MenuProvider._createRecipesForExistingItems START ===');
    
    for (final menuItem in _menuItems) {
      final existingRecipe = _recipeProvider!.getRecipeByMenuItemId(menuItem.id);
      if (existingRecipe == null) {
        print('Creating recipe for existing menu item: ${menuItem.name}');
        await _recipeProvider!.createSimpleRecipe(
          menuItemId: menuItem.id,
          menuItemName: menuItem.name,
          quantity: 1.0,
          unit: menuItem.unit,
        );
      }
    }
    
    print('=== MenuProvider._createRecipesForExistingItems COMPLETE ===');
  }

  // Load menu items from Hive
  Future<void> _loadMenuItems() async {
    final box = HiveService.menuItemsBox;
    _menuItems.clear();
    _menuItems.addAll(box.values.toList());
    notifyListeners();
  }

  // Get filtered menu items
  List<MenuItem> getFilteredMenuItems({
    String? category,
    String? searchQuery,
  }) {
    List<MenuItem> filtered = _menuItems;

    // Filter by category
    if (category != null && category.isNotEmpty) {
      filtered = filtered.where((item) => item.category == category).toList();
    }

    // Filter by search query
    if (searchQuery != null && searchQuery.isNotEmpty) {
      filtered = filtered.where((item) =>
          item.name.toLowerCase().contains(searchQuery.toLowerCase()) ||
          (item.description?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false)).toList();
    }

    return filtered;
  }

  // Add new menu item
  Future<void> addMenuItem({
    required String name,
    String? description,
    required double price,
    required String category,
    bool isAvailable = true,
    required double quantity,
    required String unit,
    bool isVeg = true,
    String? imagePath,
  }) async {
    final menuItem = MenuItem(
      id: _uuid.v4(),
      name: name,
      description: description,
      price: price,
      category: category,
      isAvailable: isAvailable,
      quantity: quantity,
      unit: unit,
      isVeg: isVeg,
      imagePath: imagePath,
    );

    await HiveService.menuItemsBox.add(menuItem);
    _menuItems.add(menuItem);
    
    // Sync ALL menu items to stock provider (not just "Ingredients")
    if (_stockProvider != null) {
      final ingredient = Ingredient(
        id: menuItem.id,
        name: name,
        quantity: quantity,
        unit: unit,
        pricePerUnit: price,
        minimumStock: 5.0, // Default minimum stock
        lastUpdated: DateTime.now(),
        category: category,
        notes: description,
      );
      
      await _stockProvider!.addIngredient(ingredient);
    }
    
    // Create a simple recipe for this menu item
    if (_recipeProvider != null) {
      await _recipeProvider!.createSimpleRecipe(
        menuItemId: menuItem.id,
        menuItemName: name,
        quantity: 1.0, // 1 unit of the menu item
        unit: unit,
      );
    }
    
    notifyListeners();
  }

  // Update menu item
  Future<void> updateMenuItem({
    required String id,
    required String name,
    String? description,
    required double price,
    required String category,
    bool isAvailable = true,
    required double quantity,
    required String unit,
    bool isVeg = true,
    String? imagePath,
  }) async {
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final oldItem = _menuItems[index];
      final updatedItem = oldItem.copyWith(
        name: name,
        description: description,
        price: price,
        category: category,
        isAvailable: isAvailable,
        quantity: quantity,
        unit: unit,
        isVeg: isVeg,
        imagePath: imagePath,
      );

      await HiveService.menuItemsBox.putAt(index, updatedItem);
      _menuItems[index] = updatedItem;
      
      // Sync with stock provider
      if (_stockProvider != null) {
        // Add or update in stock provider for ALL categories
        final existingIngredient = _stockProvider!.getIngredientById(id);
        if (existingIngredient != null) {
          final updatedIngredient = existingIngredient.copyWith(
            name: name,
            quantity: quantity,
            unit: unit,
            pricePerUnit: price,
            lastUpdated: DateTime.now(),
            category: category,
            notes: description,
          );
          await _stockProvider!.updateIngredient(updatedIngredient);
        } else {
          final ingredient = Ingredient(
            id: id,
            name: name,
            quantity: quantity,
            unit: unit,
            pricePerUnit: price,
            minimumStock: 5.0,
            lastUpdated: DateTime.now(),
            category: category,
            notes: description,
          );
          await _stockProvider!.addIngredient(ingredient);
        }
      }
      
      notifyListeners();
    }
  }

  // Delete menu item
  Future<void> deleteMenuItem(String id) async {
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = _menuItems[index];
      
      await HiveService.menuItemsBox.deleteAt(index);
      _menuItems.removeAt(index);
      
      // Remove from stock provider for ALL categories
      if (_stockProvider != null) {
        await _stockProvider!.deleteIngredient(id);
      }
      
      notifyListeners();
    }
  }

  // Toggle availability
  Future<void> toggleAvailability(String id) async {
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = _menuItems[index];
      final updatedItem = item.copyWith(isAvailable: !item.isAvailable);
      
      await HiveService.menuItemsBox.putAt(index, updatedItem);
      _menuItems[index] = updatedItem;
      notifyListeners();
    }
  }

  // Get menu item by ID
  MenuItem? getMenuItemById(String id) {
    try {
      return _menuItems.firstWhere((item) => item.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get available menu items (exclude items with 0 stock)
  List<MenuItem> getAvailableMenuItems() {
    return _menuItems.where((item) => item.isAvailable && item.quantity > 0).toList();
  }

  // Get categories
  List<String> getCategories() {
    final categories = _menuItems.map((item) => item.category).toSet().toList();
    categories.sort();
    return categories;
  }

  // Get menu items by category
  List<MenuItem> getMenuItemsByCategory(String category) {
    return _menuItems.where((item) => item.category == category).toList();
  }

  // Get stock items (ALL menu items, not just ingredients)
  List<MenuItem> getStockItems() {
    return _menuItems.toList(); // Return all menu items
  }

  // Update stock quantity
  Future<void> updateStockQuantity(String id, double newQuantity) async {
    print('=== MenuProvider.updateStockQuantity START ===');
    print('Item ID: $id');
    print('New Quantity: $newQuantity');
    print('Timestamp: ${DateTime.now()}');
    
    final index = _menuItems.indexWhere((item) => item.id == id);
    if (index != -1) {
      final item = _menuItems[index];
      print('Found menu item: ${item.name}');
      print('Old quantity: ${item.quantity} ${item.unit}');
      print('New quantity: $newQuantity ${item.unit}');
      print('Quantity change: ${item.quantity - newQuantity} ${item.unit}');
      
      final updatedItem = item.copyWith(quantity: newQuantity);
      
      await HiveService.menuItemsBox.putAt(index, updatedItem);
      _menuItems[index] = updatedItem;
      
      print('✅ Updated in Hive database');
      print('✅ Updated in memory');
      print('✅ MenuProvider hash: ${hashCode}');
      
      // Note: Stock screen uses MenuProvider data directly, so no need to sync with StockProvider
      
      notifyListeners();
      print('✅ Notified listeners');
      print('=== MenuProvider.updateStockQuantity COMPLETE ===');
    } else {
      print('❌ ERROR: Menu item not found for ID: $id');
      print('Available menu items: ${_menuItems.map((e) => '${e.name} (${e.id})').toList()}');
      print('=== MenuProvider.updateStockQuantity ERROR ===');
    }
  }

  // Reduce stock quantity for completed orders
  Future<void> reduceStockQuantity(String menuItemId, int quantity) async {
    print('=== MenuProvider.reduceStockQuantity START ===');
    print('Menu Item ID: $menuItemId');
    print('Quantity to reduce: $quantity (type: ${quantity.runtimeType})');
    
    final index = _menuItems.indexWhere((item) => item.id == menuItemId);
    if (index != -1) {
      final item = _menuItems[index];
      print('Found menu item: ${item.name}');
      print('Current stock: ${item.quantity} ${item.unit}');
      print('Current stock type: ${item.quantity.runtimeType}');
      
      final newQuantity = (item.quantity - quantity).clamp(0.0, double.infinity);
      print('New stock after reduction: $newQuantity ${item.unit}');
      print('Stock reduced by: ${item.quantity - newQuantity} units');
      
      _menuItems[index] = item.copyWith(quantity: newQuantity);
      
      // Update in Hive
      await HiveService.menuItemsBox.putAt(index, _menuItems[index]);
      print('✅ Updated in Hive database');
      
      // Note: Stock screen uses MenuProvider data directly, so no need to sync with StockProvider
      print('ℹ️ Stock screen uses MenuProvider data directly - no StockProvider sync needed');
      
      notifyListeners();
      print('✅ Notified listeners');
      print('=== MenuProvider.reduceStockQuantity COMPLETE ===');
    } else {
      print('❌ ERROR: Menu item not found for ID: $menuItemId');
      print('Available menu items: ${_menuItems.map((e) => '${e.name} (${e.id})').toList()}');
      print('=== MenuProvider.reduceStockQuantity ERROR ===');
    }
  }
}
