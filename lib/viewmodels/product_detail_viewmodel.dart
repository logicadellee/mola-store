import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../repositories/product_repository.dart';

class ProductDetailViewModel extends ChangeNotifier {
  final ProductRepository _repository;
  ProductDetailViewModel({ProductRepository? repository})
    : _repository = repository ?? ProductRepository();
  ProductModel? product;
  bool isLoading = false, _disposed = false;
  String? errorMessage;
  int _request = 0;
  Future<void> fetchProductDetail(int id) async {
    if (_disposed) return;
    final request = ++_request;
    isLoading = true;
    product = null;
    errorMessage = null;
    notifyListeners();
    try {
      if (id <= 0) throw Exception('ID produk tidak valid');
      final result = await _repository.getProductDetail(id);
      if (!_disposed && request == _request) product = result;
    } catch (e) {
      if (!_disposed && request == _request) {
        errorMessage = e.toString().replaceFirst('Exception: ', '');
      }
    } finally {
      if (!_disposed && request == _request) {
        isLoading = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
