import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hive/hive.dart';
import 'package:cafe_manager_lite/core/database/models/menu_item.dart';
import 'package:cafe_manager_lite/core/database/models/order.dart';
import 'package:cafe_manager_lite/core/database/models/recipe.dart';
import 'package:cafe_manager_lite/core/database/models/ingredient.dart';

class HiveService {
  static const String _menuItemsBox = 'menu_items';
  static const String _ordersBox = 'orders';
  static const String _ingredientsBox = 'ingredients';
  static const String _recipesBox = 'recipes';
  static const String _dailyReportsBox = 'daily_reports';
  static const String _staffNotesBox = 'staff_notes';
  static const String _appSettingsBox = 'app_settings';

  // Safely register an adapter without conflicts
  static void safeRegisterAdapter<T>(TypeAdapter<T> adapter) {
    try {
      Hive.registerAdapter(adapter);
      debugPrint('Successfully registered adapter for ${T.toString()}');
    } catch (e) {
      debugPrint('Adapter for ${T.toString()} already registered: $e');
    }
  }

  static Future<void> initialize() async {
    // Initialize Hive
    await Hive.initFlutter();
    
    // Clear any existing adapters to prevent conflicts
    try {
      Hive.resetAdapters();
      debugPrint('Hive adapters reset successfully');
    } catch (e) {
      debugPrint('Hive adapters reset failed (this is normal on first run): $e');
    }
    
    // Register adapters in correct order (dependencies first)
    debugPrint('Registering Hive adapters...');
    
    // Register DateTime adapter first (required for Order model)
    // Note: DateTime adapter is automatically registered by Hive
    debugPrint('DateTime adapter should be auto-registered by Hive');
    
    // DateTime should be automatically supported in Hive 2.2.3
    debugPrint('DateTime should be automatically supported in Hive 2.2.3');
    
    // Register custom adapters
    safeRegisterAdapter(MenuItemAdapter());
    safeRegisterAdapter(OrderItemAdapter()); // Register OrderItemAdapter first
    safeRegisterAdapter(OrderAdapter());     // Then OrderAdapter
    safeRegisterAdapter(RecipeAdapter());
    safeRegisterAdapter(RecipeIngredientAdapter());
    safeRegisterAdapter(IngredientAdapter());
    debugPrint('All Hive adapters registered');
    
    try {
      // Open boxesil back button is cut off at the bottom


      await Hive.openBox<MenuItem>(_menuItemsBox);
      await Hive.openBox<Order>(_ordersBox);
      await Hive.openBox<Ingredient>(_ingredientsBox);
      await Hive.openBox<Recipe>(_recipesBox);
      await Hive.openBox(_dailyReportsBox);
      await Hive.openBox(_staffNotesBox);
      await Hive.openBox(_appSettingsBox);
      debugPrint('All Hive boxes opened successfully');
    } catch (e) {
      // If there's an error (like unknown typeId), clear all data and try again
      debugPrint('Hive initialization error: $e');
      debugPrint('Clearing all Hive data and reinitializing...');
      
      await Hive.deleteBoxFromDisk(_menuItemsBox);
      await Hive.deleteBoxFromDisk(_ordersBox);
      await Hive.deleteBoxFromDisk(_ingredientsBox);
      await Hive.deleteBoxFromDisk(_recipesBox);
      await Hive.deleteBoxFromDisk(_dailyReportsBox);
      await Hive.deleteBoxFromDisk(_staffNotesBox);
      await Hive.deleteBoxFromDisk(_appSettingsBox);
      
      // Try opening boxes again
      await Hive.openBox<MenuItem>(_menuItemsBox);
      await Hive.openBox<Order>(_ordersBox);
      await Hive.openBox<Ingredient>(_ingredientsBox);
      await Hive.openBox<Recipe>(_recipesBox);
      await Hive.openBox(_dailyReportsBox);
      await Hive.openBox(_staffNotesBox);
      await Hive.openBox(_appSettingsBox);
      debugPrint('Hive boxes reopened after error recovery');
    }
  }

  // Menu Items
  static Box<MenuItem> get menuItemsBox => Hive.box<MenuItem>(_menuItemsBox);
  
  // Orders
  static Box<Order> get ordersBox => Hive.box<Order>(_ordersBox);
  
  // Ingredients
  static Box<Ingredient> get ingredientsBox => Hive.box<Ingredient>(_ingredientsBox);
  
  // Recipes
  static Box<Recipe> get recipesBox => Hive.box<Recipe>(_recipesBox);
  
  // Daily Reports
  static Box get dailyReportsBox => Hive.box(_dailyReportsBox);
  
  // Staff Notes
  static Box get staffNotesBox => Hive.box(_staffNotesBox);
  
  // App Settings
  static Box get appSettingsBox => Hive.box(_appSettingsBox);

  // Clear all data (for fixing adapter issues)
  static Future<void> clearAllData() async {
    try {
      await menuItemsBox.clear();
      await ingredientsBox.clear();
      await ordersBox.clear();
      await recipesBox.clear();
      print('✅ All Hive data cleared successfully');
    } catch (e) {
      print('❌ Error clearing Hive data: $e');
    }
  }

  static Future<void> closeBoxes() async {
    await Hive.close();
  }

  // Nuclear option - completely delete all database files
  static Future<void> nuclearReset() async {
    try {
      debugPrint('HiveService: Starting comprehensive nuclear reset...');
      
      // Close all boxes first
      await Hive.close();
      debugPrint('HiveService: All boxes closed');
      
      // Delete all database files
      await Hive.deleteBoxFromDisk(_menuItemsBox);
      await Hive.deleteBoxFromDisk(_ordersBox);
      await Hive.deleteBoxFromDisk(_ingredientsBox);
      await Hive.deleteBoxFromDisk(_recipesBox);
      await Hive.deleteBoxFromDisk(_dailyReportsBox);
      await Hive.deleteBoxFromDisk(_staffNotesBox);
      await Hive.deleteBoxFromDisk(_appSettingsBox);
      
      debugPrint('HiveService: All database files deleted');
      
      // Reset all adapters
      try {
        Hive.resetAdapters();
        debugPrint('HiveService: All adapters reset');
      } catch (e) {
        debugPrint('HiveService: Adapter reset failed (normal): $e');
      }
      
      // Reinitialize Hive completely
      await Hive.initFlutter();
      debugPrint('HiveService: Hive reinitialized');
      
      // Re-register all adapters fresh
      debugPrint('HiveService: Re-registering adapters...');
      Hive.registerAdapter(MenuItemAdapter());
      Hive.registerAdapter(OrderItemAdapter());
      Hive.registerAdapter(OrderAdapter());
      Hive.registerAdapter(RecipeAdapter());
      Hive.registerAdapter(RecipeIngredientAdapter());
      Hive.registerAdapter(IngredientAdapter());
      
      debugPrint('HiveService: All adapters re-registered');
      
      // Open all boxes fresh
      await Hive.openBox<MenuItem>(_menuItemsBox);
      await Hive.openBox<Order>(_ordersBox);
      await Hive.openBox<Ingredient>(_ingredientsBox);
      await Hive.openBox<Recipe>(_recipesBox);
      await Hive.openBox(_dailyReportsBox);
      await Hive.openBox(_staffNotesBox);
      await Hive.openBox(_appSettingsBox);
      
      debugPrint('HiveService: All boxes opened fresh');
      
      // Compact the orders box to ensure clean state
      try {
        await Hive.box<Order>(_ordersBox).compact();
        debugPrint('HiveService: Orders box compacted successfully');
      } catch (e) {
        debugPrint('HiveService: Could not compact orders box: $e');
      }
      
      debugPrint('HiveService: Comprehensive nuclear reset completed successfully');
      
    } catch (e) {
      debugPrint('HiveService: Error during nuclear reset: $e');
      rethrow;
    }
  }
}
