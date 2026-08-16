import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../services/product_service.dart';

class ProductProvider extends ChangeNotifier {
  List<ProductModel> _products = [];
  bool _isLoading = false;
  String? _errorMessage;
  int _selectedCategoryId = 0; // 0 = tất cả
  String _searchQuery = '';

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedCategoryId => _selectedCategoryId;
  String get searchQuery => _searchQuery;

  Future<void> fetchProducts({int? categoryId, String? searchName}) async {
    _isLoading = true;
    _errorMessage = null;
    if (categoryId != null) _selectedCategoryId = categoryId;
    if (searchName != null) _searchQuery = searchName;
    notifyListeners();
    try {
      final res = await ProductService.getAll(
        searchName: _searchQuery.isEmpty ? null : _searchQuery,
        categoryId: _selectedCategoryId,
      );
      if (res.success) {
        _products = res.data ?? [];
      } else {
        _errorMessage = res.errorMessage ?? 'Không thể tải sản phẩm.';
      }
    } on ApiException catch (e) {
      _errorMessage = e.message;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void selectCategory(int categoryId) {
    fetchProducts(categoryId: categoryId, searchName: _searchQuery);
  }

  void search(String query) {
    fetchProducts(categoryId: _selectedCategoryId, searchName: query);
  }

  // ----- Thêm / Sửa sản phẩm -----
  bool _isSaving = false;
  String? _saveError;

  bool get isSaving => _isSaving;
  String? get saveError => _saveError;

  Future<bool> createProduct({
    required String code,
    required String name,
    required int categoryId,
    required double price,
    required int quantity,
    String? imageURL,
    required int userId,
  }) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final res = await ProductService.create(
        code: code,
        name: name,
        categoryId: categoryId,
        price: price,
        quantity: quantity,
        imageURL: imageURL,
        userId: userId,
      );
      if (res.success) {
        await fetchProducts(categoryId: _selectedCategoryId, searchName: _searchQuery);
        return true;
      }
      _saveError = res.errorMessage ?? 'Không thể thêm sản phẩm.';
      return false;
    } on ApiException catch (e) {
      _saveError = e.message;
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<bool> updateProduct({
    required int id,
    required String code,
    required String name,
    required int categoryId,
    required double price,
    required int quantity,
    String? imageURL,
    required int userId,
  }) async {
    _isSaving = true;
    _saveError = null;
    notifyListeners();
    try {
      final res = await ProductService.update(
        id: id,
        code: code,
        name: name,
        categoryId: categoryId,
        price: price,
        quantity: quantity,
        imageURL: imageURL,
        userId: userId,
      );
      if (res.success) {
        await fetchProducts(categoryId: _selectedCategoryId, searchName: _searchQuery);
        return true;
      }
      _saveError = res.errorMessage ?? 'Không thể cập nhật sản phẩm.';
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
