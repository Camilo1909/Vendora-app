class Product {
  final int id;
  final String name;
  final String sku;
  final String type;
  final double costPrice;
  final double salePrice;
  final int stock;
  final int lowStockAlert;
  final bool active;
  final bool isLowStock;

  Product({
    required this.id,
    required this.name,
    required this.sku,
    required this.type,
    required this.costPrice,
    required this.salePrice,
    required this.stock,
    required this.lowStockAlert,
    required this.active,
    required this.isLowStock,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      sku: json['sku'],
      type: json['type'],
      costPrice: double.parse(json['cost_price'].toString()),
      salePrice: double.parse(json['sale_price'].toString()),
      stock: json['stock'],
      lowStockAlert: json['low_stock_alert'],
      active: json['active'],
      isLowStock: json['is_low_stock'],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'type': type,
        'cost_price': costPrice,
        'sale_price': salePrice,
        'stock': stock,
        'low_stock_alert': lowStockAlert,
      };

  String get typeLabel => type == 'inventory' ? 'Inventario' : 'Encargo';
  bool get isInventory => type == 'inventory';
}
