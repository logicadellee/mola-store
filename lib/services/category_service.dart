import 'api_service.dart';

class CategoryService {
  // 1. GET ALL CATEGORIES
  static Future<dynamic> getCategories({int page = 1}) async {
    final endpoint = Uri(
      path: '/categories',
      queryParameters: {'page': page.toString()},
    ).toString();

    return await ApiService.get(endpoint);
  }

  // 2. GET CATEGORY DETAIL
  static Future<dynamic> getCategoryDetail(int categoryId) async {
    return await ApiService.get('/categories/$categoryId');
  }
}
