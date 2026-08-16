import 'package:flutter/foundation.dart';
import '../models/category_model.dart';
import '../services/api_service.dart';
import '../services/category_service.dart';

class CategoryProvider extends ChangeNotifier {
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> fetchCategories({String? searchName}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    try {
      final res = await CategoryService.getAll(searchName: searchName);
      if (res.success) {
        _categories = res.data ?? [];
      } else {
        _errorMessage = res.errorMessage ?? 'Không thể tải danh mục.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  String nameOf(int categoryId) {
    final match = _categories.where((c) => c.categoryId == categoryId);
    return match.isNotEmpty ? match.first.name : 'Khác';
  }

  // ----- Sửa danh mục -----
  bool _isSaving = false;
  String? _saveError;

  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  Future<bool> updateCategory({
    required int id,
    required String code,
    required String name,
    String? imageURL,
    required int userId,
  }) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final res = await CategoryService.update(
        id: id,
        code: code,
        name: name,
        imageURL: imageURL,
        userId: userId,
      );
      if (res.success) {
        await fetchCategories();
        return true;
      }
      _saveError = res.errorMessage ?? 'Không thể cập nhật danh mục.';
      return false;
    } on ApiException catch (e) {
      _saveError = e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  void clearSaveError() {
    _saveError = null;
    notifyListeners();
  }
}
