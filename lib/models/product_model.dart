/// Product model for the product listing
class Product {
  final int? id;
  final String? name;
  final String? description;
  final String? price; // Changed to String to handle "10/-KG" format
  final String? unit;
  final String? category;
  final String? image;
  final bool? isActive;
  final String? createdAt;
  final String? updatedAt;

  Product({
    this.id,
    this.name,
    this.description,
    this.price,
    this.unit,
    this.category,
    this.image,
    this.isActive,
    this.createdAt,
    this.updatedAt,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      // Handle both 'id' and 'product_id' field names
      id: json['id'] ?? json['product_id'],
      // Handle both 'name' and 'product_name' field names
      name: json['name'] ?? json['product_name'],
      description: json['description'],
      // Handle price as string (e.g. "10/-KG") or number
      price: json['price']?.toString() ?? json['product_price']?.toString(),
      unit: json['unit'],
      category: json['category'],
      // Handle both 'image' and 'product_image' field names
      image: json['image'] ?? json['product_image'],
      isActive: json['is_active'] == 1 || json['is_active'] == true,
      createdAt: json['created_at'],
      updatedAt: json['updated_at'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'unit': unit,
      'category': category,
      'image': image,
      'is_active': isActive,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
  }

  /// Helper to parse a list of products from JSON
  static List<Product> listFromJson(List<dynamic> jsonList) {
    return jsonList.map((json) => Product.fromJson(json)).toList();
  }
}
