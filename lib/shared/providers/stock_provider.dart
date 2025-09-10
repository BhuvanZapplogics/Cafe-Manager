import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../../core/database/hive_service.dart';
import '../../core/database/models/ingredient.dart';

class StockProvider extends ChangeNotifier {
  List<Ingredient> _ingredients = [];
  bool _isInitialized = false;
  List<String> _lowStockAlerts = []; // Track recent low stock alerts

  List<Ingredient> get ingredients => _ingredients;
  bool get isInitialized => _isInitialized;
  List<String> get lowStockAlerts => List.unmodifiable(_lowStockAlerts);

  Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      await _loadIngredients();
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error initializing StockProvider: $e');
    }
  }

  Future<void> _loadIngredients() async {
    try {
      final box = HiveService.ingredientsBox;
      _ingredients = box.values.toList();
    } catch (e) {
      debugPrint('Error loading ingredients: $e');
      _ingredients = [];
    }
  }

  Future<void> addIngredient(Ingredient ingredient) async {
    try {
      final box = HiveService.ingredientsBox;
      await box.put(ingredient.id, ingredient);
      await _loadIngredients();
      notifyListeners();
      
      // Check for low stock after adding
      _checkLowStockAlert(ingredient);
    } catch (e) {
      debugPrint('Error adding ingredient: $e');
    }
  }

  Future<void> updateIngredient(Ingredient ingredient) async {
    try {
      final box = HiveService.ingredientsBox;
      await box.put(ingredient.id, ingredient);
      await _loadIngredients();
      notifyListeners();
      
      // Check for low stock after updating
      _checkLowStockAlert(ingredient);
    } catch (e) {
      debugPrint('Error updating ingredient: $e');
    }
  }

  Future<void> deleteIngredient(String id) async {
    try {
      final box = HiveService.ingredientsBox;
      await box.delete(id);
      await _loadIngredients();
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting ingredient: $e');
    }
  }

  // Update stock quantity for menu items
  Future<void> updateStockQuantity(String menuItemId, double newQuantity) async {
    print('=== StockProvider.updateStockQuantity START ===');
    print('Menu Item ID: $menuItemId');
    print('New quantity: $newQuantity');
    
    try {
      // Find the ingredient by ID (menuItemId)
      final index = _ingredients.indexWhere((ing) => ing.id == menuItemId);
      if (index != -1) {
        final ingredient = _ingredients[index];
        print('Found ingredient: ${ingredient.name}');
        print('Current stock: ${ingredient.quantity} ${ingredient.unit}');
        
        final updatedIngredient = ingredient.copyWith(
          quantity: newQuantity,
          lastUpdated: DateTime.now(),
        );
        
        // Update in memory
        _ingredients[index] = updatedIngredient;
        print('Updated in memory: ${updatedIngredient.quantity} ${updatedIngredient.unit}');
        
        // Update in Hive
        await HiveService.ingredientsBox.putAt(index, updatedIngredient);
        print('✅ Updated in Hive database');
        
        // Check for low stock alert
        _checkLowStockAlert(updatedIngredient);
        
        notifyListeners();
        print('✅ Notified listeners');
        print('StockProvider: Updated stock for ${ingredient.name} to $newQuantity');
        print('=== StockProvider.updateStockQuantity COMPLETE ===');
      } else {
        print('❌ ERROR: Ingredient not found for ID: $menuItemId');
        print('Available ingredients: ${_ingredients.map((e) => '${e.name} (${e.id})').toList()}');
        print('StockProvider: Ingredient not found for ID: $menuItemId');
        print('=== StockProvider.updateStockQuantity ERROR ===');
      }
    } catch (e) {
      print('❌ ERROR in StockProvider.updateStockQuantity: $e');
      print('StockProvider: Error updating stock quantity: $e');
      print('=== StockProvider.updateStockQuantity ERROR ===');
    }
  }

  // Check for low stock and create alert
  void _checkLowStockAlert(Ingredient ingredient) {
    if (ingredient.isLowStock) {
      final alertMessage = 'Low stock alert: ${ingredient.name} is running low (${ingredient.quantity} ${ingredient.unit} remaining)';
      
      // Only add if not already in alerts
      if (!_lowStockAlerts.contains(alertMessage)) {
        _lowStockAlerts.add(alertMessage);
        print('🚨 LOW STOCK ALERT: $alertMessage');
        
        // Here you could add push notification logic
        _showLowStockNotification(ingredient);
      }
    } else {
      // Remove alert if stock is no longer low
      _lowStockAlerts.removeWhere((alert) => alert.contains(ingredient.name));
    }
  }

  // Show low stock notification (placeholder for future implementation)
  void _showLowStockNotification(Ingredient ingredient) {
    // TODO: Implement push notification
    // This is where you would integrate with flutter_local_notifications
    print('📱 Notification: Low stock for ${ingredient.name}');
  }

  // Clear low stock alerts
  void clearLowStockAlerts() {
    _lowStockAlerts.clear();
    notifyListeners();
  }

  // Get critical stock items (very low stock)
  List<Ingredient> getCriticalStockItems() {
    return _ingredients.where((ing) => ing.quantity <= (ing.minimumStock * 0.5)).toList();
  }

  // Get stock items that need reordering
  List<Ingredient> getReorderItems() {
    return _ingredients.where((ing) => ing.quantity <= ing.minimumStock).toList();
  }

  // Get ingredient by ID
  Ingredient? getIngredientById(String id) {
    try {
      return _ingredients.firstWhere((ing) => ing.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get ingredient by name
  Ingredient? getIngredientByName(String name) {
    try {
      return _ingredients.firstWhere((ing) => ing.name.toLowerCase() == name.toLowerCase());
    } catch (e) {
      return null;
    }
  }

  List<Ingredient> getIngredientsByCategory(String category) {
    return _ingredients.where((ing) => ing.category == category).toList();
  }

  List<Ingredient> getLowStockIngredients() {
    return _ingredients.where((ing) => ing.isLowStock).toList();
  }

  int getTotalIngredientsCount() {
    return _ingredients.length;
  }

  int getCurrentIngredientsCount() {
    return _ingredients.length;
  }

  int getLowStockCount() {
    return _ingredients.where((ing) => ing.isLowStock).length;
  }

  int getCriticalStockCount() {
    return getCriticalStockItems().length;
  }

  // Get total stock value
  double getTotalStockValue() {
    return _ingredients.fold(0.0, (sum, ing) => sum + ing.totalValue);
  }

  // Get stock value by category
  double getStockValueByCategory(String category) {
    return _ingredients
        .where((ing) => ing.category == category)
        .fold(0.0, (sum, ing) => sum + ing.totalValue);
  }

  // Get stock summary for reports
  Map<String, dynamic> getStockSummary() {
    final totalItems = getTotalIngredientsCount();
    final lowStockItems = getLowStockCount();
    final criticalItems = getCriticalStockCount();
    final totalValue = getTotalStockValue();
    
    return {
      'totalItems': totalItems,
      'lowStockItems': lowStockItems,
      'criticalItems': criticalItems,
      'totalValue': totalValue,
      'lowStockPercentage': totalItems > 0 ? (lowStockItems / totalItems * 100) : 0,
    };
  }

  Future<void> completeReset() async {
    try {
      final box = HiveService.ingredientsBox;
      await box.clear();
      _ingredients = [];
      notifyListeners();
    } catch (e) {
      debugPrint('Error resetting stock: $e');
    }
  }

  Future<void> clearAllStock() async {
    try {
      debugPrint('StockProvider: Starting aggressive clear...');
      
      // Clear ingredients box
      final ingredientsBox = HiveService.ingredientsBox;
      await ingredientsBox.clear();
      debugPrint('StockProvider: Cleared ingredients box');
      
      // Also clear any menu items with category "Ingredients" to ensure complete cleanup
      final menuItemsBox = HiveService.menuItemsBox;
      final menuItems = menuItemsBox.values.toList();
      debugPrint('StockProvider: Found ${menuItems.length} menu items');
      
      for (int i = menuItems.length - 1; i >= 0; i--) {
        if (menuItems[i].category == 'Ingredients') {
          debugPrint('StockProvider: Removing menu item: ${menuItems[i].name}');
          await menuItemsBox.deleteAt(i);
        }
      }
      
      // Reset the provider state
      _ingredients = [];
      _isInitialized = false;
      
      // Force reload from empty database
      await _loadIngredients();
      
      debugPrint('StockProvider: Clear complete. Current ingredients: ${_ingredients.length}');
      notifyListeners();
    } catch (e) {
      debugPrint('Error clearing stock: $e');
    }
  }

  // Force reload from database
  Future<void> forceReload() async {
    try {
      debugPrint('StockProvider: Force reloading...');
      await _loadIngredients();
      debugPrint('StockProvider: Reloaded ${_ingredients.length} ingredients');
      debugPrint('StockProvider: Ingredients: ${_ingredients.map((e) => e.name).toList()}');
      notifyListeners();
    } catch (e) {
      debugPrint('Error force reloading: $e');
    }
  }

  // Nuclear reset - completely delete all database files
  Future<void> nuclearReset() async {
    try {
      debugPrint('StockProvider: Starting nuclear reset...');
      
      // Call HiveService nuclear reset
      await HiveService.nuclearReset();
      
      // Reset provider state
      _ingredients = [];
      _isInitialized = false;
      
      // Reinitialize
      await initialize();
      
      debugPrint('StockProvider: Nuclear reset complete');
      notifyListeners();
    } catch (e) {
      debugPrint('Error in nuclear reset: $e');
    }
  }
}
