import 'api_service.dart';

class ProductService {
  // 1. GET ALL PRODUCTS
  static Future<dynamic> getProducts({
    int page = 1,
    String? search,
    int? categoryId,
    double? minPrice,
    double? maxPrice,
  }) async {
    final queryParameters = <String, String>{'page': page.toString()};

    if (search != null && search.trim().isNotEmpty) {
      queryParameters['search'] = search.trim();
    }

    if (categoryId != null) {
      queryParameters['category_id'] = categoryId.toString();
    }

    if (minPrice != null) {
      queryParameters['min_price'] = minPrice.toString();
    }

    if (maxPrice != null) {
      queryParameters['max_price'] = maxPrice.toString();
    }

    final endpoint = Uri(
      path: '/products',
      queryParameters: queryParameters,
    ).toString();

    return await ApiService.get(endpoint);
  }

  // 2. GET PRODUCT DETAIL
  static Future<dynamic> getProductDetail(int productId) async {
    return await ApiService.get('/products/$productId');
  }

  // 3. SEARCH PRODUCTS
  static Future<dynamic> searchProducts(String keyword) async {
    final value = keyword.trim();

    if (value.length < 2) {
      throw Exception('Kata kunci pencarian minimal 2 karakter');
    }

    final endpoint = Uri(
      path: '/products/search',
      queryParameters: {'keyword': value},
    ).toString();

    return await ApiService.get(endpoint);
  }

  // 4. GET PRODUCTS BY CATEGORY
  static Future<dynamic> getProductsByCategory(int categoryId) async {
    return await ApiService.get('/products/category/$categoryId');
  }

  // 5. CREATE PRODUCT
  static Future<dynamic> createProduct({
    required int categoryId,
    required String name,
    required String slug,
    required String sku,
    required String description,
    required double price,
    required int stock,
    required double weight,
    bool isActive = true,
  }) async {
    return await ApiService.post('/products', {
      'category_id': categoryId,
      'name': name,
      'slug': slug,
      'sku': sku,
      'description': description,
      'price': price,
      'stock': stock,
      'weight': weight,
      'is_active': isActive,
    }, withToken: true);
  }

  // 6. UPDATE PRODUCT
  static Future<dynamic> updateProduct({
    required int productId,
    required Map<String, dynamic> data,
  }) async {
    return await ApiService.put('/products/$productId', data, withToken: true);
  }

  // 7. DELETE PRODUCT
  static Future<dynamic> deleteProduct(int productId) async {
    return await ApiService.delete('/products/$productId', withToken: true);
  }
}
