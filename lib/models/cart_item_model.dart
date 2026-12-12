class CartItemModel {
  final int id;
  final int productId;
  final String name;
  final double? price;
  final int quantity;
  final int? stock;
  final String? imageUrl;

  const CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.price,
    required this.quantity,
    this.stock,
    this.imageUrl,
  });

  factory CartItemModel.fromJson(Map<String, dynamic> json) {
    final rawProduct =
        json['product'] ??
        json['produk'] ??
        json['product_detail'] ??
        json['product_data'];

    final product = rawProduct is Map
        ? Map<String, dynamic>.from(rawProduct)
        : <String, dynamic>{};

    final id = _parseInt(json['cart_item_id'] ?? json['item_id'] ?? json['id']);

    final productId = _parseInt(
      json['product_id'] ??
          json['produk_id'] ??
          product['id'] ??
          product['product_id'],
    );

    final quantity = _parseInt(json['quantity'] ?? json['qty']);

    if (id == null || id <= 0) {
      throw const FormatException('ID item keranjang tidak valid');
    }

    if (productId == null || productId <= 0) {
      throw const FormatException('ID produk tidak valid');
    }

    if (quantity == null || quantity < 1) {
      throw const FormatException('Jumlah produk tidak valid');
    }

    return CartItemModel(
      id: id,
      productId: productId,
      name:
          (product['name'] ??
                  product['nama'] ??
                  json['product_name'] ??
                  json['name'] ??
                  'Produk')
              .toString(),
      price: _parseDouble(
        json['unit_price'] ?? json['price'] ?? product['price'],
      ),
      quantity: quantity,
      stock: _parseInt(product['stock'] ?? json['stock']),
      imageUrl: _parseImage(
        product['image_url'] ??
            product['image'] ??
            product['photo'] ??
            json['image_url'],
      ),
    );
  }

  // Menghitung subtotal satu item.
  double? get subtotal => price == null ? null : price! * quantity;

  // Mengecek apakah jumlah dapat ditambah.
  bool get canIncrease => stock == null || quantity < stock!;

  // Mengecek apakah jumlah dapat dikurangi.
  bool get canDecrease => quantity > 1;

  String get formattedPrice => formatRupiah(price);

  String get formattedSubtotal => formatRupiah(subtotal);

  // Melengkapi informasi dari detail produk.
  CartItemModel copyWith({
    String? name,
    double? price,
    int? quantity,
    int? stock,
    String? imageUrl,
  }) {
    return CartItemModel(
      id: id,
      productId: productId,
      name: name ?? this.name,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      stock: stock ?? this.stock,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  static int? _parseInt(dynamic value) {
    return int.tryParse('${value ?? ''}');
  }

  static double? _parseDouble(dynamic value) {
    final result = double.tryParse('${value ?? ''}');

    if (result == null || !result.isFinite || result < 0) {
      return null;
    }

    return result;
  }

  static String? _parseImage(dynamic value) {
    if (value == null) return null;

    final image = value.toString().trim();

    if (image.isEmpty) return null;

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return image;
    }

    const baseUrl = 'https://mola.forloop.my.id';

    if (image.startsWith('/')) {
      return '$baseUrl$image';
    }

    if (image.startsWith('storage/')) {
      return '$baseUrl/$image';
    }

    return '$baseUrl/storage/$image';
  }

  static String formatRupiah(double? value) {
    if (value == null) {
      return 'Harga tidak tersedia';
    }

    final formatted = value
        .toStringAsFixed(0)
        .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.');

    return 'Rp $formatted';
  }
}
