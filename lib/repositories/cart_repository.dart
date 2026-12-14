import '../models/cart_model.dart';
import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import '../services/product_service.dart';

class CartRepository {
  Future<CartModel> getCart() async {
    final response = await CartService.getCart();

    final cart = CartModel.fromJson(response);

    if (cart.isEmpty) {
      return cart;
    }

    final items = await Future.wait(cart.items.map(_completeProductData));

    return CartModel(items: items);
  }

  Future<CartItemModel> _completeProductData(CartItemModel item) async {
    if (item.price != null &&
        item.stock != null &&
        item.name != 'Produk' &&
        item.imageUrl != null) {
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

      final imageUrl =
          CartItemModel.normalizeImageUrl(product['image_url']) ??
          CartItemModel.normalizeImageUrl(product['image']) ??
          CartItemModel.normalizeImageUrl(product['photo']);

      return item.copyWith(
        name: product['name']?.toString(),
        price: item.price ?? price,
        stock: item.stock ?? stock,
        imageUrl: imageUrl ?? item.imageUrl,
      );
    } catch (_) {
      return item;
    }
  }

  Future<void> addToCart({required int productId, int quantity = 1}) async {
    await CartService.addToCart(productId: productId, quantity: quantity);
  }

  Future<void> updateQuantity({
    required int cartItemId,
    required int quantity,
  }) async {
    await CartService.updateCart(cartItemId: cartItemId, quantity: quantity);
  }

  Future<void> removeItem(int cartItemId) async {
    await CartService.removeFromCart(cartItemId);
  }

  Future<void> clearCart() async {
    await CartService.clearCart();
  }
}
