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
  bool _needsRefresh = false;

  String? _errorMessage;
  String? _actionError;

  CartModel get cart => _cart;

  List<CartItemModel> get items => _cart.items;

  bool get isLoading => _isLoading;
  bool get isUpdating => _isUpdating;

  bool get isBusy => _isLoading || _isUpdating;

  bool get needsRefresh => _needsRefresh;

  String? get errorMessage => _errorMessage;
  String? get actionError => _actionError;

  int get itemCount => _cart.itemCount;
  int get totalQuantity => _cart.totalQuantity;

  double? get totalPrice => _cart.totalPrice;

  String get formattedTotalPrice => _cart.formattedTotalPrice;

  bool get isEmpty => _cart.isEmpty;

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
      _needsRefresh = false;
    } catch (e) {
      if (_disposed) return;

      _errorMessage = _cleanError(e);
      _needsRefresh = true;
    } finally {
      _isLoading = false;
      _notify();
    }
  }

  bool _canPerformAction() {
    if (_disposed || isBusy) return false;

    if (_needsRefresh) {
      return _fail('Refresh keranjang terlebih dahulu.');
    }

    return true;
  }

  Future<bool> addToCart({
    required int productId,
    int quantity = 1,
    int? stock,
  }) async {
    if (!_canPerformAction()) return false;

    if (productId <= 0 || quantity < 1) {
      return _fail('Data produk tidak valid');
    }

    final existingQuantity = items
        .where((item) => item.productId == productId)
        .fold<int>(0, (total, item) => total + item.quantity);

    if (stock != null && existingQuantity + quantity > stock) {
      return _fail('Jumlah produk melebihi stok');
    }

    return _runAction(
      () => _repository.addToCart(productId: productId, quantity: quantity),
    );
  }

  Future<bool> updateQuantity(CartItemModel item, int newQuantity) async {
    if (!_canPerformAction()) return false;

    if (newQuantity < 1) {
      return _fail('Jumlah produk minimal 1');
    }

    if (item.stock != null && newQuantity > item.stock!) {
      return _fail('Jumlah produk melebihi stok');
    }

    if (newQuantity == item.quantity) {
      return true;
    }

    return _runAction(
      () => _repository.updateQuantity(
        cartItemId: item.id,
        quantity: newQuantity,
      ),
    );
  }

  Future<bool> increaseQuantity(CartItemModel item) async {
    return updateQuantity(item, item.quantity + 1);
  }

  Future<bool> decreaseQuantity(CartItemModel item) async {
    return updateQuantity(item, item.quantity - 1);
  }

  Future<bool> removeItem(int cartItemId) async {
    if (!_canPerformAction()) return false;

    if (cartItemId <= 0) {
      return _fail('ID item keranjang tidak valid');
    }

    return _runAction(() => _repository.removeItem(cartItemId));
  }

  Future<bool> clearCart() async {
    if (!_canPerformAction()) return false;

    if (_cart.isEmpty) return true;

    return _runAction(() => _repository.clearCart());
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    if (!_canPerformAction()) return false;

    _isUpdating = true;
    _actionError = null;
    _errorMessage = null;

    _notify();

    try {
      await action();

      if (_disposed) return false;

      try {
        final result = await _repository.getCart();

        if (_disposed) return false;

        _cart = result;
        _needsRefresh = false;
      } catch (e) {
        if (_disposed) return false;

        _needsRefresh = true;

        _errorMessage =
            'Perubahan berhasil, tetapi data terbaru '
            'gagal dimuat. Silakan refresh keranjang. '
            '${_cleanError(e)}';
      }

      return true;
    } catch (e) {
      if (_disposed) return false;

      _actionError = _cleanError(e);

      return false;
    } finally {
      _isUpdating = false;
      _notify();
    }
  }

  bool _fail(String message) {
    _actionError = message;
    _notify();

    return false;
  }

  String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '')
        .replaceFirst('Invalid argument(s): ', '');
  }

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
