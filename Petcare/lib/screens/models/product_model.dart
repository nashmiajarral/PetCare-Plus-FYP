class ProductModel {
  int? id;

  String name;

  int? categoryId;
  String category;

  double price;
  int stock;

  String image;
  String description;

  String? createdAt;

  ProductModel({
    this.id,
    this.categoryId,
    required this.name,
    required this.category,
    required this.price,
    required this.stock,
    required this.image,
    required this.description,
    this.createdAt,
  });

  // FROM JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['product_id'],

      categoryId: json['category_id'],

      name: json['product_name'] ?? '',

      category:
      json['ProductCategory'] != null
          ? json['ProductCategory']['category_name']
          : '',

      price: double.parse(
        json['price'].toString(),
      ),

      stock: json['stock'] ?? 0,

      image: json['image_url'] ?? '',

      description: json['description'] ?? '',

      createdAt: json['created_at'],
    );
  }

  // TO JSON
  Map<String, dynamic> toJson() {
    return {
      'product_id': id,
      'category_id': categoryId,
      'product_name': name,
      'price': price,
      'stock': stock,
      'image_url': image,
      'description': description,
      'created_at': createdAt,
    };
  }
}
