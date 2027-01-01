import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../constant/service/jewellery_master_service.dart';
import '../constant/service/mix_master_service.dart';
import '../models/login.dart';
import '../models/mix_stock_model.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

/// Mix Stock tab ka filter state, dropdown data aur search.
class MixStockProvider extends ChangeNotifier {
  MixStockProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final MixMasterService _service = MixMasterService();
  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  /// mix-size-list ke Shape_Id / Shape_Name se bante hain.
  List<FilterOption> shapeOptions = [];
  List<FilterOption> sizeOptions = [];

  /// Mix masters: color, shade, quality, mcut, mcategory.
  Map<String, List<FilterOption>> masterOptions = {};
  List<FilterOption> branchOptions = [];
  List<FilterOption> locationOptions = [];
  List<FilterOption> departmentOptions = [];

  static const List<String> pricingOptions = ['All', 'Priced', 'Unpriced'];
  List<String> statusOptions = ['All'];

  final Set<String> branches = {};
  final Set<String> locations = {};
  final Set<String> departments = {};
  String pricing = pricingOptions.first;
  String status = 'All';
  final packetNoController = TextEditingController();

  final Set<String> shapes = {};
  final Set<String> sizes = {};
  final Map<String, Set<String>> masterSelected = {};

  bool isLoading = false;
  bool isLoadingSizes = false;
  String? error;
  String? sizeError;
  bool _loaded = false;
  int _sizeRequest = 0;

  List<MixStockItem> _mixResults = [];
  MixStockSummary? _mixSummary;
  bool _isMixSearching = false;
  String? _mixSearchError;

  List<MixStockItem> get mixResults => List.unmodifiable(_mixResults);
  MixStockSummary? get mixSummary => _mixSummary;
  bool get isMixSearching => _isMixSearching;
  String? get mixSearchError => _mixSearchError;

  Future<void> loadMasters({bool force = false}) async {
    if (isLoading || (_loaded && !force)) return;
    isLoading = true;
    error = null;
    notifyListeners();

    final errors = <String>[];

    Future<void> safe(String label, Future<void> Function() task) async {
      try {
        await task();
      } catch (e) {
        debugPrint('Mix $label load error: $e');
        errors.add(label);
      }
    }

    await Future.wait([
      safe('Master data', () async {
        final data = await _service.masterData();
        masterOptions = {
          'color': data['MIXCOLOR'] ?? [],
          'shade': data['MIXSHADE'] ?? [],
          'quality': data['MIXQUALITY'] ?? [],
          'mcut': data['MIXCUT'] ?? [],
          'mcategory': data['MIXCATEGORY'] ?? [],
        };
        locationOptions = data['LOCATION'] ?? [];
        final statuses = data['STOCKSTATUS'] ?? [];
        debugPrint('========== LOCATION ==========');
        for (final e in locationOptions) {
          debugPrint('Location ID: ${e.id}, Name: ${e.name}');
        }

        // Print Stock Status
        debugPrint('========== STOCK STATUS ==========');
        for (final e in statuses) {
          debugPrint('Status ID: ${e.id}, Name: ${e.name}');
        }
        statusOptions = [
          'All',
          ...statuses.map((e) => e.name).where((n) => n.isNotEmpty),
        ];
        if (!statusOptions.contains(status)) status = 'All';
      }),
      safe('Branch', () async {
        branchOptions = await _service.branches();
      }),
      safe('Department', () async {
        departmentOptions = _departmentsFromLogin();
      }),
      safe('Shape', () async {
        final unique = <String, FilterOption>{};
        for (final r in await _service.sizes()) {
          final id = '${r['Shape_Id']}';
          unique[id] = FilterOption(id, '${r['Shape_Name']}');
        }
        shapeOptions = unique.values.toList()
          ..sort((a, b) => a.name.compareTo(b.name));
      }),
    ]);

    _loaded = errors.isEmpty;
    if (errors.isNotEmpty) error = '${errors.join(', ')} load nahi hua';
    isLoading = false;
    notifyListeners();
  }

  List<FilterOption> _departmentsFromLogin() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.toString().isEmpty) return [];
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return [];
      return LoginResult.fromJson(Map<String, dynamic>.from(decoded))
          .departmentList
          .map((d) => FilterOption('${d.departmentId}', d.departmentName))
          .toList();
    } catch (_) {
      return [];
    }
  }

  void setShapes(Set<String> values) {
    shapes
      ..clear()
      ..addAll(values);
    loadSizes();
  }

  /// Selected shapes ki ShapeIds comma se bhejte hain.
  Future<void> loadSizes() async {
    final request = ++_sizeRequest;
    sizeOptions = [];
    sizeError = null;
    isLoadingSizes = shapes.isNotEmpty;
    if (shapes.isEmpty) sizes.clear();
    notifyListeners();
    if (shapes.isEmpty) return;

    try {
      final rows = await _service.sizes(shapes.join(','));
      if (request != _sizeRequest) return;
      final selectedShapeIds = shapes.toSet();
      final shapeNameById = {for (final o in shapeOptions) o.id: o.name};
      final showShape = shapes.length > 1;
      sizeOptions = rows
          .where((r) => selectedShapeIds.contains('${r['Shape_Id']}'))
          .map((r) {
            final name = '${r['Size_Name']}';
            final shapeName = _shapeName(r, shapeNameById);
            return FilterOption(
              '${r['Size_ID']}',
              showShape ? '$shapeName : $name' : name,
            );
          })
          .toList();
      final validIds = sizeOptions.map((e) => e.id).toSet();
      sizes.removeWhere((id) => !validIds.contains(id));
    } catch (e) {
      if (request != _sizeRequest) return;
      debugPrint('Mix Size load error: $e');
      sizeError = 'Failed to load size';
      sizes.clear();
    }
    isLoadingSizes = false;
    notifyListeners();
  }

  String _shapeName(
    Map<String, dynamic> row,
    Map<String, String> shapeNameById,
  ) {
    final raw = row['Shape_Name'];
    final name = raw == null ? '' : '$raw'.trim();
    if (name.isNotEmpty && name.toLowerCase() != 'null') {
      return name;
    }
    return shapeNameById['${row['Shape_Id']}'] ?? '';
  }

  void setSizes(Set<String> values) {
    sizes
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void setMaster(String code, Set<String> values) {
    masterSelected[code] = Set.of(values);
    notifyListeners();
  }

  void setSelection(Set<String> target, Set<String> values) {
    target
      ..clear()
      ..addAll(values);
    notifyListeners();
  }

  void setPricing(String value) {
    pricing = value;
    notifyListeners();
  }

  void setStatus(String value) {
    status = value;
    notifyListeners();
  }

  @override
  void dispose() {
    packetNoController.dispose();
    super.dispose();
  }

  void resetFilters() {
    branches.clear();
    locations.clear();
    departments.clear();
    pricing = pricingOptions.first;
    status = 'All';
    packetNoController.clear();
    shapes.clear();
    sizes.clear();
    masterSelected.clear();
    sizeOptions = [];
    sizeError = null;
    isLoadingSizes = false;
    _sizeRequest++;
    notifyListeners();
  }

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

  String _ids(String key) => (masterSelected[key] ?? <String>{}).join(',');

  /// Search API ka filters object. All / khaali = "".
  Map<String, dynamic> buildFilters() {
    return {
      'PacketName': packetNoController.text.trim(),
      'ShapeIDs': shapes.join(','),
      'ColorIds': _ids('color'),
      'SizeIds': sizes.join(','),
      'ShadeIds': _ids('shade'),
      'QualityIds': _ids('quality'),
      'PricingStatus': pricing == 'All' ? '' : pricing,
      'StockStatus': status == 'All' ? '' : status,
      'IsRoughBox': true,
      'LocationIDs': locations.join(','),
      'CategoryIDs': _ids('mcategory'),
      'CutIDs': _ids('mcut'),
      'DiamondTypeIDs': '',
      'GrowthTypeIDs': '',
      'BranchIDs': branches.join(','),
      'StockType': '',
      'DepartmentID': departments.join(','),
    };
  }

  Future<void> searchMixStocks() async {
    if (_isMixSearching) return;
    _isMixSearching = true;
    _mixSearchError = null;
    _mixResults = [];
    _mixSummary = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _mixSearchError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _mixSearchError = 'Product id not found.';
        return;
      }
      final filters = buildFilters();

      debugPrint('Mix Stock Search FILTERS:');
      debugPrint(const JsonEncoder.withIndent('  ').convert(filters));
      final response = await apiService.postRequest(
        ApiConstants.mixStockSearchGetData,
        data: {
          'login': loginUser.toJson(),
          'filters': filters,
          'Product_ID': productId,
        },
      );

      final raw = response.data;
      debugPrint('Mix search RAW: $raw');
      if (raw is! Map) {
        _mixSearchError = 'Invalid response from server';
        return;
      }

      final parsed = MixStockSearchResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _mixSearchError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
                ? parsed.error
                : (parsed.message.isNotEmpty
                    ? parsed.message
                    : 'Unable to load mix stock');
        return;
      }

      _mixResults = parsed.rows;
      _mixSummary = parsed.summary;
    } catch (e) {
      debugPrint('Mix search ERROR: $e');
      _mixSearchError = 'Unable to load mix stock. Please try again.';
    } finally {
      _isMixSearching = false;
      notifyListeners();
    }
  }
}
