import 'package:flutter/foundation.dart';

import '../models/product_model.dart';
import '../models/category_model.dart';
import '../repositories/product_repository.dart';
import '../repositories/category_repository.dart';

class ProductViewModel extends ChangeNotifier {
  final ProductRepository _productRepository;
  final CategoryRepository _categoryRepository;

  ProductViewModel({
    ProductRepository? productRepository,
    CategoryRepository? categoryRepository,
  }) : _productRepository = productRepository ?? ProductRepository(),
       _categoryRepository = categoryRepository ?? CategoryRepository();

  // DATA
  List<ProductModel> _products = [];
  List<CategoryModel> _categories = [];

  // STATE
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _isLoadingCategories = false;
  bool _hasMore = false;
  bool _disposed = false;

  // ERROR
  String? _errorMessage;
  String? _categoryError;
  String? _loadMoreError;

  // FILTER
  String _keyword = '';
  int? _selectedCategoryId;
  double? _minPrice;
  double? _maxPrice;

  // PAGINATION
  int _currentPage = 1;

  // MENCEGAH RESPONSE LAMA MENIMPA RESPONSE BARU
  int _requestId = 0;
  int _categoryRequestId = 0;

  // GETTER
  List<ProductModel> get products => List.unmodifiable(_products);

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get isLoadingCategories => _isLoadingCategories;
  bool get hasMore => _hasMore;

  String? get errorMessage => _errorMessage;
  String? get categoryError => _categoryError;
  String? get loadMoreError => _loadMoreError;

  String get keyword => _keyword;

  int? get selectedCategoryId => _selectedCategoryId;

  double? get minPrice => _minPrice;
  double? get maxPrice => _maxPrice;

  int get currentPage => _currentPage;

  bool get hasFilter =>
      _keyword.isNotEmpty ||
      _selectedCategoryId != null ||
      _minPrice != null ||
      _maxPrice != null;

  // INISIALISASI HALAMAN
  Future<void> initialize() async {
    await Future.wait([fetchProducts(), fetchCategories()]);
  }

  // MENGAMBIL DAFTAR KATEGORI
  Future<void> fetchCategories() async {
    final requestId = ++_categoryRequestId;

    _isLoadingCategories = true;
    _categoryError = null;

    _notify();

    try {
      final result = await _categoryRepository.getCategories();

      if (_disposed || requestId != _categoryRequestId) {
        return;
      }

      _categories = result.where((category) => category.isActive).toList();
    } catch (e) {
      if (!_disposed && requestId == _categoryRequestId) {
        _categoryError = _cleanError(e);
      }
    } finally {
      if (!_disposed && requestId == _categoryRequestId) {
        _isLoadingCategories = false;
        _notify();
      }
    }
  }

  // MENGAMBIL DAFTAR PRODUK
  Future<void> fetchProducts() async {
    final requestId = ++_requestId;

    _isLoading = true;
    _isLoadingMore = false;
    _errorMessage = null;
    _loadMoreError = null;
    _currentPage = 1;
    _hasMore = false;
    _products = [];

    _notify();

    try {
      final result = await _requestProducts(page: 1);

      if (_disposed || requestId != _requestId) {
        return;
      }

      _products = result.products;
      _currentPage = result.currentPage;

      _hasMore = _supportsPagination && result.hasMore;
    } catch (e) {
      if (!_disposed && requestId == _requestId) {
        _errorMessage = _cleanError(e);
      }
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoading = false;
        _notify();
      }
    }
  }

  // MENENTUKAN ENDPOINT YANG DIGUNAKAN
  Future<ProductPage> _requestProducts({required int page}) async {
    final hasPriceFilter = _minPrice != null || _maxPrice != null;

    // ENDPOINT KHUSUS PENCARIAN
    if (_keyword.isNotEmpty && _selectedCategoryId == null && !hasPriceFilter) {
      return await _productRepository.searchProducts(_keyword);
    }

    // ENDPOINT KHUSUS KATEGORI
    if (_selectedCategoryId != null && _keyword.isEmpty && !hasPriceFilter) {
      return await _productRepository.getProductsByCategory(
        _selectedCategoryId!,
      );
    }

    // DAFTAR PRODUK DAN KOMBINASI FILTER
    return await _productRepository.getProducts(
      page: page,
      search: _keyword.isEmpty ? null : _keyword,
      categoryId: _selectedCategoryId,
      minPrice: _minPrice,
      maxPrice: _maxPrice,
    );
  }

  // PAGINATION UNTUK ENDPOINT DAFTAR PRODUK
  bool get _supportsPagination {
    final hasPriceFilter = _minPrice != null || _maxPrice != null;

    final searchOnly =
        _keyword.isNotEmpty && _selectedCategoryId == null && !hasPriceFilter;

    final categoryOnly =
        _selectedCategoryId != null && _keyword.isEmpty && !hasPriceFilter;

    return !searchOnly && !categoryOnly;
  }

  // PENCARIAN PRODUK
  Future<void> searchProducts(String value) async {
    final search = value.trim();

    if (search.isNotEmpty && search.length < 2) {
      ++_requestId;

      _keyword = search;
      _products = [];
      _isLoading = false;
      _isLoadingMore = false;
      _hasMore = false;
      _errorMessage = 'Kata kunci minimal 2 karakter';

      _notify();
      return;
    }

    _keyword = search;

    await fetchProducts();
  }

  // FILTER BERDASARKAN KATEGORI
  Future<void> selectCategory(int? categoryId) async {
    _selectedCategoryId = categoryId;

    // HINDARI KOMBINASI DENGAN KEYWORD TIDAK VALID
    if (_keyword.length == 1) {
      _keyword = '';
    }

    await fetchProducts();
  }

  // FILTER HARGA
  Future<void> setPriceFilter({double? minPrice, double? maxPrice}) async {
    if ((minPrice != null && (!minPrice.isFinite || minPrice < 0)) ||
        (maxPrice != null && (!maxPrice.isFinite || maxPrice < 0))) {
      throw const FormatException('Harga harus berupa angka positif atau nol');
    }

    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      throw const FormatException(
        'Harga minimum tidak boleh melebihi maksimum',
      );
    }

    _minPrice = minPrice;
    _maxPrice = maxPrice;

    if (_keyword.length == 1) {
      _keyword = '';
    }

    await fetchProducts();
  }

  // RESET SELURUH FILTER
  Future<void> resetFilters() async {
    _keyword = '';
    _selectedCategoryId = null;
    _minPrice = null;
    _maxPrice = null;

    await fetchProducts();
  }

  // MEMUAT HALAMAN PRODUK BERIKUTNYA
  Future<void> loadMore() async {
    if (_isLoading || _isLoadingMore || !_hasMore) {
      return;
    }

    final requestId = _requestId;
    final nextPage = _currentPage + 1;

    _isLoadingMore = true;
    _loadMoreError = null;

    _notify();

    try {
      final result = await _requestProducts(page: nextPage);

      if (_disposed || requestId != _requestId) {
        return;
      }

      final existingIds = _products.map((product) => product.id).toSet();

      final newProducts = result.products
          .where((product) => existingIds.add(product.id))
          .toList();

      _products = [..._products, ...newProducts];

      _currentPage = result.currentPage;

      _hasMore = result.hasMore && newProducts.isNotEmpty;
    } catch (e) {
      if (!_disposed && requestId == _requestId) {
        _loadMoreError = _cleanError(e);
      }
    } finally {
      if (!_disposed && requestId == _requestId) {
        _isLoadingMore = false;
        _notify();
      }
    }
  }

  // REFRESH PRODUK DAN KATEGORI
  Future<void> refresh() async {
    await initialize();
  }

  // MERAPIKAN PESAN ERROR
  String _cleanError(Object error) {
    return error
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '');
  }

  // MENCEGAH NOTIFY SETELAH VIEWMODEL DITUTUP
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
