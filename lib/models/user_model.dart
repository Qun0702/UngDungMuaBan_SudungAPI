class UserModel {
  final int userId;
  final String email;
  final String fullname;
  final bool? gender;
  final String? studentCode;
  final String? city;
  final String? imageURL;
  final bool lock;

  UserModel({
    required this.userId,
    required this.email,
    required this.fullname,
    this.gender,
    this.studentCode,
    this.city,
    this.imageURL,
    this.lock = false,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      userId: json['userId'] ?? 0,
      email: json['email'] ?? '',
      fullname: json['fullname'] ?? '',
      gender: json['gender'],
      studentCode: json['studentCode'],
      city: json['city'],
      imageURL: json['imageURL'],
      lock: json['lock'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
        'userId': userId,
        'email': email,
        'fullname': fullname,
        'gender': gender,
        'studentCode': studentCode,
        'city': city,
        'imageURL': imageURL,
        'lock': lock,
      };
}
