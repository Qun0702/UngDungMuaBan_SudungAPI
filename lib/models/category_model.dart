class CategoryModel {
  final int categoryId;
  final String code;
  final String name;
  final String? imageURL;
  final int userId;

  CategoryModel({
    required this.categoryId,
    required this.code,
    required this.name,
    this.imageURL,
    required this.userId,
  });

  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    return CategoryModel(
      categoryId: json['categoryId'] ?? 0,
      code: json['code'] ?? '',
      name: json['name'] ?? '',
      imageURL: json['imageURL'],
      userId: json['userId'] ?? 0,
    );
  }

  Map<String, dynamic> toRequestJson() => {
        'code': code,
        'name': name,
        'imageURL': imageURL,
        'userId': userId,
      };
}
