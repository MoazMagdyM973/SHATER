class SchoolModel {
  final String name;
  final String type;
  final int rating;

  SchoolModel({required this.name, required this.type, required this.rating});

  // دالة لتحويل بيانات Firebase لكود فلاتر
  factory SchoolModel.fromMap(Map<String, dynamic> map) {
    return SchoolModel(
      name: map['name'] ?? '',
      type: map['type'] ?? '',
      rating: map['rating'] ?? 0,
    );
  }
}