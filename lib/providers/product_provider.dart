import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/product_model.dart';
import '../models/api_exception.dart';
import '../services/product_service.dart';

enum ProductState { initial, loading, success, error }

class ProductProvider extends ChangeNotifier {
  final ProductService _service = ProductService();

  ProductState _state = ProductState.initial;
  List<Product> _products = [];
  List<Product> _filteredProducts = [];
  String? _errorMessage;
  String _searchQuery = '';
  String _selectedCategory = '';
  bool _isActionLoading = false;

  // --- Getters ---

  ProductState get state => _state;
  List<Product> get products => _filteredProducts;
  List<Product> get allProducts => _products;
  String? get errorMessage => _errorMessage;
  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  bool get isLoading => _state == ProductState.loading;
  bool get isActionLoading => _isActionLoading;
  bool get hasError => _state == ProductState.error;

  // --- API Actions ---

  Future<void> fetchProducts({bool silent = false}) async {
    if (!silent) _setState(ProductState.loading);
    _errorMessage = null;

    try {
      _products = await _service.getProducts();
      _applyFilters();
      _setState(ProductState.success);
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _setState(ProductState.error);
    }
  }

  Future<bool> addProduct(Product product, {File? imageFile}) async {
    _setAction(true);
    try {
      final p = await _service.createProduct(product, imageFile: imageFile);
      _products.insert(0, p);
      _applyFilters();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } finally {
      _setAction(false);
    }
  }

  Future<bool> updateProduct(int id, Product product, {File? imageFile}) async {
    _setAction(true);
    try {
      final p = await _service.updateProduct(id, product, imageFile: imageFile);
      final idx = _products.indexWhere((x) => x.id == id);
      if (idx != -1) {
        _products[idx] = p;
        _applyFilters();
      }
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } finally {
      _setAction(false);
    }
  }

  Future<bool> deleteProduct(int id) async {
    _setAction(true);
    try {
      await _service.deleteProduct(id);
      _products.removeWhere((p) => p.id == id);
      _applyFilters();
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      notifyListeners();
      return false;
    } finally {
      _setAction(false);
    }
  }

  // --- Filtering & Search ---

  void searchProducts(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  void filterByCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = '';
    _filteredProducts = List.from(_products);
    notifyListeners();
  }

  void _applyFilters() {
    _filteredProducts = _products.where((p) {
      final matchSearch = _searchQuery.isEmpty ||
          p.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          p.description.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchCat =
          _selectedCategory.isEmpty || p.category == _selectedCategory;
      return matchSearch && matchCat;
    }).toList();
  }

  // --- Helpers & State Management ---

  void _setState(ProductState s) {
    _state = s;
    notifyListeners();
  }

  void _setAction(bool v) {
    _isActionLoading = v;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  void resetState() {
    _products = [];
    _filteredProducts = [];
    _state = ProductState.initial;
    _errorMessage = null;
    notifyListeners();
  }
}