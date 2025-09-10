import 'package:hive/hive.dart';

part 'menu_item.g.dart';

@HiveType(typeId: 0)
class MenuItem {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  double price;

  @HiveField(4)
  String category;

  @HiveField(5)
  bool isAvailable;

  @HiveField(6)
  int createdAtMillis;

  @HiveField(7)
  int updatedAtMillis;

  @HiveField(8)
  double quantity;

  @HiveField(9)
  String unit;

  @HiveField(10)
  bool isVeg;

  @HiveField(11)
  String? imagePath;

  MenuItem({
    required this.id,
    required this.name,
    this.description,
    required this.price,
    required this.category,
    this.isAvailable = true,
    required this.quantity,
    required this.unit,
    this.isVeg = true,
    this.imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAtMillis = (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
        updatedAtMillis = (updatedAt ?? DateTime.now()).millisecondsSinceEpoch;

  // Getters for DateTime
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMillis);
  DateTime get updatedAt => DateTime.fromMillisecondsSinceEpoch(updatedAtMillis);

  MenuItem copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    String? category,
    bool? isAvailable,
    double? quantity,
    String? unit,
    bool? isVeg,
    String? imagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      category: category ?? this.category,
      isAvailable: isAvailable ?? this.isAvailable,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isVeg: isVeg ?? this.isVeg,
      imagePath: imagePath ?? this.imagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'isAvailable': isAvailable,
      'quantity': quantity,
      'unit': unit,
      'isVeg': isVeg,
      'imagePath': imagePath,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      price: json['price'].toDouble(),
      category: json['category'],
      isAvailable: json['isAvailable'],
      quantity: json['quantity']?.toDouble() ?? 0.0,
      unit: json['unit'] ?? '',
      isVeg: json['isVeg'] ?? true,
      imagePath: json['imagePath'],
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  // Stock-related getters for compatibility with stock screen
  bool get isLowStock {
    // For ingredients, use a more flexible threshold
    if (category == 'Ingredients') {
      // Use 10% of price as minimum stock threshold, or 5.0, whichever is higher
      final minThreshold = (price * 0.1).clamp(5.0, 20.0);
      return quantity <= minThreshold;
    }
    // For other items, use fixed threshold
    return quantity <= 5.0;
  }
  
  double get totalValue => quantity * price; // Total value of stock
}
