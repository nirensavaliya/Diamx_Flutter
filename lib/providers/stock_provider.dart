import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/login.dart';
import '../models/stock_model.dart';
import '../models/stock_search_details_model.dart';
import '../models/stock_search_model.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import '../utills/stock_search_defaults.dart';


/// Holds ALL state, lists, filter data and logic of the Stock Search screen.
/// The screen only renders; every change goes through this controller.

enum StockColorType { all, white, fancy }

class StockProvider extends ChangeNotifier {
  StockProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;



  // Live count (Search button badge): no loader, debounced, stale responses ignored
  static const Duration _countDebounceDuration = Duration(milliseconds: 0);
  Timer? _countDebounce;
  int _countRequestId = 0;
  bool _disposed = false;
  final ValueNotifier<int> liveStockCount = ValueNotifier<int>(0);
  int tab = 0; // 0 = Diamond, 1 = Jewellery

  void setTab(int index) {
    if (tab == index) return;
    tab = index;
    notifyListeners();
  }

  // API search state
  static const int pageSize = 50;
  List<StockSearchRow> _searchRows = [];
  StockSearchSummary? _searchSummary;
  bool _isSearching = false;
  bool _isMoreLoading = false;
  String? _searchError;
  int _page = 1;

  List<StockSearchRow> get searchRows => List.unmodifiable(_searchRows);
  StockSearchSummary? get searchSummary => _searchSummary;
  bool get isSearching => _isSearching;
  bool get isMoreLoading => _isMoreLoading;
  String? get searchError => _searchError;
  bool get hasMoreStocks =>
      _searchRows.length < (_searchSummary?.totalRows ?? 0);

//Stock-details
  StockDetail? _stoneDetail;
  bool _isDetailLoading = false;
  String? _detailError;

  StockDetail? get stoneDetail => _stoneDetail;
  bool get isDetailLoading => _isDetailLoading;
  String? get detailError => _detailError;

  // -------------------------------------------------------------------------
  // Static lists / options
  // -------------------------------------------------------------------------

  static const List<String> categories = [
    'Polished Diamond',
    'Loose Diamond',
    'Jewellery',
    'Gems Stone',
    'Watch',
  ];

  static const List<IconData> categoryIcons = [
    Icons.diamond_outlined,
    Icons.diamond_rounded,
    Icons.diamond,
    Icons.circle_outlined,
    Icons.watch_outlined,
  ];

  static const List<String> shapes = [
    'Round',
    'Princess',
    'Pear',
    'Cushion',
    'Heart',
    'Oval',
    'Emerald',
    'Marquise',
    'Radiant',
    'Asscher',
    'Baguette',
    'Triangle',
  ];

  static const List<String> whiteColors = [
    'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N',
  ];

  static const List<String> fancyColors = [
    'Yellow', 'Pink', 'Blue', 'Green', 'Orange', 'Brown', 'Gray', 'Black',
  ];

  /// Multi-select chip groups (key -> options)
  static const Map<String, List<String>> chipOptions = {
    'Clarity': ['FL', 'IF', 'VVS1', 'VVS2', 'VS1', 'VS2', 'SI1', 'SI2', 'I1'],
    'Availability': ['Available', 'Memo', 'Hold'],
    'Quick': ['3EX', '3VG+', 'NO BGM'],
    'Cut': ['ID', 'EX', 'VG', 'GD', 'FR'],
    'Polish': ['ID', 'EX', 'VG', 'GD', 'FR', 'PR'],
    'Symmetry': ['ID', 'EX', 'VG', 'GD', 'FR', 'PR'],
    'Fluorescence': ['NONE', 'FNT', 'MED', 'STG', 'VST'],
    'Laboratory': ['GIA', 'IGI', 'HRD', 'GCAL'],
    'GrowthType': ['CVD', 'HPHT'],
    'Heart & Arrow': ['YES', 'NO'],
    'Luster': ['EX', 'VG', 'GD'],
    'Shade': ['BLACKISH', 'BLUE', 'BROWN', 'GREEN', 'GRAYISH'],
    'Milky': ['NONE', 'LIGHT MILKY', 'VERY LIGHT MILKY', 'HEAVY MILKY'],
    'Culet': ['VERY LARGE', 'LONG', 'MEDIUM', 'SMALL', 'VERY SMALL'],
  };

  static const List<String> locations = [
    'India',
    'Hong Kong',
    'Dubai',
    'USA',
    'Belgium',
    'Israel',
  ];

  static const List<RangeDef> rangeDefs = [
    RangeDef('Price', 'Price', prefix: '\$'),
    RangeDef('Depth %', 'Depth %'),
    RangeDef('Table %', 'Table %'),
    RangeDef('Ratio', 'Ratio'),
    RangeDef('Length', 'Length'),
    RangeDef('Width', 'Width'),
    RangeDef('Crown Height %', 'Crown Height %'),
    RangeDef('Pavilion Angle %', 'Pavilion Angle %'),
    RangeDef('Depth', 'Depth'),
    RangeDef('Girdle', 'Girdle'),
  ];

  /// "Select Carat" dialog ranges
  static const Map<String, List<double>> caratBuckets = {
    '0.00-0.22': [0.00, 0.22],
    '0.23-0.29': [0.23, 0.29],
    '0.30-0.39': [0.30, 0.39],
    '0.40-0.49': [0.40, 0.49],
    '0.50-0.59': [0.50, 0.59],
    '0.60-0.69': [0.60, 0.69],
    '0.70-0.79': [0.70, 0.79],
    '0.80-0.89': [0.80, 0.89],
    '0.90-0.99': [0.90, 0.99],
    '1.00-1.49': [1.00, 1.49],
    '1.50-1.99': [1.50, 1.99],
    '2.00-2.99': [2.00, 2.99],
    '3.00-3.99': [3.00, 3.99],
    '4.00-4.99': [4.00, 4.99],
    '5.00+': [5.00, 999],
  };

  // -------------------------------------------------------------------------
  // UI state
  // -------------------------------------------------------------------------

  int selectedCategory = 0;
  bool isFilterExpanded = true;
  bool showMoreFilters = false;
  bool showAllShapes = false;

  // -------------------------------------------------------------------------
  // Filter state
  // -------------------------------------------------------------------------

  final TextEditingController searchCtrl = TextEditingController();

  final Set<String> selectedShapes = {};

  // bool isWhiteColor = true;
  StockColorType colorType = StockColorType.white;
  final Set<String> selectedColors = {};

  final Map<String, Set<String>> multi = {
    for (final k in chipOptions.keys) k: <String>{},
  };

  String? selectedLocation;

  final TextEditingController caratFrom = TextEditingController();
  final TextEditingController caratTo = TextEditingController();
  final Set<String> selectedCaratRanges = {};

  final Map<String, List<TextEditingController>> rangeCtrls = {
    for (final d in rangeDefs)
      d.key: [TextEditingController(), TextEditingController()],
  };

  Map<String, dynamic>? savedFilters;

  // -------------------------------------------------------------------------
  // Data
  // -------------------------------------------------------------------------

  // TODO: Replace with API response (assign here and call notifyListeners()).
  List<StockItem> allStones = const [
    StockItem(
      id: 'D1001',
      certificate: '2141234567',
      shape: 'Round',
      carat: '1.00 ct',
      color: 'D',
      clarity: 'VVS1',
      cut: 'EX',
      polish: 'EX',
      symmetry: 'EX',
      fluorescence: 'NONE',
      lab: 'GIA',
      growthType: 'CVD',
      heartArrow: 'YES',
      location: 'India',
      luster: 'EX',
      milky: 'NONE',
      culet: 'SMALL',
      price: 4800,
      depthPct: 61.5,
      tablePct: 58,
      ratio: 1.01,
      length: 6.4,
      width: 6.38,
      crownHeight: 14.5,
      pavilionAngle: 40.8,
      depth: 3.92,
      girdle: 3.0,
      status: StockStatus.available,
      rapRate: '\$4,800/ct',
      amount: '₹4,800',
    ),
    StockItem(
      id: 'D1002',
      certificate: '2141234568',
      shape: 'Oval',
      carat: '1.50 ct',
      color: 'E',
      clarity: 'VS1',
      cut: 'EX',
      polish: 'VG',
      symmetry: 'VG',
      fluorescence: 'FNT',
      lab: 'IGI',
      growthType: 'HPHT',
      heartArrow: 'NO',
      location: 'Hong Kong',
      luster: 'VG',
      shade: 'BROWN',
      milky: 'LIGHT MILKY',
      culet: 'MEDIUM',
      price: 6750,
      depthPct: 62.8,
      tablePct: 60,
      ratio: 1.35,
      length: 9.1,
      width: 6.7,
      crownHeight: 13.5,
      pavilionAngle: 41.0,
      depth: 4.2,
      girdle: 3.5,
      status: StockStatus.memo,
      rapRate: '\$4,500/ct',
      amount: '₹6,750',
    ),
    StockItem(
      id: 'D1003',
      certificate: '2141234569',
      shape: 'Pear',
      carat: '2.00 ct',
      color: 'F',
      clarity: 'VVS2',
      cut: 'VG',
      polish: 'VG',
      symmetry: 'GD',
      fluorescence: 'MED',
      lab: 'GIA',
      growthType: 'CVD',
      heartArrow: 'NO',
      location: 'Dubai',
      luster: 'GD',
      shade: 'BLUE',
      milky: 'NONE',
      culet: 'LONG',
      price: 9200,
      depthPct: 60.2,
      tablePct: 62,
      ratio: 1.55,
      length: 10.8,
      width: 7.0,
      crownHeight: 12.5,
      pavilionAngle: 40.5,
      depth: 4.3,
      girdle: 4.0,
      status: StockStatus.hold,
      rapRate: '\$4,600/ct',
      amount: '₹9,200',
    ),
    StockItem(
      id: 'D1004',
      certificate: '2141234570',
      shape: 'Round',
      carat: '1.20 ct',
      color: 'D',
      clarity: 'VVS1',
      cut: 'EX',
      polish: 'EX',
      symmetry: 'EX',
      fluorescence: 'NONE',
      lab: 'IGI',
      growthType: 'CVD',
      heartArrow: 'YES',
      location: 'India',
      luster: 'EX',
      milky: 'NONE',
      culet: 'VERY SMALL',
      price: 5640,
      depthPct: 61.9,
      tablePct: 57,
      ratio: 1.0,
      length: 6.8,
      width: 6.8,
      crownHeight: 15.0,
      pavilionAngle: 40.8,
      depth: 4.2,
      girdle: 3.2,
      status: StockStatus.available,
      rapRate: '\$4,700/ct',
      amount: '₹5,640',
    ),
  ];

  // -------------------------------------------------------------------------
  // Derived data
  // -------------------------------------------------------------------------

  List<StockItem> get filteredStones => allStones.where(_passes).toList();

  int countOf(List<StockItem> list, StockStatus s) =>
      list.where((e) => e.status == s).length;

  bool get hasCaratSelection =>
      selectedCaratRanges.isNotEmpty ||
          caratFrom.text.isNotEmpty ||
          caratTo.text.isNotEmpty;

  List<String> get sortedSelectedCarat =>
      caratBuckets.keys.where(selectedCaratRanges.contains).toList();

  static String statusLabel(StockStatus status) {
    switch (status) {
      case StockStatus.available:
        return 'Available';
      case StockStatus.memo:
        return 'Memo';
      case StockStatus.hold:
        return 'Hold';
    }
  }

  // -------------------------------------------------------------------------
  // Filtering logic
  // -------------------------------------------------------------------------

  String? _valueFor(StockItem s, String key) {
    switch (key) {
      case 'Clarity':
        return s.clarity;
      case 'Cut':
        return s.cut;
      case 'Polish':
        return s.polish;
      case 'Symmetry':
        return s.symmetry;
      case 'Fluorescence':
        return s.fluorescence;
      case 'Laboratory':
        return s.lab;
      case 'GrowthType':
        return s.growthType;
      case 'Heart & Arrow':
        return s.heartArrow;
      case 'Luster':
        return s.luster;
      case 'Shade':
        return s.shade;
      case 'Milky':
        return s.milky;
      case 'Culet':
        return s.culet;
      case 'Availability':
        return statusLabel(s.status);
    }
    return null;
  }

  double? _numFor(StockItem s, String key) {
    switch (key) {
      case 'Price':
        return s.price;
      case 'Depth %':
        return s.depthPct;
      case 'Table %':
        return s.tablePct;
      case 'Ratio':
        return s.ratio;
      case 'Length':
        return s.length;
      case 'Width':
        return s.width;
      case 'Crown Height %':
        return s.crownHeight;
      case 'Pavilion Angle %':
        return s.pavilionAngle;
      case 'Depth':
        return s.depth;
      case 'Girdle':
        return s.girdle;
    }
    return null;
  }

  bool _inRange(
      double? v,
      TextEditingController from,
      TextEditingController to,
      ) {
    final lo = double.tryParse(from.text.trim());
    final hi = double.tryParse(to.text.trim());
    if (lo == null && hi == null) return true;
    if (v == null) return false;
    if (lo != null && v < lo) return false;
    if (hi != null && v > hi) return false;
    return true;
  }

  bool _passes(StockItem s) {
    // Stone / certificate no.
    final q = searchCtrl.text.trim().toLowerCase();
    if (q.isNotEmpty &&
        !s.id.toLowerCase().contains(q) &&
        !(s.certificate ?? '').toLowerCase().contains(q)) {
      return false;
    }

    if (selectedShapes.isNotEmpty && !selectedShapes.contains(s.shape)) {
      return false;
    }

    if (selectedColors.isNotEmpty && !selectedColors.contains(s.color)) {
      return false;
    }

    for (final entry in multi.entries) {
      final sel = entry.value;
      if (sel.isEmpty || entry.key == 'Quick') continue;
      final v = _valueFor(s, entry.key);
      if (v == null || !sel.contains(v)) return false;
    }

    final quick = multi['Quick']!;
    if (quick.contains('3EX') &&
        !(s.cut == 'EX' && s.polish == 'EX' && s.symmetry == 'EX')) {
      return false;
    }
    if (quick.contains('3VG+')) {
      bool vgPlus(String? v) => v == 'EX' || v == 'VG';
      if (!(vgPlus(s.cut) && vgPlus(s.polish) && vgPlus(s.symmetry))) {
        return false;
      }
    }
    if (quick.contains('NO BGM') && (s.shade != null || s.milky != 'NONE')) {
      return false;
    }

    if (selectedLocation != null && s.location != selectedLocation) {
      return false;
    }

    // Carat: manual From/To OR any selected dialog range
    final caratValue = double.tryParse(
      s.carat.replaceAll(RegExp(r'[^0-9.]'), ''),
    );
    final hasManual =
        caratFrom.text.trim().isNotEmpty || caratTo.text.trim().isNotEmpty;
    if (hasManual || selectedCaratRanges.isNotEmpty) {
      bool ok = hasManual && _inRange(caratValue, caratFrom, caratTo);
      if (!ok && caratValue != null) {
        ok = selectedCaratRanges.any((k) {
          final b = caratBuckets[k]!;
          return caratValue >= b[0] && caratValue <= b[1] + 0.009;
        });
      }
      if (!ok) return false;
    }

    for (final d in rangeDefs) {
      final c = rangeCtrls[d.key]!;
      if (!_inRange(_numFor(s, d.key), c[0], c[1])) return false;
    }

    return true;
  }

  // -------------------------------------------------------------------------
  // UI actions
  // -------------------------------------------------------------------------

  void setCategory(int index) {
    selectedCategory = index;
    notifyListeners();
  }

  void toggleFilterExpanded() {
    isFilterExpanded = !isFilterExpanded;
    notifyListeners();
  }

  void collapseFilters() {
    isFilterExpanded = false;
    notifyListeners();
  }

  void toggleMoreFilters() {
    showMoreFilters = !showMoreFilters;
    notifyListeners();
  }

  void toggleShowAllShapes() {
    showAllShapes = !showAllShapes;
    notifyListeners();
  }

  /// Call from TextField.onChanged (live filtering)
  void onFieldChanged() => _onFilterChanged();

  void clearSearchText() {
    searchCtrl.clear();
    _onFilterChanged();
  }

  // -------------------------------------------------------------------------
  // Filter actions
  // -------------------------------------------------------------------------

  void toggleShape(String shape) {
    if (!selectedShapes.remove(shape)) selectedShapes.add(shape);
    _onFilterChanged();
  }

  void setColorType(StockColorType type) {
    if (colorType == type) return;
    colorType = type;

    // All me selection rehne do, White/Fancy me sirf usi type ke colors rakho
    if (type == StockColorType.white) {
      selectedColors.retainAll(whiteColors);
    } else if (type == StockColorType.fancy) {
      selectedColors.retainAll(fancyColors);
    }

    _onFilterChanged();
  }

  void toggleColor(String color) {
    if (!selectedColors.remove(color)) selectedColors.add(color);
    _onFilterChanged();
  }

  void toggleChip(String key, String value) {
    final s = multi[key]!;
    final bool wasSelected = s.contains(value);

    if (wasSelected) {
      s.remove(value);
    } else {
      s.add(value);
    }

    if (key == 'Quick') {
      _applyQuickPreset(value, selected: !wasSelected);
    }

    _onFilterChanged();
  }

  /// 3EX  -> Cut / Polish / Symmetry = ID, EX
  /// 3VG+ -> Cut / Polish / Symmetry = ID, EX, VG
  void _applyQuickPreset(String quickValue, {required bool selected}) {
    const groups = ['Cut', 'Polish', 'Symmetry'];

    if (quickValue == '3EX' || quickValue == '3VG+') {
      final quick = multi['Quick']!;

      // 3EX aur 3VG+ ek saath nahi chalenge: ek select ho to dusra hata do
      if (selected) {
        quick.remove(quickValue == '3EX' ? '3VG+' : '3EX');
      }

      // Pehle teeno groups se purani preset values saaf karo
      for (final g in groups) {
        multi[g]!.clear();
      }

      // Jo Quick chip abhi selected hai uske hisaab se values set karo
      List<String>? values;
      if (quick.contains('3EX')) {
        values = ['ID', 'EX'];
      } else if (quick.contains('3VG+')) {
        values = ['ID', 'EX', 'VG'];
      }

      if (values != null) {
        for (final g in groups) {
          multi[g]!.addAll(values);
        }
      }
    }
  }

  void setLocation(String? value) {
    selectedLocation = value;
    _onFilterChanged();
  }

  void setCaratRanges(Set<String> ranges) {
    selectedCaratRanges
      ..clear()
      ..addAll(ranges);
    _onFilterChanged();
  }

  void removeCaratRange(String key) {
    selectedCaratRanges.remove(key);
    _onFilterChanged();
  }

  void clearCarat() {
    selectedCaratRanges.clear();
    caratFrom.clear();
    caratTo.clear();
    _onFilterChanged();
  }

  void resetFilters() {
    _clearAll();
    _onFilterChanged();
  }

  void _clearAll() {
    searchCtrl.clear();
    selectedShapes.clear();
    selectedColors.clear();
    colorType = StockColorType.white;
    selectedLocation = null;
    selectedCaratRanges.clear();
    caratFrom.clear();
    caratTo.clear();
    for (final s in multi.values) {
      s.clear();
    }
    for (final list in rangeCtrls.values) {
      for (final c in list) {
        c.clear();
      }
    }
  }

  void saveFilters() {
    // TODO: Persist (SharedPreferences / API) if the filter must survive app restart.
    savedFilters = {
      'search': searchCtrl.text,
      'shapes': {...selectedShapes},
      'colorType': colorType,
      'colors': {...selectedColors},
      'location': selectedLocation,
      'multi': {for (final e in multi.entries) e.key: {...e.value}},
      'caratFrom': caratFrom.text,
      'caratTo': caratTo.text,
      'caratSel': {...selectedCaratRanges},
      'ranges': {
        for (final e in rangeCtrls.entries)
          e.key: [e.value[0].text, e.value[1].text],
      },
    };
    notifyListeners();
  }

  void applySavedFilters() {
    final f = savedFilters;
    if (f == null) return;

    _clearAll();

    searchCtrl.text = f['search'] as String;
    selectedShapes.addAll(f['shapes'] as Set<String>);
    colorType = f['colorType'] as StockColorType;
    selectedColors.addAll(f['colors'] as Set<String>);
    selectedLocation = f['location'] as String?;
    (f['multi'] as Map<String, Set<String>>).forEach((k, v) {
      multi[k]!.addAll(v);
    });
    caratFrom.text = f['caratFrom'] as String;
    caratTo.text = f['caratTo'] as String;
    selectedCaratRanges.addAll(f['caratSel'] as Set<String>);
    (f['ranges'] as Map<String, List<String>>).forEach((k, v) {
      rangeCtrls[k]![0].text = v[0];
      rangeCtrls[k]![1].text = v[1];
    });

    _onFilterChanged();
  }

  LoginUser? _readSavedLoginUser() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      return LoginResult.fromJson(Map<String, dynamic>.from(decoded)).login;
    } catch (_) {
      return null;
    }
  }

  String _csv(Iterable<String> v) => v.map((e) => e.toUpperCase()).join(',');

  void _range(Map<String, dynamic> f, String key, String fromKey, String toKey) {
    final c = rangeCtrls[key]!;
    final lo = c[0].text.trim();
    final hi = c[1].text.trim();
    f[fromKey] = lo.isEmpty ? '0' : lo;
    f[toKey] = hi.isEmpty ? '0' : hi;
  }

  Map<String, dynamic> _buildFilters() {
    final f = stockSearchDefaultFilters();

    f['txtStoneCerti'] = searchCtrl.text.trim();
    f['Dp_Shape'] = _csv(selectedShapes);
    f['Dp_Color'] = _csv(selectedColors);

    f['Dp_Clarity'] = _csv(multi['Clarity']!);
    f['Dp_Cut'] = _csv(multi['Cut']!);
    f['Dp_Polish'] = _csv(multi['Polish']!);
    f['Dp_Symm'] = _csv(multi['Symmetry']!);
    f['Dp_FluroIntent'] = _csv(multi['Fluorescence']!);
    f['Dp_Lab'] = _csv(multi['Laboratory']!);
    f['CVD_HPHT'] = _csv(multi['GrowthType']!);
    f['Dp_HA'] = _csv(multi['Heart & Arrow']!);
    f['Dp_Luster'] = _csv(multi['Luster']!);
    f['Shade_ID'] = _csv(multi['Shade']!);
    f['Dp_Milkey'] = _csv(multi['Milky']!);
    f['StockStatus'] = _csv(multi['Availability']!);
    f['IsNOBGM'] = multi['Quick']!.contains('NO BGM');

    if (selectedLocation != null) f['Dp_Location'] = selectedLocation;

    // Carat: dialog ranges + manual From/To
    final carat = <String>[
      for (final k in sortedSelectedCarat)
        k.endsWith('+') ? '${k.replaceAll('+', '')}-999' : k,
    ];
    final cf = caratFrom.text.trim();
    final ct = caratTo.text.trim();
    if (cf.isNotEmpty || ct.isNotEmpty) {
      carat.add('${cf.isEmpty ? '0' : cf}-${ct.isEmpty ? '999' : ct}');
    }
    f['Size_ddlCarat'] = carat.join(',');

    _range(f, 'Price', 'txtPriceDollerFrom', 'txtPriceDollerTo');
    _range(f, 'Depth %', 'Para_txtTotalDepthPerF', 'Para_txtTotalDepthPerT');
    _range(f, 'Table %', 'Para_txtTablePerF', 'Para_txtTablePerT');
    _range(f, 'Ratio', 'txtRatioFrom', 'txtRatioTo');
    _range(f, 'Length', 'Para_txtDiameterMaxF', 'Para_txtDiameterMaxT');
    _range(f, 'Width', 'Para_txtDiameterMinF', 'Para_txtDiameterMinT');
    _range(f, 'Crown Height %', 'Size_txtCrownHeightF', 'Size_txtCrownHeightT');
    _range(f, 'Pavilion Angle %', 'Para_txtPavAngleF', 'Para_txtPavAngleT');
    _range(f, 'Depth', 'Para_txtTotalDepthF', 'Para_txtTotalDepthT');
    _range(f, 'Girdle', 'Size_txtGriddleF', 'Size_txtGriddleT');

    return f;
  }

  /// Search button: page 1 se fresh search. Success par true.
  Future<bool> searchStocks() async {
    if (_isSearching) return false;
    return _fetchStocks(reset: true);
  }

  /// Result screen me neeche scroll karne par
  Future<void> loadMoreStocks() async {
    if (_isSearching || _isMoreLoading || !hasMoreStocks) return;
    await _fetchStocks(reset: false);
  }

  Future<bool> _fetchStocks({required bool reset}) async {
    if (reset) {
      _isSearching = true;
      _searchError = null;
    } else {
      _isMoreLoading = true;
    }
    notifyListeners();

    final page = reset ? 1 : _page + 1;
    final start = (page - 1) * pageSize;

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        if (reset) _searchError = 'Login session not found. Please login again.';
        return false;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        if (reset) _searchError = 'Product id not found.';
        return false;
      }

      final filters = _buildFilters();
      final activeFilters = Map<String, dynamic>.fromEntries(
        filters.entries.where((e) {
          final v = e.value;
          if (v == null) return false;
          if (v is String) return v.trim().isNotEmpty;
          if (v is bool) return v;
          if (v is num) return v != 0;
          return true;
        }),
      );
      debugPrint(
        '=== STOCK SEARCH ACTIVE FILTERS (${activeFilters.length}) ===\n'
        '${const JsonEncoder.withIndent('  ').convert(activeFilters)}\n'
        '=============================================',
      );

      final requestData = {
        'login': loginUser.toJson(),
        'filters': filters,
        'StartIndex': start,
        'EndIndex': start + pageSize,
        'PageNo': page,
        'PageSize': pageSize,
        'ExportType': '',
        'TemplateID': 1,
        'TemplateName': '',
        'Product_ID': productId,
      };



      final response = await apiService.postRequest(
        ApiConstants.stockSearchGetData,
        data: requestData,
      );

      final raw = response.data;
      if (raw is! Map) {
        if (reset) _searchError = 'Invalid response from server';
        return false;
      }

      final parsed =
      StockSearchResponse.fromJson(Map<String, dynamic>.from(raw));

      if (!parsed.isValidSuccess) {
        if (reset) {
          _searchError = parsed.isSessionExpire
              ? 'Session expired. Please login again.'
              : parsed.error.isNotEmpty
              ? parsed.error
              : (parsed.message.isNotEmpty
              ? parsed.message
              : 'Unable to load stock');
        }
        return false;
      }

      if (reset) {
        _searchRows = parsed.rows;
        _searchSummary = parsed.summary;
      } else {
        _searchRows = [..._searchRows, ...parsed.rows];
      }
      _page = page;
      return true;
    } catch (e) {
      debugPrint('Stock search ERROR: $e');
      if (reset) _searchError = 'Unable to load stock. Please try again.';
      return false;
    } finally {
      _isSearching = false;
      _isMoreLoading = false;
      notifyListeners();
    }
  }


  // -------------------------------------------------------------------------
  // Live count (Search button badge)
  // -------------------------------------------------------------------------

  /// Filter change par provider notify + debounced count fetch.
  void _onFilterChanged() {
    notifyListeners();
    _scheduleStockCount();
  }

  void _scheduleStockCount() {
    _countDebounce?.cancel();
    _countDebounce = Timer(_countDebounceDuration, _fetchStockCount);
  }

  /// Silent call: loader nahi, provider notify nahi (sirf badge ValueNotifier).
  Future<void> _fetchStockCount() async {
    final requestId = ++_countRequestId;
    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) return;

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) return;

      final response = await apiService.postRequest(
        ApiConstants.stockCount,
        data: {
          'login': loginUser.toJson(),
          'filters': _buildFilters(),
          'Product_ID': productId,
        },
      );

      // Provider dispose ho gaya ya naya request aa chuka hai → purana result ignore
      if (_disposed || requestId != _countRequestId) return;

      final raw = response.data;
      if (raw is! Map) return;
      final result = raw['Result'];
      if (result is! List || result.isEmpty || result.first is! Map) return;

      final total = _asCount((result.first as Map)['TotalRecords']);
      if (liveStockCount.value != total) liveStockCount.value = total;
    } catch (e) {
      debugPrint('Stock count ERROR: $e');
    }
  }

  int _asCount(dynamic v) =>
      v is num ? v.toInt() : int.tryParse('$v') ?? 0;

  Future<void> loadStoneDetail(int stockId) async {
    _isDetailLoading = true;
    _detailError = null;
    _stoneDetail = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _detailError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _detailError = 'Product id not found.';
        return;
      }

      final response = await apiService.postRequest(
        ApiConstants.getSearchStockDetails,
        data: {
          'login': loginUser.toJson(),
          'Stock_ID': stockId,
          'Product_ID': productId,
        },
      );

      final raw = response.data;
      debugPrint('Stone detail RAW: $raw');

      if (raw is! Map) {
        _detailError = 'Invalid response from server';
        return;
      }

      final parsed =
      StockDetailResponse.fromJson(Map<String, dynamic>.from(raw));

      if (!parsed.isValidSuccess) {
        _detailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load stone details');
      } else {
        _stoneDetail = parsed.detail;
      }
    } catch (e) {
      debugPrint('Stone detail ERROR: $e');
      _detailError = 'Unable to load stone details. Please try again.';
    } finally {
      _isDetailLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    _countDebounce?.cancel();
    liveStockCount.dispose();
    searchCtrl.dispose();
    caratFrom.dispose();
    caratTo.dispose();
    for (final list in rangeCtrls.values) {
      for (final c in list) {
        c.dispose();
      }
    }
    super.dispose();
  }
}