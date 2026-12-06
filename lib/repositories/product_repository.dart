import '../models/product_model.dart';
import '../services/product_service.dart';

// MODEL HASIL PAGINATION PRODUK
class ProductPage {
  final List<ProductModel> products;
  final int currentPage;
  final int lastPage;

  const ProductPage({
    required this.products,
    required this.currentPage,
    required this.lastPage,
  });

  bool get hasMore => currentPage < lastPage;
}

class ProductRepository {
  // 1. MENGAMBIL DAFTAR PRODUK
  Future<ProductPage> getProducts({
    int page = 1,
    String? search,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  }) async {
    final response = await ProductService.getProducts(
      page: page,
      search: search,
      categoryId: categoryId,
      minPrice: minPrice,
      maxPrice: maxPrice,
    );

    return _parseProductPage(response, requestedPage: page);
  }

  // 2. MENGAMBIL DETAIL PRODUK
  Future<ProductModel> getProductDetail(int productId) async {
    final response = await ProductService.getProductDetail(productId);

    dynamic data = response;

    if (data is Map) {
      data = data['data'] ?? data;
    }

    if (data is Map && data['product'] is Map) {
      data = data['product'];
    }

    if (data is! Map) {
      throw const FormatException('Format detail produk tidak sesuai');
    }

    return ProductModel.fromJson(Map<String, dynamic>.from(data));
  }

  // 3. MENCARI PRODUK
  Future<ProductPage> searchProducts(String keyword) async {
    final response = await ProductService.searchProducts(keyword);

    return _parseProductPage(response);
  }

  // 4. FILTER PRODUK BERDASARKAN KATEGORI
  Future<ProductPage> getProductsByCategory(int categoryId) async {
    final response = await ProductService.getProductsByCategory(categoryId);

    return _parseProductPage(response);
  }

  // 5. MENAMBAHKAN PRODUK
  Future<void> createProduct(ProductModel product) async {
    await ProductService.createProduct(
      categoryId: product.categoryId,
      name: product.name,
      slug: product.slug,
      sku: product.sku,
      description: product.description,
      price: product.price,
      stock: product.stock,
      weight: product.weight,
      isActive: product.isActive,
    );
  }

  // 6. MENGUBAH PRODUK
  Future<void> updateProduct(ProductModel product) async {
    await ProductService.updateProduct(
      productId: product.id,
      data: product.toJson(),
    );
  }

  // 7. MENGHAPUS PRODUK
  Future<void> deleteProduct(int productId) async {
    await ProductService.deleteProduct(productId);
  }

  // MENGUBAH RESPONSE API MENJADI PRODUCT PAGE
  ProductPage _parseProductPage(dynamic response, {int requestedPage = 1}) {
    dynamic data = response;

    final metadata = <String, dynamic>{};

    if (response is Map) {
      metadata.addAll(Map<String, dynamic>.from(response));

      data = response['data'] ?? response['products'] ?? response;
    }

    if (data is Map) {
      metadata.addAll(Map<String, dynamic>.from(data));

      data = data['data'] ?? data['products'];
    }

    final meta = metadata['meta'];

    if (meta is Map) {
      metadata.addAll(Map<String, dynamic>.from(meta));
    }

    final pagination = metadata['pagination'];

    if (pagination is Map) {
      metadata.addAll(Map<String, dynamic>.from(pagination));
    }

    if (data is! List) {
      throw const FormatException('Format daftar produk tidak sesuai');
    }

    final products = data.map<ProductModel>((item) {
      if (item is! Map) {
        throw const FormatException('Data produk tidak valid');
      }

      return ProductModel.fromJson(Map<String, dynamic>.from(item));
    }).toList();

    final currentPage =
        int.tryParse('${metadata['current_page'] ?? requestedPage}') ??
        requestedPage;

    final lastPage =
        int.tryParse('${metadata['last_page'] ?? currentPage}') ?? currentPage;

    return ProductPage(
      products: products,
      currentPage: currentPage,
      lastPage: lastPage,
    );
  }
}
