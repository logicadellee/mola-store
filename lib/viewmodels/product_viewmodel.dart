import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../repositories/product_repository.dart';
import '../repositories/category_repository.dart';
import '../services/api_service.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _repository;
  final CategoryRepository _categoryRepository;
  ProductViewModel({
    ProductRepository? repository,
    CategoryRepository? categoryRepository,
  }) : _repository = repository ?? ProductRepository(),
       _categoryRepository = categoryRepository ?? CategoryRepository();
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];
  List<ProductModel> get products => List.unmodifiable(_products);
  List<CategoryModel> get categories => List.unmodifiable(_categories);
  bool isLoading = false,
      isLoadingMore = false,
      isLoadingCategories = false,
      hasMore = false,
      isSaving = false,
      isAdmin = false,
      isLoadingRole = false;
  String? errorMessage, categoryError, loadMoreError, actionError, roleError;
  String keyword = '';
  int? selectedCategoryId;
  double? minPrice, maxPrice;
  int _page = 1, _requestId = 0, _categoryRequestId = 0, _roleRequestId = 0;
  bool _disposed = false;
  bool get hasFilter =>
      keyword.isNotEmpty ||
      selectedCategoryId != null ||
      minPrice != null ||
      maxPrice != null;
  bool get _searchOnly =>
      keyword.isNotEmpty &&
      selectedCategoryId == null &&
      minPrice == null &&
      maxPrice == null;
  bool get _categoryOnly =>
      keyword.isEmpty &&
      selectedCategoryId != null &&
      minPrice == null &&
      maxPrice == null;
  bool get _supportsPagination => !_searchOnly && !_categoryOnly;
  Future<void> initialize() async {
    await Future.wait([fetchProducts(), fetchCategories(), fetchRole()]);
  }

  Future<void> refresh() => initialize();
  Future<void> fetchRole() async {
    if (_disposed) return;
    final request = ++_roleRequestId;
    isAdmin = false;
    isLoadingRole = true;
    roleError = null;
    _notify();
    try {
      final response = await ApiService.get('/profile', withToken: true);
      final role = response['data']['user']['role'];
      if (_disposed || request != _roleRequestId) return;
      isAdmin = role?.toString().trim().toLowerCase() == 'admin';
      if (role == null) roleError = 'Role pengguna tidak ditemukan';
    } catch (e) {
      if (!_disposed && request == _roleRequestId) roleError = _cleanError(e);
    } finally {
      if (!_disposed && request == _roleRequestId) {
        isLoadingRole = false;
        _notify();
      }
    }
  }

  Future<void> fetchCategories() async {
    if (_disposed) return;
    final request = ++_categoryRequestId;
    isLoadingCategories = true;
    categoryError = null;
    _notify();
    try {
      final result = await _categoryRepository.getCategories();
      if (!_disposed && request == _categoryRequestId) {
        _categories = result.where((c) => c.isActive).toList();
      }
    } catch (e) {
      if (!_disposed && request == _categoryRequestId) {
        categoryError = _cleanError(e);
      }
    } finally {
      if (!_disposed && request == _categoryRequestId) {
        isLoadingCategories = false;
        _notify();
      }
    }
  }

  Future<ProductPage> _requestProducts(int page) {
    if (_searchOnly) return _repository.searchProducts(keyword);
    if (_categoryOnly) {
      return _repository.getProductsByCategory(selectedCategoryId!);
    }
    return _repository.getProducts(
      page: page,
      search: keyword,
      categoryId: selectedCategoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );
  }

  Future<void> fetchProducts() async {
    if (_disposed) return;
    final request = ++_requestId;
    isLoading = true;
    isLoadingMore = false;
    hasMore = false;
    errorMessage = null;
    loadMoreError = null;
    _products = [];
    _page = 1;
    _notify();
    try {
      if (keyword.length == 1) throw Exception('Kata kunci minimal 2 karakter');
      final result = await _requestProducts(1);
      if (_disposed || request != _requestId) return;
      _products = result.products;
      _page = result.currentPage;
      hasMore = _supportsPagination && result.hasMore;
    } catch (e) {
      if (!_disposed && request == _requestId) errorMessage = _cleanError(e);
    } finally {
      if (!_disposed && request == _requestId) {
        isLoading = false;
        _notify();
      }
    }
  }

  Future<void> searchProducts(String value) async {
    keyword = value.trim();
    await fetchProducts();
  }

  Future<void> selectCategory(int? id) async {
    selectedCategoryId = id;
    if (keyword.length == 1) keyword = '';
    await fetchProducts();
  }

  Future<void> setPriceFilter({double? minPrice, double? maxPrice}) async {
    if ((minPrice != null && (!minPrice.isFinite || minPrice < 0)) ||
        (maxPrice != null && (!maxPrice.isFinite || maxPrice < 0)) ||
        (minPrice != null && maxPrice != null && minPrice > maxPrice)) {
      throw Exception('Rentang harga tidak valid');
    }
    this.minPrice = minPrice;
    this.maxPrice = maxPrice;
    if (keyword.length == 1) keyword = '';
    await fetchProducts();
  }

  Future<void> resetFilters() async {
    keyword = '';
    selectedCategoryId = null;
    minPrice = null;
    maxPrice = null;
    await fetchProducts();
  }

  Future<void> loadMore() async {
    if (_disposed || isLoading || isLoadingMore || !hasMore) return;
    final request = _requestId;
    isLoadingMore = true;
    loadMoreError = null;
    _notify();
    try {
      final result = await _requestProducts(_page + 1);
      if (_disposed || request != _requestId) return;
      final ids = _products.map((p) => p.id).toSet();
      final added = result.products.where((p) => ids.add(p.id)).toList();
      _products = [..._products, ...added];
      _page = result.currentPage;
      hasMore = result.hasMore && added.isNotEmpty;
    } catch (e) {
      if (!_disposed && request == _requestId) loadMoreError = _cleanError(e);
    } finally {
      if (!_disposed && request == _requestId) {
        isLoadingMore = false;
        _notify();
      }
    }
  }

  Future<bool> createProduct(ProductModel product) =>
      _runAction(() => _repository.createProduct(product));
  Future<bool> updateProduct(ProductModel product) =>
      _runAction(() => _repository.updateProduct(product));
  Future<bool> deleteProduct(int id) =>
      _runAction(() => _repository.deleteProduct(id));
  Future<bool> _runAction(Future<void> Function() action) async {
    if (_disposed || isSaving) return false;
    if (!isAdmin) {
      actionError = 'Akses khusus admin';
      _notify();
      return false;
    }
    isSaving = true;
    actionError = null;
    _notify();
    try {
      await action();
      if (_disposed) return false;
      await fetchProducts();
      return !_disposed;
    } catch (e) {
      if (!_disposed) actionError = _cleanError(e);
      return false;
    } finally {
      isSaving = false;
      _notify();
    }
  }

  String _cleanError(Object e) => e
      .toString()
      .replaceFirst('Exception: ', '')
      .replaceFirst('FormatException: ', '');
  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
