import 'package:hive/hive.dart';

part 'order.g.dart';

@HiveType(typeId: 1)
class OrderItem {
  @HiveField(0)
  String menuItemId;

  @HiveField(1)
  String menuItemName;

  @HiveField(2)
  double price;

  @HiveField(3)
  int quantity;

  @HiveField(4)
  double total;

  OrderItem({
    required this.menuItemId,
    required this.menuItemName,
    required this.price,
    required this.quantity,
  }) : total = price * quantity;

  Map<String, dynamic> toJson() {
    return {
      'menuItemId': menuItemId,
      'menuItemName': menuItemName,
      'price': price,
      'quantity': quantity,
      'total': total,
    };
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      menuItemId: json['menuItemId'],
      menuItemName: json['menuItemName'],
      price: json['price'].toDouble(),
      quantity: json['quantity'],
    );
  }
}

@HiveType(typeId: 2)
class Order {
  @HiveField(0)
  String id;

  @HiveField(1)
  List<OrderItem> items;

  @HiveField(2)
  double totalAmount;

  @HiveField(3)
  String status; // pending, paid, cancelled

  @HiveField(4)
  String? customerNotes;

  @HiveField(5)
  String? customerName;

  @HiveField(6)
  int createdAtMillis;

  @HiveField(7)
  int updatedAtMillis;

  Order({
    required this.id,
    required this.items,
    required this.totalAmount,
    this.status = 'pending',
    this.customerNotes,
    this.customerName,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAtMillis = (createdAt ?? DateTime.now()).millisecondsSinceEpoch,
        updatedAtMillis = (updatedAt ?? DateTime.now()).millisecondsSinceEpoch {
    // Validate that items are not null or empty if totalAmount > 0
    if (totalAmount > 0 && (items.isEmpty || items.any((item) => item.menuItemName.isEmpty))) {
      print('⚠️ WARNING: Order created with potential serialization issues');
      print('  - Total amount: $totalAmount');
      print('  - Items count: ${items.length}');
      print('  - Items: ${items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    }
  }

  // Getters for DateTime
  DateTime get createdAt => DateTime.fromMillisecondsSinceEpoch(createdAtMillis);
  DateTime get updatedAt => DateTime.fromMillisecondsSinceEpoch(updatedAtMillis);

  // Validate order integrity
  bool get isValid {
    return id.isNotEmpty && 
           items.isNotEmpty && 
           items.every((item) => item.menuItemName.isNotEmpty && item.quantity > 0) &&
           totalAmount > 0;
  }

  // Get a safe copy with validated items
  Order get validatedCopy {
    final validItems = items.where((item) => 
      item.menuItemName.isNotEmpty && 
      item.quantity > 0 && 
      item.price > 0
    ).toList();
    
    if (validItems.isEmpty && totalAmount > 0) {
      print('❌ CRITICAL: Order has total amount but no valid items!');
      print('  - Order ID: $id');
      print('  - Total amount: $totalAmount');
      print('  - Original items: ${items.map((e) => '${e.menuItemName} (${e.quantity})').toList()}');
    }
    
    double newTotal = 0.0;
    for (final item in validItems) {
      newTotal += item.total;
    }
    
    return copyWith(
      items: validItems,
      totalAmount: newTotal,
    );
  }

  Order copyWith({
    String? id,
    List<OrderItem>? items,
    double? totalAmount,
    String? status,
    String? customerNotes,
    String? customerName,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Order(
      id: id ?? this.id,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      customerNotes: customerNotes ?? this.customerNotes,
      customerName: customerName ?? this.customerName,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'items': items.map((item) => item.toJson()).toList(),
      'totalAmount': totalAmount,
      'status': status,
      'customerNotes': customerNotes,
      'customerName': customerName,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'],
      items: (json['items'] as List)
          .map((item) => OrderItem.fromJson(item))
          .toList(),
      totalAmount: json['totalAmount'].toDouble(),
      status: json['status'],
      customerNotes: json['customerNotes'],
      customerName: json['customerName'],
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }
}
