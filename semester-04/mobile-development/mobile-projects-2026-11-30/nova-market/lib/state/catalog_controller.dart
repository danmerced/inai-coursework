import 'package:flutter/foundation.dart';

import '../data/local_market_repository.dart';
import '../domain/models/product_model.dart';

enum CatalogSort {
  popular('Популярные'),
  priceAsc('Сначала дешевле'),
  priceDesc('Сначала дороже'),
  rating('Высокий рейтинг');

  const CatalogSort(this.label);
  final String label;
}

class CatalogController extends ChangeNotifier {
  CatalogController(this._repository);

  final LocalMarketRepository _repository;

  String _searchQuery = '';
  ProductCategory? _selectedCategory;
  bool _onlyInStock = false;
  CatalogSort _sort = CatalogSort.popular;
  final Set<String> _favoriteIds = {'p_1', 'p_4'};

  bool _isLoading = false;
  String? _error;

  String get searchQuery => _searchQuery;
  ProductCategory? get selectedCategory => _selectedCategory;
  bool get onlyInStock => _onlyInStock;
  CatalogSort get sort => _sort;
  bool get isLoading => _isLoading;
  String? get error => _error;

  List<Product> get allProducts => _repository.products;

  List<Product> get lowStockProducts =>
      _repository.products.where((p) => p.stock <= 3).toList();

  List<Product> get filteredProducts {
    final query = _searchQuery.trim().toLowerCase();
    final list = _repository.products.where((p) {
      if (_selectedCategory != null && p.category != _selectedCategory) {
        return false;
      }
      if (_onlyInStock && !p.inStock) {
        return false;
      }
      if (query.isNotEmpty) {
        final inTitle = p.title.toLowerCase().contains(query);
        final inBrand = p.brand.toLowerCase().contains(query);
        final inCategory = p.category.label.toLowerCase().contains(query);
        if (!inTitle && !inBrand && !inCategory) return false;
      }
      return true;
    }).toList();

    switch (_sort) {
      case CatalogSort.popular:
        list.sort((a, b) => b.reviewsCount.compareTo(a.reviewsCount));
      case CatalogSort.priceAsc:
        list.sort((a, b) => a.price.compareTo(b.price));
      case CatalogSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case CatalogSort.rating:
        list.sort((a, b) => b.rating.compareTo(a.rating));
    }
    return list;
  }

  List<Product> get favoriteProducts =>
      _repository.products.where((p) => _favoriteIds.contains(p.id)).toList();

  bool isFavorite(String productId) => _favoriteIds.contains(productId);

  Product? getById(String id) {
    for (final p in _repository.products) {
      if (p.id == id) return p;
    }
    return null;
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(ProductCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleOnlyInStock() {
    _onlyInStock = !_onlyInStock;
    notifyListeners();
  }

  void setSort(CatalogSort sort) {
    _sort = sort;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _onlyInStock = false;
    _sort = CatalogSort.popular;
    notifyListeners();
  }

  void toggleFavorite(String productId) {
    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);
    } else {
      _favoriteIds.add(productId);
    }
    notifyListeners();
  }

  Future<void> refresh() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    await Future.delayed(const Duration(milliseconds: 350));
    _isLoading = false;
    notifyListeners();
  }

  // --- Admin CRUD ---
  void addProduct(Product product) {
    _repository.addProduct(product);
    notifyListeners();
  }

  void updateProduct(Product product) {
    _repository.updateProduct(product);
    notifyListeners();
  }

  void deleteProduct(String productId) {
    _repository.deleteProduct(productId);
    _favoriteIds.remove(productId);
    notifyListeners();
  }

  void restockProduct(String productId, int addAmount) {
    final p = getById(productId);
    if (p == null) return;
    _repository.updateProduct(p.copyWith(stock: p.stock + addAmount));
    notifyListeners();
  }

  void decrementStock(String productId, int qty) {
    _repository.decrementStock(productId, qty);
    notifyListeners();
  }
}
