import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../repositories/category_repository.dart';
import '../repositories/profile_repository.dart';

class CategoryViewModel extends ChangeNotifier {
  final CategoryRepository _repository;
  final ProfileRepository _profileRepository;

  CategoryViewModel({
    CategoryRepository? repository,
    ProfileRepository? profileRepository,
  }) : _repository = repository ?? CategoryRepository(),
       _profileRepository = profileRepository ?? ProfileRepository();

  List<CategoryModel> _categories = [];

  CategoryModel? selectedCategory;

  List<CategoryModel> get categories => List.unmodifiable(_categories);

  bool isLoading = false;
  bool isLoadingDetail = false;
  bool isSaving = false;
  bool isAdmin = false;
  bool _disposed = false;

  String? errorMessage;
  String? detailError;
  String? actionError;

  bool get isBusy => isLoading || isLoadingDetail || isSaving;

  Future<void> fetchCategories() async {
    if (_disposed || isLoading) return;

    isLoading = true;
    errorMessage = null;
    _notify();

    try {
      final profile = await _profileRepository.getProfile();

      if (_disposed) return;

      isAdmin = profile.user.role.trim().toLowerCase() == 'admin';

      if (!isAdmin) {
        _categories = [];
        throw Exception('Akses khusus admin');
      }

      final result = await _repository.getCategories();

      if (_disposed) return;

      _categories = result;
    } catch (e) {
      if (!_disposed) {
        errorMessage = _cleanError(e);
      }
    } finally {
      isLoading = false;
      _notify();
    }
  }

  Future<void> fetchDetail(int id) async {
    if (_disposed || isLoadingDetail) return;

    isLoadingDetail = true;
    detailError = null;
    selectedCategory = null;
    _notify();

    try {
      final result = await _repository.getCategoryDetail(id);

      if (!_disposed) {
        selectedCategory = result;
      }
    } catch (e) {
      if (!_disposed) {
        detailError = _cleanError(e);
      }
    } finally {
      isLoadingDetail = false;
      _notify();
    }
  }

  Future<bool> createCategory(CategoryModel category, {XFile? image}) {
    return _runAction(() => _repository.createCategory(category, image: image));
  }

  Future<bool> updateCategory(CategoryModel category, {XFile? image}) {
    return _runAction(() => _repository.updateCategory(category, image: image));
  }

  Future<bool> deleteCategory(int id) {
    return _runAction(() => _repository.deleteCategory(id));
  }

  Future<bool> _runAction(Future<void> Function() action) async {
    if (_disposed || isBusy) return false;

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

      await fetchCategories();

      return !_disposed;
    } catch (e) {
      if (!_disposed) {
        actionError = _cleanError(e);
      }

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
