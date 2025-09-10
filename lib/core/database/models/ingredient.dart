import 'package:hive/hive.dart';

part 'ingredient.g.dart';

@HiveType(typeId: 5)
class Ingredient {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  double quantity;

  @HiveField(3)
  String unit;

  @HiveField(4)
  double pricePerUnit;

  @HiveField(5)
  double minimumStock;

  @HiveField(6)
  int lastUpdatedMillis;

  @HiveField(7)
  String category;

  @HiveField(8)
  String? notes;

  Ingredient({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    required this.pricePerUnit,
    required this.minimumStock,
    DateTime? lastUpdated,
    required this.category,
    this.notes,
  }) : lastUpdatedMillis = (lastUpdated ?? DateTime.now()).millisecondsSinceEpoch;

  // Getter for DateTime
  DateTime get lastUpdated => DateTime.fromMillisecondsSinceEpoch(lastUpdatedMillis);

  double get totalValue => quantity * pricePerUnit;

  bool get isLowStock => quantity <= minimumStock;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'quantity': quantity,
      'unit': unit,
      'pricePerUnit': pricePerUnit,
      'minimumStock': minimumStock,
      'lastUpdated': lastUpdated.toIso8601String(),
      'category': category,
      'notes': notes,
    };
  }

  factory Ingredient.fromJson(Map<String, dynamic> json) {
    return Ingredient(
      id: json['id'],
      name: json['name'],
      quantity: json['quantity'].toDouble(),
      unit: json['unit'],
      pricePerUnit: json['pricePerUnit'].toDouble(),
      minimumStock: json['minimumStock'].toDouble(),
      lastUpdated: DateTime.parse(json['lastUpdated']),
      category: json['category'],
      notes: json['notes'],
    );
  }

  Ingredient copyWith({
    String? id,
    String? name,
    double? quantity,
    String? unit,
    double? pricePerUnit,
    double? minimumStock,
    DateTime? lastUpdated,
    String? category,
    String? notes,
  }) {
    return Ingredient(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      pricePerUnit: pricePerUnit ?? this.pricePerUnit,
      minimumStock: minimumStock ?? this.minimumStock,
      lastUpdated: lastUpdated ?? this.lastUpdated,
      category: category ?? this.category,
      notes: notes ?? this.notes,
    );
  }
}
