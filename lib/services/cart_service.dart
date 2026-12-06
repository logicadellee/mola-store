import 'api_service.dart';

class CartService {
  // 1. GET CART
  // Mengambil seluruh isi keranjang pengguna.
  static Future<dynamic> getCart() async {
    return await ApiService.get('/cart', withToken: true);
  }

  // 2. ADD TO CART
  // Menambahkan produk ke keranjang.
  static Future<dynamic> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    if (productId <= 0) {
      throw ArgumentError('ID produk tidak valid');
    }

    if (quantity < 1) {
      throw ArgumentError('Jumlah produk minimal 1');
    }

    return await ApiService.post('/cart/items', {
      'product_id': productId,
      'quantity': quantity,
    }, withToken: true);
  }

  // 3. UPDATE CART
  // Mengubah jumlah produk dalam keranjang.
  static Future<dynamic> updateCart({
    required int cartItemId,
    required int quantity,
  }) async {
    if (cartItemId <= 0) {
      throw ArgumentError('ID item keranjang tidak valid');
    }

    if (quantity < 1) {
      throw ArgumentError('Jumlah produk minimal 1');
    }

    return await ApiService.put('/cart/items/$cartItemId', {
      'quantity': quantity,
    }, withToken: true);
  }

  // 4. REMOVE FROM CART
  // Menghapus satu item dari keranjang.
  static Future<dynamic> removeFromCart(int cartItemId) async {
    if (cartItemId <= 0) {
      throw ArgumentError('ID item keranjang tidak valid');
    }

    return await ApiService.delete('/cart/items/$cartItemId', withToken: true);
  }

  // 5. CLEAR CART
  // Menghapus seluruh isi keranjang.
  static Future<dynamic> clearCart() async {
    return await ApiService.delete('/cart', withToken: true);
  }
}
