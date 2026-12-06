import '../models/cart_model.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';

class CartRepository {
  // Mengambil seluruh isi keranjang.
  Future<CartModel> getCart() async {
    final response = await CartService.getCart();

    final cart = CartModel.fromJson(response);

    if (cart.isEmpty) {
      return cart;
    }

    final items = await Future.wait(cart.items.map(_completeProductData));

    return CartModel(items: items);
  }

  // Melengkapi informasi produk jika diperlukan.
  Future<CartItemModel> _completeProductData(CartItemModel item) async {
    if (item.price != null && item.stock != null && item.name != 'Produk') {
      return item;
    }

    try {
      final response = await ProductService.getProductDetail(item.productId);

      dynamic data = response;

      if (data is Map) {
        data = data['data'] ?? data;
      }

      if (data is Map) {
        data = data['product'] ?? data;
      }

      if (data is! Map) {
        return item;
      }

      final product = Map<String, dynamic>.from(data);

      final rawPrice = double.tryParse('${product['price'] ?? ''}');

      final price = rawPrice != null && rawPrice.isFinite && rawPrice >= 0
          ? rawPrice
          : null;

      final stock = int.tryParse('${product['stock'] ?? ''}');

      return item.copyWith(
        name: product['name']?.toString(),
        price: item.price ?? price,
        stock: item.stock ?? stock,
      );
    } catch (_) {
      // Data keranjang tetap dapat ditampilkan
      // jika detail produk gagal dimuat.
      return item;
    }
  }

  // Menambahkan produk.
  Future<void> addToCart({required int productId, int quantity = 1}) async {
    await CartService.addToCart(productId: productId, quantity: quantity);
  }

  // Mengubah jumlah produk.
  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    await CartService.updateCart(cartItemId: cartItemId, quantity: quantity);
  }

  // Menghapus satu item.
  Future<void> removeItem(int cartItemId) async {
    await CartService.removeFromCart(cartItemId);
  }

  // Mengosongkan keranjang.
  Future<void> clearCart() async {
    await CartService.clearCart();
  }
}
