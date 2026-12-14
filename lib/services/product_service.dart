import 'package:image_picker/image_picker.dart';

import 'api_service.dart';

class ProductService {
  // GET ALL PRODUCTS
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

    return ApiService.get(endpoint);
  }

  // GET PRODUCT DETAIL
  static Future<dynamic> getProductDetail(int productId) {
    return ApiService.get('/products/$productId');
  }

  // SEARCH PRODUCT
  static Future<dynamic> searchProducts(String keyword) async {
    final value = keyword.trim();

    if (value.length < 2) {
      throw Exception('Kata kunci pencarian minimal 2 karakter');
    }

    final endpoint = Uri(
      path: '/products/search',
      queryParameters: {'keyword': value},
    ).toString();

    return ApiService.get(endpoint);
  }

  // FILTER CATEGORY
  static Future<dynamic> getProductsByCategory(int categoryId) {
    return ApiService.get('/products/category/$categoryId');
  }

  // CREATE PRODUCT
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
    XFile? image,
  }) async {
    final data = <String, dynamic>{
      'category_id': categoryId,
      'name': name,
      'slug': slug,
      'sku': sku,
      'description': description,
      'price': price,
      'stock': stock,
      'weight': weight,
      'is_active': isActive,
    };

    if (image != null) {
      return ApiService.multipart(
        '/products',
        data: data,
        image: image,
        withToken: true,
      );
    }

    return ApiService.post('/products', data, withToken: true);
  }

  // UPDATE PRODUCT
  static Future<dynamic> updateProduct({
    required int productId,
    required Map<String, dynamic> data,
    XFile? image,
  }) async {
    if (image != null) {
      return ApiService.multipart(
        '/products/$productId',
        data: data,
        image: image,
        withToken: true,
        isUpdate: true,
      );
    }

    return ApiService.put('/products/$productId', data, withToken: true);
  }

  // DELETE PRODUCT
  static Future<dynamic> deleteProduct(int productId) {
    return ApiService.delete('/products/$productId', withToken: true);
  }
}
