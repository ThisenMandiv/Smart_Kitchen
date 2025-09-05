class Item {
  final int id;
  final String name;
  final String? category;
  final String? unit;
  final int quantity;
  final String? supplier;
  final int? reorderLevel;
  final int currentStock;

  Item({
    required this.id,
    required this.name,
    this.category,
    this.unit,
    required this.quantity,
    this.supplier,
    this.reorderLevel,
    this.currentStock = 0,
  });

  factory Item.fromJson(Map<String, dynamic> json) {
    final int qty = (json['quantity'] ?? 0) as int;
    return Item(
      id: json['id'] as int,
      name: (json['name'] ?? '') as String,
      category: json['category'] as String?,
      unit: json['unit'] as String?,
      quantity: qty,
      supplier: json['supplier'] as String?,
      reorderLevel: json['reorderLevel'] as int?,
      currentStock: (json['currentStock'] ?? qty ?? 0) as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'unit': unit,
      'quantity': quantity,
      'supplier': supplier,
      'reorderLevel': reorderLevel,
      'currentStock': currentStock,
    };
  }
}