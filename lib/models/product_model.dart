class ProductModel {
  final int id;
  final int categoryId;
  final String categoryName;
  final String name;
  final String slug;
  final String sku;
  final String description;
  final double price;
  final int stock;
  final double weight;
  final String? imageUrl;
  final bool isActive;

  const ProductModel({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.name,
    required this.slug,
    required this.sku,
    required this.description,
    required this.price,
    required this.stock,
    required this.weight,
    this.imageUrl,
    required this.isActive,
  });

  // MENGUBAH JSON API MENJADI OBJECT PRODUCT
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    final category = json['category'];

    final id = int.tryParse('${json['id'] ?? json['product_id'] ?? ''}');

    if (id == null || id <= 0) {
      throw const FormatException('ID produk tidak valid');
    }

    return ProductModel(
      id: id,
      categoryId:
          int.tryParse(
            '${json['category_id'] ?? (category is Map ? category['id'] : null) ?? 0}',
          ) ??
          0,
      categoryName: category is Map
          ? category['name']?.toString() ?? ''
          : category?.toString() ?? '',
      name: json['name']?.toString() ?? 'Nama Produk',
      slug: json['slug']?.toString() ?? '',
      sku: json['sku']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: double.tryParse('${json['price'] ?? 0}') ?? 0,
      stock: int.tryParse('${json['stock'] ?? 0}') ?? 0,
      weight: double.tryParse('${json['weight'] ?? 0}') ?? 0,
      imageUrl: _parseImage(
        json['image_url'] ?? json['image'] ?? json['photo'],
      ),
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

  // KONVERSI URL GAMBAR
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

  // MENGUBAH OBJECT MENJADI JSON UNTUK CRUD
  Map<String, dynamic> toJson() {
    return {
      'category_id': categoryId,
      'name': name,
      'slug': slug,
      'sku': sku,
      'description': description,
      'price': price,
      'stock': stock,
      'weight': weight,
      'is_active': isActive,
    };
  }

  // STATUS KETERSEDIAAN PRODUK
  bool get isAvailable => isActive && stock > 0;

  // FORMAT HARGA RUPIAH
  String get formattedPrice {
    return 'Rp ${price.toStringAsFixed(0).replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }
}
