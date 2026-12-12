import 'package:flutter/material.dart';

import '../models/jewellery_stock_model.dart';

/// Holds all filter state, options, and logic for the Jewellery Stock tab.
class JewelleryStockProvider extends ChangeNotifier {
  static const double priceMax = 12000.0;
  static const double weightMax = 39.0;

  static const List<String> sortOptions = [
    'PRICE - Low to High',
    'PRICE - High to Low',
    'WEIGHT - Low to High',
    'WEIGHT - High to Low',
  ];

  static const List<String> promotionalOptions = [
    'New Collection',
    'Best Seller',
    'Featured',
    'On Sale',
    'Limited Edition',
  ];

  static const Map<String, List<String>> categorySubcategories = {
    'Ring': [
      'Solitaire Ring',
      'Engagement Ring',
      'Eternity Band',
      'Halo Ring',
      'Cocktail Ring',
    ],
    'Chain': [
      'Box Chain',
      'Cable Chain',
      'Rope Chain',
      'Curb Chain',
      'Snake Chain',
    ],
    'Bracelet': [
      'Tennis Bracelet',
      'Bangle Bracelet',
      'Cuff Bracelet',
      'Chain Bracelet',
      'Charm Bracelet',
    ],
    'Earrings': [
      'Stud Earrings',
      'Drop Earrings',
      'Hoop Earrings',
      'Halo Earrings',
    ],
    'Pendant': [
      'Solitaire Pendant',
      'Halo Pendant',
      'Heart Pendant',
      'Cross Pendant',
    ],
    'Necklace': [
      'Tennis Necklace',
      'Pendant Necklace',
      'Choker',
      'Station Necklace',
    ],
  };

  static List<String> get categoryOptions =>
      categorySubcategories.keys.toList();

  static const List<String> shapeOptions = [
    'RD',
    'EME',
    'PEAR',
    'OVAL',
    'MAR',
    'PRN',
    'CUS',
    'HRT',
    'RAD',
    'ASS',
  ];

  static const List<String> metalOptions = [
    'G10K W',
    'G10K RG',
    'G10K Y',
    'G10K TT',
    'G14K W',
    'G14K RG',
    'G14K Y',
    'G14K TT',
    'G18K W',
    'G18K RG',
    'G18K Y',
    'PT950',
  ];

  static const List<String> statusOptions = [
    'Available',
    'On Memo',
  ];

  String sortBy = sortOptions.first;
  final Set<String> promotional = {};
  final Set<String> categories = {};
  final Set<String> subcategories = {};
  final Set<String> shapes = {};
  final Set<String> metals = {};
  final Set<String> statuses = {};
  RangeValues priceRange = const RangeValues(0, priceMax);
  RangeValues weightRange = const RangeValues(0, weightMax);

  List<String> get availableSubcategories {
    final result = <String>[];
    for (final cat in categories) {
      final subs = categorySubcategories[cat];
      if (subs != null) result.addAll(subs);
    }
    return result;
  }

  void setSortBy(String value) {
    if (sortBy == value) return;
    sortBy = value;
    notifyListeners();
  }

  void setPromotional(Set<String> values) {
    promotional
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void setCategories(Set<String> values) {
    categories
      ..clear()
      ..addAll(values);
    final validSubs = availableSubcategories.toSet();
    subcategories.removeWhere((s) => !validSubs.contains(s));
    notifyListeners();
  }

  void setSubcategories(Set<String> values) {
    subcategories
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void toggleShape(String shape) {
    if (!shapes.remove(shape)) shapes.add(shape);
    notifyListeners();
  }

  void setMetals(Set<String> values) {
    metals
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void toggleStatus(String status) {
    if (!statuses.remove(status)) statuses.add(status);
    notifyListeners();
  }

  void setPriceRange(RangeValues range) {
    priceRange = range;
    notifyListeners();
  }

  void setWeightRange(RangeValues range) {
    weightRange = range;
    notifyListeners();
  }

  void resetFilters() {
    sortBy = sortOptions.first;
    promotional.clear();
    categories.clear();
    subcategories.clear();
    shapes.clear();
    metals.clear();
    statuses.clear();
    priceRange = const RangeValues(0, priceMax);
    weightRange = const RangeValues(0, weightMax);
    notifyListeners();
  }

  // ---- Jewellery search results (DUMMY DATA) ----
  List<JewelleryStockItem> _jewelleryResults = [];
  bool _isJewellerySearching = false;
  String? _jewellerySearchError;

  List<JewelleryStockItem> get jewelleryResults =>
      List.unmodifiable(_jewelleryResults);
  bool get isJewellerySearching => _isJewellerySearching;
  String? get jewellerySearchError => _jewellerySearchError;

  JewelleryStockSummary get jewellerySummary =>
      JewelleryStockSummary.from(_jewelleryResults);

  Future<void> searchJewelleryStocks() async {
    _isJewellerySearching = true;
    _jewellerySearchError = null;
    _jewelleryResults = [];
    notifyListeners();

    // TODO: real API aane par yahan call lagana. Abhi dummy delay.
    await Future.delayed(const Duration(milliseconds: 600));

    bool inSet(Set<String> selected, String value) =>
        selected.isEmpty ||
            selected.any((s) => s.toLowerCase() == value.toLowerCase());

    // Slider tabhi apply ho jab user ne default range se hata kar chhua ho
    final priceActive = priceRange.start > 0 || priceRange.end < priceMax;
    final weightActive = weightRange.start > 0 || weightRange.end < weightMax;

    final all = JewelleryStockDummy.build(
      categories: categoryOptions,
      metals: metalOptions,
      shapes: shapeOptions,
      statuses: statusOptions,
      categorySubcategories: categorySubcategories,
    );

    final list = all.where((e) {
      if (!inSet(categories, e.type)) return false;
      if (!inSet(subcategories, e.subType)) return false;
      if (!inSet(metals, e.metal)) return false;
      if (!inSet(shapes, e.shape)) return false;
      if (!inSet(statuses, e.status)) return false;
      if (priceActive &&
          (e.price < priceRange.start || e.price > priceRange.end)) {
        return false;
      }
      if (weightActive &&
          (e.stoneWeight < weightRange.start ||
              e.stoneWeight > weightRange.end)) {
        return false;
      }
      return true;
    }).toList();

    // Sort By (exact options)
    switch (sortBy) {
      case 'PRICE - Low to High':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'PRICE - High to Low':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'WEIGHT - Low to High':
        list.sort((a, b) => a.stoneWeight.compareTo(b.stoneWeight));
        break;
      case 'WEIGHT - High to Low':
        list.sort((a, b) => b.stoneWeight.compareTo(a.stoneWeight));
        break;
    }

    _jewelleryResults = list;
    _isJewellerySearching = false;
    notifyListeners();
  }

}
