import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../constant/service/jewellery_master_service.dart';
import '../models/jewellery_stock_model.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

/// Jewellery Stock tab ka filter state, dropdown data aur search.
class JewelleryStockProvider extends ChangeNotifier {
  JewelleryStockProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final JewelleryMasterService _service = JewelleryMasterService();
  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  static const int pageSize = 50;

  static const double metalWtMax = 100.0;
  static const double diamondWtMax = 39.0;

  static const List<String> sortOptions = [
    'PRICE - Low to High',
    'PRICE - High to Low',
    'WEIGHT - Low to High',
    'WEIGHT - High to Low',
  ];

  static const List<String> statusOptions = [
    'Available',
    'On Memo',
    'Sold',
    'Web Order',
    'Not In Jewellery Stock',
    'On Hold',
    'On Consign',
    'Branch Consign',
    'Transit',
    'Sale Order',
  ];

  // ---- Dropdown data (API se) ----
  List<FilterOption> productTypeOptions = [];
  List<FilterOption> jewelleryForOptions = [];
  List<FilterOption> typeOptions = [];
  List<FilterOption> subTypeOptions = [];
  List<FilterOption> categoryOptions = [];
  List<FilterOption> metalOptions = [];
  List<FilterOption> branchOptions = [];

  bool isLoadingMasters = false;
  bool isLoadingSubTypes = false;
  String? mastersError;
  String? subTypeError;
  bool _mastersLoaded = false;
  int _subTypeRequest = 0;

  // ---- Selected values (dropdowns mein ID save hoti hai) ----
  String sortBy = sortOptions.first;
  final Set<String> productTypes = {};
  final Set<String> jewelleryFor = {};
  final Set<String> types = {};
  final Set<String> subTypes = {};
  final Set<String> categories = {};
  final Set<String> metals = {};
  final Set<String> branches = {};
  String? webStatus; // 'Web Online', 'Web Offline' ya null
  final Set<String> statuses = {};
  DateTime? uploadedFrom;
  DateTime? uploadedTo;
  RangeValues metalWtRange = const RangeValues(0, metalWtMax);
  RangeValues diamondWtRange = const RangeValues(0, diamondWtMax);

  final jewelleryNoController = TextEditingController();
  final styleNoController = TextEditingController();

  List<TextEditingController> get _controllers => [
    jewelleryNoController,
    styleNoController,
  ];

  // -------------------------------------------------------------------------
  // API loading
  // -------------------------------------------------------------------------

  Future<void> loadMasters({bool force = false}) async {
    if (isLoadingMasters || (_mastersLoaded && !force)) return;
    isLoadingMasters = true;
    mastersError = null;
    notifyListeners();

    final errors = <String>[];

    // Ek API fail ho to baaki dropdown phir bhi load hon
    Future<void> safe(String label, Future<void> Function() task) async {
      try {
        await task();
      } catch (e) {
        debugPrint('$label load error: $e');
        errors.add(label);
      }
    }

    await Future.wait([
      safe('Master data', () async {
        final data = await _service.masterData();
        debugPrint('MasterType codes: ${data.keys.toList()}');
        typeOptions = data['type'] ?? [];
        productTypeOptions = data['producttype'] ?? [];
        jewelleryForOptions = data['jewelleryfor'] ?? [];
      }),
      safe('Category', () async {
        categoryOptions = await _service.categories();
      }),
      safe('Metal', () async {
        metalOptions = await _service.metals();
      }),
      safe('Branch', () async {
        branchOptions = await _service.branches();
      }),
    ]);

    _mastersLoaded = errors.isEmpty;
    if (errors.isNotEmpty) {
      mastersError = '${errors.join(', ')} failed to load';
    }
    isLoadingMasters = false;
    notifyListeners();
  }

  /// Selected har Type ke liye subtype API call hoti hai.
  Future<void> _loadSubTypes() async {
    final request = ++_subTypeRequest;
    subTypeError = null;
    subTypeOptions = [];
    isLoadingSubTypes = types.isNotEmpty;
    notifyListeners();
    if (types.isEmpty) {
      subTypes.clear();
      notifyListeners();
      return;
    }

    try {
      final lists = await Future.wait(types.map(_service.subTypes));
      if (request != _subTypeRequest) return; // purana response ignore
      subTypeOptions = lists.expand((e) => e).toList();
      final validIds = subTypeOptions.map((e) => e.id).toSet();
      subTypes.removeWhere((id) => !validIds.contains(id));
    } catch (e) {
      if (request != _subTypeRequest) return;
      debugPrint('Sub Type load error: $e');
      subTypeError = 'Failed to load Sub Type';
      subTypes.clear();
    }
    isLoadingSubTypes = false;
    notifyListeners();
  }

  void retrySubTypes() => _loadSubTypes();

  // -------------------------------------------------------------------------
  // Setters
  // -------------------------------------------------------------------------

  void setSortBy(String value) {
    if (sortBy == value) return;
    sortBy = value;
    notifyListeners();
  }

  /// Dropdown selection update (productTypes, categories, metals, etc.)
  void setSelection(Set<String> target, Set<String> values) {
    target
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void setTypes(Set<String> values) {
    types
      ..clear()
      ..addAll(values);
    _loadSubTypes();
  }

  void setMetalWtRange(RangeValues range) {
    metalWtRange = range;
    notifyListeners();
  }

  void setDiamondWtRange(RangeValues range) {
    diamondWtRange = range;
    notifyListeners();
  }

  /// Selected option par dobara tap karne se deselect hota hai.
  void toggleWebStatus(String value) {
    webStatus = webStatus == value ? null : value;
    notifyListeners();
  }

  void toggleStatus(String status) {
    if (!statuses.remove(status)) statuses.add(status);
    notifyListeners();
  }

  void toggleAllStatuses() {
    if (statuses.length == statusOptions.length) {
      statuses.clear();
    } else {
      statuses.addAll(statusOptions);
    }
    notifyListeners();
  }

  void setUploadedFrom(DateTime date) {
    uploadedFrom = date;
    if (uploadedTo != null && uploadedTo!.isBefore(date)) uploadedTo = date;
    notifyListeners();
  }

  void setUploadedTo(DateTime date) {
    uploadedTo = date;
    if (uploadedFrom != null && uploadedFrom!.isAfter(date)) {
      uploadedFrom = date;
    }
    notifyListeners();
  }

  void resetFilters() {
    sortBy = sortOptions.first;
    for (final set in [
      productTypes,
      jewelleryFor,
      types,
      subTypes,
      categories,
      metals,
      branches,
      statuses,
    ]) {
      set.clear();
    }
    for (final c in _controllers) {
      c.clear();
    }
    uploadedFrom = null;
    uploadedTo = null;
    webStatus = null;
    metalWtRange = const RangeValues(0, metalWtMax);
    diamondWtRange = const RangeValues(0, diamondWtMax);
    _subTypeRequest++;
    subTypeOptions = [];
    isLoadingSubTypes = false;
    subTypeError = null;
    notifyListeners();
  }

  @override
  void dispose() {
    for (final c in _controllers) {
      c.dispose();
    }
    super.dispose();
  }

  // -------------------------------------------------------------------------
  // Search results
  // -------------------------------------------------------------------------

  List<JewelleryStockItem> _jewelleryResults = [];
  bool _isJewellerySearching = false;
  bool _isJewelleryMoreLoading = false;
  String? _jewellerySearchError;
  int _page = 1;
  bool _hasMoreJewellery = true;

  List<JewelleryStockItem> get jewelleryResults =>
      List.unmodifiable(_jewelleryResults);
  bool get isJewellerySearching => _isJewellerySearching;
  bool get isJewelleryMoreLoading => _isJewelleryMoreLoading;
  String? get jewellerySearchError => _jewellerySearchError;
  bool get hasMoreJewellery => _hasMoreJewellery;

  JewelleryStockSummary get jewellerySummary =>
      JewelleryStockSummary.from(_jewelleryResults);

  JewelleryStockDetailResult? _jewelleryDetail;
  bool _isJewelleryDetailLoading = false;
  String? _jewelleryDetailError;

  JewelleryStockDetailResult? get jewelleryDetail => _jewelleryDetail;
  bool get isJewelleryDetailLoading => _isJewelleryDetailLoading;
  String? get jewelleryDetailError => _jewelleryDetailError;

  LoginUser? _readSavedLoginUser() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.toString().isEmpty) return null;
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return null;
      return LoginResult.fromJson(Map<String, dynamic>.from(decoded)).login;
    } catch (_) {
      return null;
    }
  }

  /// StockStatus mein web wale naam jaate hain.
  static const Map<String, String> _statusApiValues = {
    'Available': 'AVAILABLE',
    'On Memo': 'ONMEMO',
    'Sold': 'SOLD',
    'Web Order': 'WEB ORDER',
    'Not In Jewellery Stock': 'NOT IN JEWELLERY STOCK',
    'On Hold': 'ONHOLD',
    'On Consign': 'ONCONSIGN',
    'Branch Consign': 'BRANCH CONSIGN',
    'Transit': 'TRANSIT',
    'Sale Order': 'SALEORDER',
  };

  /// dd/MM/yyyy
  String _apiDate(DateTime? d) => d == null
      ? ''
      : '${d.day.toString().padLeft(2, '0')}/'
      '${d.month.toString().padLeft(2, '0')}/${d.year}';

  /// User ne jo select/type kiya hai, wahi search API ka "filters" object.
  /// Khaali = "" ya 0.
  Map<String, dynamic> buildFilters() {
    final metalWtActive =
        metalWtRange.start > 0 || metalWtRange.end < metalWtMax;
    final diamondWtActive =
        diamondWtRange.start > 0 || diamondWtRange.end < diamondWtMax;
    num weight(bool active, double value) =>
        active ? double.parse(value.toStringAsFixed(2)) : 0;

    return {
      'Product_Type_ID': productTypes.join(','),
      'Category_ID': categories.join(','),
      'Type_ID': types.join(','),
      'Sub_Type_ID': subTypes.join(','),
      'Jewellery_For_ID': jewelleryFor.join(','),
      'JewelleryNo': jewelleryNoController.text.trim(),
      'StyleNo': styleNoController.text.trim(),
      'StockStatus': statuses.map((s) => _statusApiValues[s]).join(','),
      'Brand_ID': '',
      'Vendor_ID': '',
      'Shape_ID': '',
      'Metal_ID': metals.map((m) => _service.metalIds[m]).join(','),
      'Jewellery_Name': '',
      'Location_ID': '',
      'PriceF': 0,
      'PriceT': 0,
      'MetalWeigthFrom': weight(metalWtActive, metalWtRange.start),
      'MetalWeigthTo': weight(metalWtActive, metalWtRange.end),
      'DiamondWeigthFrom': weight(diamondWtActive, diamondWtRange.start),
      'DiamondWeigthTo': weight(diamondWtActive, diamondWtRange.end),
      'Web_OnlineOffLine': webStatus?.replaceFirst('Web ', '') ?? '',
      'OnlineOffLine': '',
      'BranchID': branches.join(','),
      'DepartmentID': '',
      'DiamondType': '',
      'SearchBy': '',
      'SortBy': '',
      'UploadType': '',
      'FromDate': _apiDate(uploadedFrom),
      'ToDate': _apiDate(uploadedTo),
    };
  }

  Future<void> searchJewelleryStocks() async {
    if (_isJewellerySearching) return;
    await _fetchJewellery(reset: true);
  }

  Future<void> loadMoreJewelleryStocks() async {
    if (_isJewellerySearching ||
        _isJewelleryMoreLoading ||
        !_hasMoreJewellery) {
      return;
    }
    await _fetchJewellery(reset: false);
  }

  Future<void> _fetchJewellery({required bool reset}) async {
    if (reset) {
      _isJewellerySearching = true;
      _jewellerySearchError = null;
      _jewelleryResults = [];
      _hasMoreJewellery = true;
    } else {
      _isJewelleryMoreLoading = true;
    }
    notifyListeners();

    final page = reset ? 1 : _page + 1;
    final start = (page - 1) * pageSize;

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        if (reset) {
          _jewellerySearchError =
              'Login session not found. Please login again.';
        }
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        if (reset) _jewellerySearchError = 'Product id not found.';
        return;
      }

      final filters = buildFilters();

      debugPrint('Jewellery Stock Search FILTERS:');
      debugPrint(const JsonEncoder.withIndent('  ').convert(filters));

      final response = await apiService.postRequest(
        ApiConstants.jewelleryStockSearchGetData,
        data: {
          'login': loginUser.toJson(),
          'filters': filters,
          'StartIndex': start,
          'EndIndex': start + pageSize,
          'PageNo': page,
          'PageSize': pageSize,
          'Product_ID': productId,
        },
      );

      final raw = response.data;
      debugPrint('Jewellery search RAW: $raw');
      if (raw is! Map) {
        if (reset) _jewellerySearchError = 'Invalid response from server';
        return;
      }

      final parsed = JewelleryStockSearchResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        if (reset) {
          _jewellerySearchError = parsed.isSessionExpire
              ? 'Session expired. Please login again.'
              : parsed.error.isNotEmpty
                  ? parsed.error
                  : (parsed.message.isNotEmpty
                      ? parsed.message
                      : 'Unable to load jewellery stock');
        }
        return;
      }

      if (reset) {
        _jewelleryResults = parsed.rows;
      } else {
        final existing = _jewelleryResults.map((e) => e.stockId).toSet();
        _jewelleryResults = [
          ..._jewelleryResults,
          ...parsed.rows.where((e) => !existing.contains(e.stockId)),
        ];
      }
      _page = page;
      _hasMoreJewellery = parsed.rows.length >= pageSize;
    } catch (e) {
      debugPrint('Jewellery search ERROR: $e');
      if (reset) {
        _jewellerySearchError =
            'Unable to load jewellery stock. Please try again.';
      }
    } finally {
      _isJewellerySearching = false;
      _isJewelleryMoreLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadJewelleryDetail(int stockId) async {
    _isJewelleryDetailLoading = true;
    _jewelleryDetailError = null;
    _jewelleryDetail = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _jewelleryDetailError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _jewelleryDetailError = 'Product id not found.';
        return;
      }

      final response = await apiService.postRequest(
        ApiConstants.getJewelleryStockSearchDetails,
        data: {
          'login': loginUser.toJson(),
          'Stock_ID': stockId,
          'Product_ID': productId,
        },
      );

      final raw = response.data;
      debugPrint('Jewellery detail RAW: $raw');
      if (raw is! Map) {
        _jewelleryDetailError = 'Invalid response from server';
        return;
      }

      final parsed = JewelleryStockDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _jewelleryDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
                ? parsed.error
                : (parsed.message.isNotEmpty
                    ? parsed.message
                    : 'Unable to load jewellery details');
      } else {
        _jewelleryDetail = parsed.result;
      }
    } catch (e) {
      debugPrint('Jewellery detail ERROR: $e');
      _jewelleryDetailError =
          'Unable to load jewellery details. Please try again.';
    } finally {
      _isJewelleryDetailLoading = false;
      notifyListeners();
    }
  }
}