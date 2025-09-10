import 'package:flutter/material.dart';
import '../../core/database/hive_service.dart';
import '../../core/database/models/recipe.dart';
import '../../core/database/models/menu_item.dart';
import '../../core/database/models/ingredient.dart';
import '../../core/database/models/order.dart';
import 'package:uuid/uuid.dart';

class RecipeProvider extends ChangeNotifier {
  final List<Recipe> _recipes = [];
  final _uuid = const Uuid();

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  // Initialize and load recipes
  Future<void> initialize() async {
    await _loadRecipes();
  }

  // Load recipes from Hive
  Future<void> _loadRecipes() async {
    print('=== RecipeProvider._loadRecipes START ===');
    final box = HiveService.recipesBox;
    print('Hive recipes box length: ${box.length}');
    
    _recipes.clear();
    _recipes.addAll(box.values.toList());
    
    print('Loaded ${_recipes.length} recipes from Hive');
    for (int i = 0; i < _recipes.length; i++) {
      final recipe = _recipes[i];
      print('Recipe $i - ID: ${recipe.id}');
      print('Recipe $i - Menu Item: ${recipe.menuItemName}');
      print('Recipe $i - Ingredients count: ${recipe.ingredients.length}');
      print('Recipe $i - Ingredients: ${recipe.ingredients.map((e) => '${e.ingredientName} (${e.quantity} ${e.unit})').toList()}');
    }
    
    notifyListeners();
    print('✅ Notified listeners');
    print('=== RecipeProvider._loadRecipes COMPLETE ===');
  }

  // Add new recipe
  Future<void> addRecipe({
    required String menuItemId,
    required String menuItemName,
    required List<RecipeIngredient> ingredients,
  }) async {
    print('=== RecipeProvider.addRecipe START ===');
    print('Menu Item ID: $menuItemId');
    print('Menu Item Name: $menuItemName');
    print('Ingredients count: ${ingredients.length}');
    print('Ingredients: ${ingredients.map((e) => '${e.ingredientName} (${e.quantity} ${e.unit})').toList()}');
    
    final recipe = Recipe(
      id: _uuid.v4(),
      menuItemId: menuItemId,
      menuItemName: menuItemName,
      ingredients: ingredients,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    print('Created recipe with ID: ${recipe.id}');

    await HiveService.recipesBox.add(recipe);
    _recipes.add(recipe);
    
    print('✅ Recipe added to Hive and memory');
    print('Memory recipes count: ${_recipes.length}');
    
    notifyListeners();
    print('✅ Notified listeners');
    print('=== RecipeProvider.addRecipe COMPLETE ===');
  }

  // Update recipe
  Future<void> updateRecipe({
    required String id,
    required String menuItemId,
    required String menuItemName,
    required List<RecipeIngredient> ingredients,
  }) async {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index != -1) {
      final updatedRecipe = _recipes[index].copyWith(
        menuItemId: menuItemId,
        menuItemName: menuItemName,
        ingredients: ingredients,
        updatedAt: DateTime.now(),
      );

      await HiveService.recipesBox.putAt(index, updatedRecipe);
      _recipes[index] = updatedRecipe;
      notifyListeners();
    }
  }

  // Delete recipe
  Future<void> deleteRecipe(String id) async {
    final index = _recipes.indexWhere((recipe) => recipe.id == id);
    if (index != -1) {
      await HiveService.recipesBox.deleteAt(index);
      _recipes.removeAt(index);
      notifyListeners();
    }
  }

  // Get recipe by ID
  Recipe? getRecipeById(String id) {
    try {
      return _recipes.firstWhere((recipe) => recipe.id == id);
    } catch (e) {
      return null;
    }
  }

  // Get recipe by menu item ID
  Recipe? getRecipeByMenuItemId(String menuItemId) {
    try {
      return _recipes.firstWhere((recipe) => recipe.menuItemId == menuItemId);
    } catch (e) {
      return null;
    }
  }

  // Get all recipes for a menu item
  List<Recipe> getRecipesByMenuItemId(String menuItemId) {
    return _recipes.where((recipe) => recipe.menuItemId == menuItemId).toList();
  }

  // Get all recipes
  List<Recipe> getAllRecipes() {
    return _recipes.toList();
  }

  // Clear all recipes
  Future<void> clearAllRecipes() async {
    await HiveService.recipesBox.clear();
    _recipes.clear();
    notifyListeners();
  }

  // Create a simple recipe for a menu item (1:1 ratio with ingredients)
  Future<void> createSimpleRecipe({
    required String menuItemId,
    required String menuItemName,
    required double quantity,
    required String unit,
  }) async {
    print('=== RecipeProvider.createSimpleRecipe START ===');
    print('Menu Item ID: $menuItemId');
    print('Menu Item Name: $menuItemName');
    print('Quantity: $quantity $unit');
    
    // Create a simple recipe where the menu item uses itself as an ingredient
    final ingredient = RecipeIngredient(
      ingredientId: menuItemId,
      ingredientName: menuItemName,
      quantity: quantity,
      unit: unit,
    );
    
    await addRecipe(
      menuItemId: menuItemId,
      menuItemName: menuItemName,
      ingredients: [ingredient],
    );
    
    print('✅ Simple recipe created');
    print('=== RecipeProvider.createSimpleRecipe COMPLETE ===');
  }

  // Get ingredients needed for a menu item
  List<RecipeIngredient> getIngredientsForMenuItem(String menuItemId) {
    final recipe = getRecipeByMenuItemId(menuItemId);
    return recipe?.ingredients ?? [];
  }

  // Calculate total ingredients needed for an order
  Map<String, double> calculateIngredientsForOrder(List<OrderItem> orderItems) {
    print('=== RecipeProvider.calculateIngredientsForOrder START ===');
    print('Order items count: ${orderItems.length}');
    print('Order items: ${orderItems.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    
    final Map<String, double> totalIngredients = {};
    
    for (final orderItem in orderItems) {
      final recipe = getRecipeByMenuItemId(orderItem.menuItemId);
      if (recipe != null) {
        print('Found recipe for ${orderItem.menuItemName}');
        print('Recipe ingredients: ${recipe.ingredients.map((e) => '${e.ingredientName} (${e.quantity} ${e.unit})').toList()}');
        
        for (final ingredient in recipe.ingredients) {
          final key = '${ingredient.ingredientId}_${ingredient.unit}';
          final currentQuantity = totalIngredients[key] ?? 0.0;
          final neededQuantity = ingredient.quantity * orderItem.quantity;
          
          totalIngredients[key] = currentQuantity + neededQuantity;
          
          print('Ingredient: ${ingredient.ingredientName}');
          print('  - Per item: ${ingredient.quantity} ${ingredient.unit}');
          print('  - Order quantity: ${orderItem.quantity}');
          print('  - Total needed: $neededQuantity ${ingredient.unit}');
          print('  - Running total: ${totalIngredients[key]} ${ingredient.unit}');
        }
      } else {
        print('⚠️ No recipe found for ${orderItem.menuItemName} - using simple 1:1 ratio');
        // If no recipe exists, assume 1:1 ratio (menu item uses itself as ingredient)
        // We'll need to get the unit from the menu item later
        final key = '${orderItem.menuItemId}';
        final currentQuantity = totalIngredients[key] ?? 0.0;
        totalIngredients[key] = currentQuantity + orderItem.quantity;
        
        print('Simple ingredient calculation:');
        print('  - Menu item: ${orderItem.menuItemName}');
        print('  - Quantity needed: ${orderItem.quantity}');
        print('  - Running total: ${totalIngredients[key]}');
      }
    }
    
    print('Final ingredients needed:');
    for (final entry in totalIngredients.entries) {
      print('  - ${entry.key}: ${entry.value}');
    }
    
    print('=== RecipeProvider.calculateIngredientsForOrder COMPLETE ===');
    return totalIngredients;
  }
}
