
import 'api_service.dart';

class CartService {
  // Mengambil isi keranjang
  static Future<dynamic> getCart() async {
    return await ApiService.get(
      '/cart',
      withToken: true,
    );
  }

  // Menambahkan produk ke keranjang
  static Future<dynamic> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    return await ApiService.post(
      '/cart/items',
      {
        'product_id': productId,
        'quantity': quantity,
      },
      withToken: true,
    );
  }

  // Mengubah jumlah produk
  static Future<dynamic> updateCart({
    required int cartItemId,
    required int quantity,
  }) async {
    return await ApiService.put(
      '/cart/items/$cartItemId',
      {
        'quantity': quantity,
      },
      withToken: true,
    );
  }

  // Menghapus satu produk dari keranjang
  static Future<dynamic> removeFromCart(int cartItemId) async {
    return await ApiService.delete(
      '/cart/items/$cartItemId',
      withToken: true,
    );
  }

  // Mengosongkan seluruh keranjang
  static Future<dynamic> clearCart() async {
    return await ApiService.delete(
      '/cart',
      withToken: true,
    );
  }
}
