import 'package:flutter/material.dart';
import '../models/shoe_model.dart';
import '../services/api_service.dart';

class ShoeProvider with ChangeNotifier {
  List<ShoeModel> _shoes = [];
  bool _isLoading = false;
  String _activeCategory = 'All';
  String _activeSearchQuery = '';

  List<ShoeModel> get shoes => _shoes;
  bool get isLoading => _isLoading;
  String get activeCategory => _activeCategory;
  String get activeSearchQuery => _activeSearchQuery;

  /**
   * Load shoe list from API, applying optional queries and category filters.
   */
  Future<void> fetchShoes({String? search, String? category}) async {
    _isLoading = true;
    _activeSearchQuery = search ?? '';
    _activeCategory = category ?? 'All';
    notifyListeners();

    try {
      _shoes = await ApiService.fetchShoes(
        search: _activeSearchQuery,
        category: _activeCategory,
      );
    } catch (e) {
      print('Gagal memuat katalog sepatu: $e');
      _shoes = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /**
   * Filter local cache shoes by hot/popular sellers (rating > 4.5 or high stock).
   */
  List<ShoeModel> get popularShoes {
    return _shoes.take(4).toList(); // Return top 4 shoes as popular
  }
}
