import 'package:flutter/foundation.dart';

import '../models/cart_model.dart';
import '../models/cart_item_model.dart';
import '../repositories/cart_repository.dart';

class CartViewModel extends ChangeNotifier {
  final CartRepository _repository;

  CartViewModel({CartRepository? repository})
    : _repository = repository ?? CartRepository();

  CartModel _cart = CartModel.empty();

  bool _isLoading = false;
  bool _isUpdating = false;
  bool _disposed = false;

  String? _errorMessage;
  String? _actionError;

  // GETTERS
  CartModel get cart => _cart;

  List<CartItemModel> get items => _cart.items;

  bool get isLoading => _isLoading;

  bool get isUpdating => _isUpdating;

  bool get isBusy => _isLoading || _isUpdating;

  String? get errorMessage => _errorMessage;

  String? get actionError => _actionError;

  int get itemCount => _cart.itemCount;

  int get totalQuantity => _cart.totalQuantity;

  double? get totalPrice => _cart.totalPrice;

  String get formattedTotalPrice => _cart.formattedTotalPrice;

  bool get isEmpty => _cart.isEmpty;

  // 1. MENGAMBIL DATA KERANJANG
  Future<void> fetchCart() async {
    if (_disposed || isBusy) return;

    _isLoading = true;
    _errorMessage = null;
    _actionError = null;

    _notify();

    try {
      final result = await _repository.getCart();

      if (_disposed) return;

      _cart = result;
    } catch (e) {
      _errorMessage = _cleanError(e);
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  // 2. MENAMBAHKAN PRODUK
  Future<bool> addToCart({
    required int productId,
    int quantity = 1,
    int? stock,
  }) async {
    if (_disposed || isBusy) return false;

    if (productId <= 0 || quantity < 1) {
      return _fail('Data produk tidak valid');
    }

    final existingQuantity = items
        .where((item) => item.productId == productId)
        .fold<int>(0, (total, item) => total + item.quantity);

    if (stock != null && existingQuantity + quantity > stock) {
      return _fail('Jumlah produk melebihi stok');
    }

    return _runAction(() {
      return _repository.addToCart(productId: productId, quantity: quantity);
    });
  }

  // 3. MENGUBAH JUMLAH PRODUK
  Future<bool> updateQuantity(CartItemModel item, int newQuantity) async {
    if (_disposed || isBusy) return false;

    if (newQuantity < 1) {
      return _fail('Jumlah produk minimal 1');
    }

    if (item.stock != null && newQuantity > item.stock!) {
      return _fail('Jumlah produk melebihi stok');
    }

    if (newQuantity == item.quantity) {
      return true;
    }

    return _runAction(() {
      return _repository.updateQuantity(
        cartItemId: item.id,
        quantity: newQuantity,
      );
    });
  }

  // Menambah quantity sebanyak 1.
  Future<bool> increaseQuantity(CartItemModel item) async {
    return updateQuantity(item, item.quantity + 1);
  }

  // Mengurangi quantity sebanyak 1.
  Future<bool> decreaseQuantity(CartItemModel item) async {
    return updateQuantity(item, item.quantity - 1);
  }

  // 4. MENGHAPUS SATU ITEM
  Future<bool> removeItem(int cartItemId) async {
    if (_disposed || isBusy) return false;

    return _runAction(() {
      return _repository.removeItem(cartItemId);
    });
  }

  // 5. MENGOSONGKAN KERANJANG
  Future<bool> clearCart() async {
    if (_disposed || isBusy) return false;

    if (_cart.isEmpty) return true;

    return _runAction(() {
      return _repository.clearCart();
    });
  }

  // Menjalankan operasi perubahan data.
  Future<bool> _runAction(Future<void> Function() action) async {
    if (_disposed || isBusy) return false;

    _isUpdating = true;
    _actionError = null;

    _notify();

    try {
      await action();

      if (_disposed) return false;

      // Mengambil data terbaru setelah perubahan.
      try {
        final result = await _repository.getCart();

        if (_disposed) return false;

        _cart = result;
        _errorMessage = null;
      } catch (e) {
        _errorMessage =
            'Perubahan berhasil, tetapi keranjang '
            'gagal diperbarui: ${_cleanError(e)}';
      }

      return true;
    } catch (e) {
      _actionError = _cleanError(e);

      return false;
    } finally {
      _isUpdating = false;
      _notify();
    }
  }

  // Menyimpan pesan validasi.
  bool _fail(String message) {
    _actionError = message;
    _notify();

    return false;
  }

  // Membersihkan pesan exception.
  String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '')
        .replaceFirst('Invalid argument(s): ', '');
  }

  // Memberi tahu UI bahwa state berubah.
  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
