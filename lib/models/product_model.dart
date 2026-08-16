class ProductModel {
  final int productId;
  final String code;
  final String name;
  final int categoryId;
  final String? categoryName;
  final double price;
  final int quantity;
  final String? imageURL;
  final int userId;

  ProductModel({
    required this.productId,
    required this.code,
    required this.name,
    required this.categoryId,
    this.categoryName,
    required this.price,
    required this.quantity,
    this.imageURL,
    required this.userId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    // `category` field trong API có thể trả về string (tên) hoặc object
    String? catName;
    final cat = json['category'];
    if (cat is String) {
      catName = cat;
    } else if (cat is Map) {
      catName = cat['name']?.toString();
    }

    return ProductModel(
      productId: json['productId'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      categoryId: json['categoryId'] ?? 0,
      categoryName: catName,
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      imageURL: json['imageURL'],
      userId: json['userId'] ?? 0,
    );
  }

  Map<String, dynamic> toRequestJson() => {
        'code': code,
        'name': name,
        'categoryId': categoryId,
        'price': price,
        'quantity': quantity,
        'imageURL': imageURL,
        'userId': userId,
      };

  bool get inStock => quantity > 0;
}
