class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String description;
  final bool isActive;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.isActive,
  });

  // MENGUBAH JSON API MENJADI OBJECT CATEGORY
  factory CategoryModel.fromJson(Map<String, dynamic> json) {
    final id = int.tryParse('${json['id'] ?? json['category_id'] ?? ''}');

    if (id == null || id <= 0) {
      throw const FormatException('ID kategori tidak valid');
    }

    return CategoryModel(
      id: id,
      name: json['name']?.toString() ?? 'Kategori',
      slug: json['slug']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      isActive: _parseBool(json['is_active']),
    );
  }

  // KONVERSI STATUS AKTIF
  static bool _parseBool(dynamic value) {
    if (value == null) return true;

    return value == true ||
        value == 1 ||
        value.toString().toLowerCase() == 'true' ||
        value.toString() == '1';
  }

  // MENGUBAH OBJECT CATEGORY MENJADI JSON
  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'is_active': isActive,
    };
  }
}
