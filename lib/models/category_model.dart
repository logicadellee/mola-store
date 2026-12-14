class CategoryModel {
  final int id;
  final String name;
  final String slug;
  final String description;
  final bool isActive;
  final String? imageUrl;

  const CategoryModel({
    required this.id,
    required this.name,
    required this.slug,
    required this.description,
    required this.isActive,
    this.imageUrl,
  });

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
      imageUrl: _parseImage(json['image_url'] ?? json['image']),
    );
  }

  static bool _parseBool(dynamic value) {
    if (value == null) return true;

    return value == true ||
        value == 1 ||
        value.toString().toLowerCase() == 'true' ||
        value.toString() == '1';
  }

  static String? _parseImage(dynamic value) {
    if (value is! String || value.trim().isEmpty) {
      return null;
    }

    final image = value.trim();

    if (image.startsWith('https://') || image.startsWith('http://')) {
      return image;
    }

    if (image.startsWith('/')) {
      return 'https://mola.forloop.my.id$image';
    }

    if (image.startsWith('storage/')) {
      return 'https://mola.forloop.my.id/$image';
    }

    return 'https://mola.forloop.my.id/storage/$image';
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'slug': slug,
      'description': description,
      'is_active': isActive,
    };
  }
}
