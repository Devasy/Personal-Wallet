import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/category_entity.dart';
import '../models/for_whom_entity.dart';
import 'package:uuid/uuid.dart';

class CustomOptionsProvider with ChangeNotifier {
  final DatabaseService _databaseService;

  List<CategoryEntity> _categories = [];
  List<ForWhomEntity> _forWhomOptions = [];
  bool _isLoading = false;
  String? _error;

  CustomOptionsProvider(this._databaseService) {
    loadAllOptions();
  }

  // Getters
  List<CategoryEntity> get categories => _categories;
  List<CategoryEntity> get customCategories =>
      _categories.where((cat) => cat.isCustom).toList();
  List<CategoryEntity> get predefinedCategories =>
      _categories.where((cat) => cat.isPredefined).toList();

  List<ForWhomEntity> get forWhomOptions => _forWhomOptions;
  List<ForWhomEntity> get customForWhomOptions =>
      _forWhomOptions.where((opt) => opt.isCustom).toList();
  List<ForWhomEntity> get predefinedForWhomOptions =>
      _forWhomOptions.where((opt) => opt.isPredefined).toList();

  bool get isLoading => _isLoading;
  String? get error => _error;

  // Backward compatibility - get category names as strings
  List<String> get customCategoryNames =>
      customCategories.map((cat) => cat.name).toList();

  List<String> get customForWhomOptionNames =>
      customForWhomOptions.map((opt) => opt.name).toList();

  // ==================== CATEGORY METHODS ====================

  /// Get all categories (both predefined and custom)
  List<CategoryEntity> getAllCategories({bool activeOnly = true}) {
    if (activeOnly) {
      return _categories.where((cat) => cat.isActive).toList();
    }
    return _categories;
  }

  /// Get categories by parent category
  List<CategoryEntity> getCategoriesByParent(String parentCategory) {
    return _categories
        .where((cat) => cat.parentCategory == parentCategory && cat.isActive)
        .toList();
  }

  /// Get active categories for dropdown (UI-friendly)
  List<CategoryEntity> getActiveCategoriesForDropdown() {
    return _categories.where((cat) => cat.isActive).toList();
  }

  /// Get category by ID
  CategoryEntity? getCategoryById(String id) {
    try {
      return _categories.firstWhere((cat) => cat.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get category by name (case-insensitive)
  CategoryEntity? getCategoryByName(String name) {
    try {
      return _categories.firstWhere(
        (cat) => cat.name.toLowerCase() == name.toLowerCase() && cat.isActive,
      );
    } catch (e) {
      return null;
    }
  }

  /// Add a new custom category
  Future<CategoryEntity> addCategory({
    required String name,
    String? parentCategory,
    String? iconName,
    Color? color,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final newCategory = CategoryEntity(
        id: const Uuid().v4(),
        name: name,
        parentCategory: parentCategory ?? 'Custom',
        iconName: iconName ?? 'category',
        colorValue: color?.value,
        isCustom: true,
        isPredefined: false,
        isActive: true,
        createdAt: DateTime.now(),
      );

      await _databaseService.addCategory(newCategory);
      await loadAllOptions();
      return newCategory;
    } catch (e) {
      _setError('Failed to add category: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing category
  Future<void> updateCategory(CategoryEntity category) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.updateCategory(category);
      await loadAllOptions();
    } catch (e) {
      _setError('Failed to update category: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a category (soft delete)
  Future<void> deleteCategory(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.deleteCategory(id);
      await loadAllOptions();
    } catch (e) {
      _setError('Failed to delete category: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Hard delete a category (only if no transactions reference it)
  Future<bool> hardDeleteCategory(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      final deleted = await _databaseService.hardDeleteCategory(id);
      if (deleted) {
        await loadAllOptions();
      }
      return deleted;
    } catch (e) {
      _setError('Failed to hard delete category: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ==================== FOR_WHOM METHODS ====================

  /// Get all for_whom options
  List<ForWhomEntity> getAllForWhomOptions({bool activeOnly = true}) {
    if (activeOnly) {
      return _forWhomOptions.where((opt) => opt.isActive).toList();
    }
    return _forWhomOptions;
  }

  /// Get active for_whom options for dropdown
  List<ForWhomEntity> getActiveForWhomForDropdown() {
    return _forWhomOptions.where((opt) => opt.isActive).toList();
  }

  /// Get for_whom by ID
  ForWhomEntity? getForWhomById(String id) {
    try {
      return _forWhomOptions.firstWhere((opt) => opt.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get for_whom by name (case-insensitive)
  ForWhomEntity? getForWhomByName(String name) {
    try {
      return _forWhomOptions.firstWhere(
        (opt) => opt.name.toLowerCase() == name.toLowerCase() && opt.isActive,
      );
    } catch (e) {
      return null;
    }
  }

  /// Add a new custom for_whom option
  Future<ForWhomEntity> addForWhomOption({
    required String name,
    Color? color,
  }) async {
    _setLoading(true);
    _setError(null);

    try {
      final newForWhom = ForWhomEntity(
        id: const Uuid().v4(),
        name: name,
        colorValue: color?.value,
        isCustom: true,
        isPredefined: false,
        isActive: true,
        createdAt: DateTime.now(),
      );

      await _databaseService.addForWhom(newForWhom);
      await loadAllOptions();
      return newForWhom;
    } catch (e) {
      _setError('Failed to add for whom option: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Update an existing for_whom option
  Future<void> updateForWhomOption(ForWhomEntity forWhom) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.updateForWhom(forWhom);
      await loadAllOptions();
    } catch (e) {
      _setError('Failed to update for whom option: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Delete a for_whom option (soft delete)
  Future<void> deleteForWhomOption(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      await _databaseService.deleteForWhom(id);
      await loadAllOptions();
    } catch (e) {
      _setError('Failed to delete for whom option: $e');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Hard delete a for_whom option (only if no transactions reference it)
  Future<bool> hardDeleteForWhomOption(String id) async {
    _setLoading(true);
    _setError(null);

    try {
      final deleted = await _databaseService.hardDeleteForWhom(id);
      if (deleted) {
        await loadAllOptions();
      }
      return deleted;
    } catch (e) {
      _setError('Failed to hard delete for whom option: $e');
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // ==================== LOAD & UTILITY METHODS ====================

  /// Load all categories and for_whom options from database
  Future<void> loadAllOptions() async {
    _setLoading(true);
    _setError(null);

    try {
      _categories = await _databaseService.getAllCategories(activeOnly: false);
      _forWhomOptions = await _databaseService.getAllForWhomOptions(
        activeOnly: false,
      );
      notifyListeners();
    } catch (e) {
      _setError('Failed to load options: $e');
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh data from database
  Future<void> refresh() async {
    await loadAllOptions();
  }

  // ==================== BACKWARD COMPATIBILITY METHODS ====================

  /// Get all categories as strings (for old UI code)
  @Deprecated('Use getAllCategories() instead')
  List<String> getAllCategoryNames({bool isExpense = true}) {
    // Filter by parent category type if needed
    return _categories
        .where((cat) => cat.isActive)
        .map((cat) => cat.name)
        .toList();
  }

  /// Get all for_whom as strings (for old UI code)
  @Deprecated('Use getAllForWhomOptions() instead')
  List<String> getAllForWhomOptionNames() {
    return _forWhomOptions
        .where((opt) => opt.isActive)
        .map((opt) => opt.name)
        .toList();
  }

  /// Add custom category by name only (backward compatibility)
  @Deprecated('Use addCategory() instead')
  Future<void> addCustomCategory(String categoryName) async {
    await addCategory(name: categoryName);
  }

  /// Delete custom category by name (backward compatibility)
  @Deprecated('Use deleteCategory() with ID instead')
  Future<void> deleteCustomCategory(String categoryName) async {
    final category = getCategoryByName(categoryName);
    if (category != null) {
      await deleteCategory(category.id);
    }
  }

  /// Add custom for_whom by name only (backward compatibility)
  @Deprecated('Use addForWhomOption() instead')
  Future<void> addCustomForWhomOption(String optionName) async {
    await addForWhomOption(name: optionName);
  }

  /// Delete custom for_whom by name (backward compatibility)
  @Deprecated('Use deleteForWhomOption() with ID instead')
  Future<void> deleteCustomForWhomOption(String optionName) async {
    final option = getForWhomByName(optionName);
    if (option != null) {
      await deleteForWhomOption(option.id);
    }
  }

  /// Load custom options (backward compatibility)
  @Deprecated('Use loadAllOptions() instead')
  Future<void> loadCustomOptions() async {
    await loadAllOptions();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }
}
