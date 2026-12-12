import 'cart_item_model.dart';

class CartModel {
  final List<CartItemModel> items;

  CartModel({required List<CartItemModel> items})
    : items = List.unmodifiable(items);

  factory CartModel.empty() {
    return CartModel(items: []);
  }

  factory CartModel.fromJson(dynamic json) {
    dynamic data = json;

    // Membuka struktur respons API.
    for (int i = 0; i < 5; i++) {
      if (data is List) {
        break;
      }

      if (data is! Map) {
        break;
      }

      final next =
          data['data'] ??
          data['cart'] ??
          data['items'] ??
          data['cart_items'] ??
          data['products'];

      if (next == null) {
        break;
      }

      data = next;
    }

    if (data is! List) {
      throw const FormatException('Format data keranjang tidak sesuai');
    }

    final items = data.map<CartItemModel>((item) {
      if (item is! Map) {
        throw const FormatException('Format item keranjang tidak sesuai');
      }

      return CartItemModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    return CartModel(items: items);
  }

  // Jumlah jenis produk.
  int get itemCount => items.length;

  // Jumlah seluruh barang.
  int get totalQuantity {
    return items.fold<int>(0, (total, item) => total + item.quantity);
  }

  // Mengecek kelengkapan harga.
  bool get hasCompletePrices {
    return items.every((item) => item.price != null);
  }

  // Menghitung total seluruh subtotal.
  double? get totalPrice {
    if (!hasCompletePrices) {
      return null;
    }

    return items.fold<double>(0.0, (total, item) => total + item.subtotal!);
  }

  String get formattedTotalPrice {
    if (totalPrice == null) {
      return 'Total belum tersedia';
    }

    return CartItemModel.formatRupiah(totalPrice);
  }

  bool get isEmpty => items.isEmpty;

  bool get isNotEmpty => items.isNotEmpty;
}
