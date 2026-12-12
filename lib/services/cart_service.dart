import 'api_service.dart';

class CartService {
  // GET CART
  static Future<dynamic> getCart() async {
    return ApiService.get('/cart', withToken: true);
  }

  // ADD TO CART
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

    return ApiService.post('/cart/items', {
      'product_id': productId,
      'quantity': quantity,
    }, withToken: true);
  }

  // UPDATE CART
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

    return ApiService.put('/cart/items/$cartItemId', {
      'quantity': quantity,
    }, withToken: true);
  }

  // REMOVE FROM CART
  static Future<dynamic> removeFromCart(int cartItemId) async {
    if (cartItemId <= 0) {
      throw ArgumentError('ID item keranjang tidak valid');
    }

    return ApiService.delete('/cart/items/$cartItemId', withToken: true);
  }

  // CLEAR CART
  static Future<dynamic> clearCart() async {
    return ApiService.delete('/cart', withToken: true);
  }
}
