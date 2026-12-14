import 'package:image_picker/image_picker.dart';

import 'api_service.dart';

class CategoryService {
  // GET ALL CATEGORIES
  static Future<dynamic> getCategories({int page = 1}) {
    final endpoint = Uri(
      path: '/categories',
      queryParameters: {'page': page.toString()},
    ).toString();

    return ApiService.get(endpoint);
  }

  // GET CATEGORY DETAIL
  static Future<dynamic> getCategoryDetail(int categoryId) {
    return ApiService.get('/categories/$categoryId');
  }

  // CREATE CATEGORY
  static Future<dynamic> createCategory(
    Map<String, dynamic> data, {
    XFile? image,
  }) {
    if (image != null) {
      return ApiService.multipart(
        '/categories',
        data: data,
        image: image,
        withToken: true,
      );
    }

    return ApiService.post('/categories', data, withToken: true);
  }

  // UPDATE CATEGORY
  static Future<dynamic> updateCategory(
    int categoryId,
    Map<String, dynamic> data, {
    XFile? image,
  }) {
    if (image != null) {
      return ApiService.multipart(
        '/categories/$categoryId',
        data: data,
        image: image,
        withToken: true,
        isUpdate: true,
      );
    }

    return ApiService.put('/categories/$categoryId', data, withToken: true);
  }

  // DELETE CATEGORY
  static Future<dynamic> deleteCategory(int categoryId) {
    return ApiService.delete('/categories/$categoryId', withToken: true);
  }
}
