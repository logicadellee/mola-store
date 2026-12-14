import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../services/category_service.dart';

class CategoryRepository {
  Future<List<CategoryModel>> getCategories() async {
    final categories = <CategoryModel>[];
    final categoryIds = <int>{};

    int page = 1;
    int lastPage = 1;

    do {
      final response = await CategoryService.getCategories(page: page);

      dynamic data = response;

      final metadata = <String, dynamic>{};

      if (response is Map) {
        metadata.addAll(Map<String, dynamic>.from(response));

        data = response['data'] ?? response['categories'] ?? response;
      }

      if (data is Map) {
        metadata.addAll(Map<String, dynamic>.from(data));

        data = data['data'] ?? data['categories'];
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
        throw const FormatException('Format daftar kategori tidak sesuai');
      }

      int added = 0;

      for (final item in data) {
        if (item is! Map) {
          throw const FormatException('Data kategori tidak valid');
        }

        final category = CategoryModel.fromJson(
          Map<String, dynamic>.from(item),
        );

        if (categoryIds.add(category.id)) {
          categories.add(category);
          added++;
        }
      }

      lastPage = int.tryParse('${metadata['last_page'] ?? page}') ?? page;

      if (added == 0) break;

      page++;
    } while (page <= lastPage);

    return categories;
  }

  Future<CategoryModel> getCategoryDetail(int categoryId) async {
    final response = await CategoryService.getCategoryDetail(categoryId);

    dynamic data = response;

    if (data is Map) {
      data = data['data'] ?? data;
    }

    if (data is Map && data['category'] is Map) {
      data = data['category'];
    }

    if (data is! Map) {
      throw const FormatException('Format detail kategori tidak sesuai');
    }

    return CategoryModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> createCategory(CategoryModel category, {XFile? image}) async {
    await CategoryService.createCategory(category.toJson(), image: image);
  }

  Future<void> updateCategory(CategoryModel category, {XFile? image}) async {
    await CategoryService.updateCategory(
      category.id,
      category.toJson(),
      image: image,
    );
  }

  Future<void> deleteCategory(int categoryId) async {
    await CategoryService.deleteCategory(categoryId);
  }
}
