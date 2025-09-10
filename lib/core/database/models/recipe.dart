import 'package:hive/hive.dart';
part 'recipe.g.dart';

@HiveType(typeId: 3)
class Recipe {
  @HiveField(0)
  String id;
  
  @HiveField(1)
  String menuItemId;
  
  @HiveField(2)
  String menuItemName;
  
  @HiveField(3)
  List<RecipeIngredient> ingredients;
  
  @HiveField(4)
  int createdAtMillis;
  
  @HiveField(5)
  int updatedAtMillis;

  Recipe({
    required this.id,
    required this.menuItemId,
    required this.menuItemName,
    required this.ingredients,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : createdAtMillis = (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
       updatedAtMillis = (updatedAt ?? DateTime.now()).millisecondsSinceEpoch;

  // Getters for DateTime
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMillis);
  DateTime get updatedAt => DateTime.fromMillisecondsSinceEpoch(updatedAtMillis);

  Recipe copyWith({
    String? id,
    String? menuItemId,
    String? menuItemName,
    List<RecipeIngredient>? ingredients,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Recipe(
      id: id ?? this.id,
      menuItemId: menuItemId ?? this.menuItemId,
      menuItemName: menuItemName ?? this.menuItemName,
      ingredients: ingredients ?? this.ingredients,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'ingredients': ingredients.map((i) => i.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Recipe.fromJson(Map<String, dynamic> json) {
    return Recipe(
      id: json['id'],
      menuItemId: json['menuItemId'],
      menuItemName: json['menuItemName'],
      ingredients: (json['ingredients'] as List)
          .map((i) => RecipeIngredient.fromJson(i))
          .toList(),
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}

@HiveType(typeId: 4)
class RecipeIngredient {
  @HiveField(0)
  String ingredientId;
  
  @HiveField(1)
  String ingredientName;
  
  @HiveField(2)
  double quantity;
  
  @HiveField(3)
  String unit;

  RecipeIngredient({
    required this.ingredientId,
    required this.ingredientName,
    required this.quantity,
    required this.unit,
  });

  RecipeIngredient copyWith({
    String? ingredientId,
    String? ingredientName,
    double? quantity,
    String? unit,
  }) {
    return RecipeIngredient(
      ingredientId: ingredientId ?? this.ingredientId,
      ingredientName: ingredientName ?? this.ingredientName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'ingredientId': ingredientId,
      'ingredientName': ingredientName,
      'quantity': quantity,
      'unit': unit,
    };
  }

  factory RecipeIngredient.fromJson(Map<String, dynamic> json) {
    return RecipeIngredient(
      ingredientId: json['ingredientId'],
      ingredientName: json['ingredientName'],
      quantity: json['quantity'].toDouble(),
      unit: json['unit'],
    );
  }
}
