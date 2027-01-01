import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/invoice_return_office_models/invoice_return_office_jewellery_detail_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_jewellery_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_mix_detail_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_mix_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_rough_detail_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_rough_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_stock_detail_model.dart';
import '../models/invoice_return_office_models/invoice_return_office_stock_model.dart';
import '../models/login.dart';
import '../models/party.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import '../utills/app_permissions.dart';
import '../utills/print_full_json.dart';

class InvoiceReturnOfficeProvider extends ChangeNotifier {
  InvoiceReturnOfficeProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared() {
    searchController.addListener(_applySearch);
    _bootstrap();
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;
  final TextEditingController searchController = TextEditingController();

  static const int pageSize = 10;
  static const String listFormType = 'OFFICE';
  static const String partyFormType = 'Sales Invoice';

  static const List<String> deliveredStatusOptions = [
    'ALL',
    'PENDING',
    'DELIVERED',
  ];

  List<InvoiceReturnOfficeStockItem> _items = [];
  List<InvoiceReturnOfficeStockItem> _filtered = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _pageNum = 0;
  bool _hasMore = true;
  String _selectedDeliveredStatus = 'PENDING';

  List<InvoiceReturnOfficeStockItem> get items => List.unmodifiable(_filtered);
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  bool get hasMore => _hasMore;
  String? get error => _error;
  String get selectedDeliveredStatus => _selectedDeliveredStatus;

  List<Party> _parties = [];
  Party? _selectedParty;
  bool _isPartiesLoading = false;
  String? _partiesError;

  List<Party> get parties => List.unmodifiable(_parties);
  Party? get selectedParty => _selectedParty;
  bool get isPartiesLoading => _isPartiesLoading;
  String? get partiesError => _partiesError;

  String get deliveredStatusForApi =>
      _selectedDeliveredStatus == 'ALL' ? '' : _selectedDeliveredStatus;

  int get summaryCount => _filtered.length;
  double get summaryAmt => _filtered.fold(0.0, (s, e) => s + e.totalAmt);
  double get summaryCts => _filtered.fold(0.0, (s, e) => s + e.totalCarat);
  double get summaryAvgRate => _filtered.isEmpty
      ? 0
      : _filtered.fold(0.0, (s, e) => s + e.pricePerCts) / _filtered.length;

  String _activeModule = AppPermissions.moduleStock;
  String get activeModule => _activeModule;
  bool get isJewellery => _activeModule == AppPermissions.moduleJewellery;
  bool get isMix => _activeModule == AppPermissions.moduleMix;
  bool get isRough => _activeModule == AppPermissions.moduleRough;

  List<InvoiceReturnOfficeJewelleryItem> _jewelleryItems = [];
  List<InvoiceReturnOfficeJewelleryItem> _filteredJewellery = [];
  bool _isJewelleryLoading = false;
  bool _isJewelleryLoadingMore = false;
  String? _jewelleryError;
  int _jewelleryPageNum = 0;
  bool _jewelleryHasMore = true;

  List<InvoiceReturnOfficeJewelleryItem> get jewelleryItems =>
      List.unmodifiable(_filteredJewellery);
  bool get isJewelleryLoading => _isJewelleryLoading;
  bool get isJewelleryLoadingMore => _isJewelleryLoadingMore;
  bool get jewelleryHasMore => _jewelleryHasMore;
  String? get jewelleryError => _jewelleryError;

  double get jewelleryTotalAmt =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.totalAmt);
  double get jewelleryMetalWeight =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.totalMetalWeight);
  double get jewelleryStoneWeight =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.totalStoneWeight);

  List<InvoiceReturnOfficeMixItem> _mixItems = [];
  List<InvoiceReturnOfficeMixItem> _filteredMix = [];
  bool _isMixLoading = false;
  bool _isMixLoadingMore = false;
  String? _mixError;
  int _mixPageNum = 0;
  bool _mixHasMore = true;

  List<InvoiceReturnOfficeMixItem> get mixItems => List.unmodifiable(_filteredMix);
  bool get isMixLoading => _isMixLoading;
  bool get isMixLoadingMore => _isMixLoadingMore;
  bool get mixHasMore => _mixHasMore;
  String? get mixError => _mixError;

  double get mixTotalAmt => _filteredMix.fold(0.0, (s, e) => s + e.totalAmt);
  double get mixTotalCts => _filteredMix.fold(0.0, (s, e) => s + e.totalCts);
  double get mixTotalPcs => _filteredMix.fold(0.0, (s, e) => s + e.totalPcs);
  double get mixPricePerCts =>
      mixTotalCts > 0 ? mixTotalAmt / mixTotalCts : 0;

  List<InvoiceReturnOffceRoughItem> _roughItems = [];
  List<InvoiceReturnOffceRoughItem> _filteredRough = [];
  bool _isRoughLoading = false;
  bool _isRoughLoadingMore = false;
  String? _roughError;
  int _roughPageNum = 0;
  bool _roughHasMore = true;

  List<InvoiceReturnOffceRoughItem> get roughItems =>
      List.unmodifiable(_filteredRough);
  bool get isRoughLoading => _isRoughLoading;
  bool get isRoughLoadingMore => _isRoughLoadingMore;
  bool get roughHasMore => _roughHasMore;
  String? get roughError => _roughError;

  double get roughTotalAmt =>
      _filteredRough.fold(0.0, (s, e) => s + e.totalPrice);
  double get roughTotalCts =>
      _filteredRough.fold(0.0, (s, e) => s + e.totalCts);
  double get roughTotalPcs =>
      _filteredRough.fold(0.0, (s, e) => s + e.totalPcs);
  double get roughPricePerCts =>
      roughTotalCts > 0 ? roughTotalAmt / roughTotalCts : 0;

  bool get isActiveLoading {
    if (isRough) return _isRoughLoading;
    if (isMix) return _isMixLoading;
    if (isJewellery) return _isJewelleryLoading;
    return _isLoading;
  }

  bool get isActiveLoadingMore {
    if (isRough) return _isRoughLoadingMore;
    if (isMix) return _isMixLoadingMore;
    if (isJewellery) return _isJewelleryLoadingMore;
    return _isLoadingMore;
  }

  bool get activeHasMore {
    if (isRough) return _roughHasMore;
    if (isMix) return _mixHasMore;
    if (isJewellery) return _jewelleryHasMore;
    return _hasMore;
  }

  int get activeCount {
    if (isRough) return _filteredRough.length;
    if (isMix) return _filteredMix.length;
    if (isJewellery) return _filteredJewellery.length;
    return _filtered.length;
  }

  Future<void> _bootstrap() async {
    await loadParties();
    await loadStock();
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

  Future<void> loadParties() async {
    _isPartiesLoading = true;
    _partiesError = null;
    notifyListeners();
    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _partiesError = loginUser == null
            ? 'Login session not found. Please login again.'
            : 'Product id not found.';
        _parties = [];
        return;
      }
      final requestBody = {
        'login': loginUser.toJson(),
        'FormType': partyFormType,
        'Product_ID': productId,
      };
      print('========== get-PartyList-Form-Wise REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestBody)..remove('login'),
        ),
      );
      final response = await apiService.postRequest(
        ApiConstants.getPartyListFormWise,
        data: requestBody,
      );
      final raw = response.data;
      printFullJson('get-PartyList-Form-Wise RESPONSE', raw);
      if (raw is! Map) {
        _partiesError = 'Invalid response from server';
        _parties = [];
        return;
      }
      final parsed = PartyListResponse.fromJson(Map<String, dynamic>.from(raw));
      if (!parsed.isPartyListSuccess) {
        _partiesError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load parties');
        _parties = [];
        return;
      }
      _parties =
          parsed.rows.where((party) => party.displayName.isNotEmpty).toList();
      _partiesError = _parties.isEmpty ? 'No parties found' : null;
    } catch (_) {
      _partiesError = 'Unable to load parties. Please try again.';
      _parties = [];
    } finally {
      _isPartiesLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadStock({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isLoading) return;
      _pageNum = 0;
      _hasMore = true;
      _error = null;
      if (!silent) {
        _isLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore || _isLoading || _isLoadingMore) return;
      _isLoadingMore = true;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _error = loginUser == null
            ? 'Login session not found. Please login again.'
            : 'Product id not found.';
        if (reset) _clear();
        return;
      }

      final requestPage = reset ? 0 : _pageNum + 1;
      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Type': 1,
          'Tran_No': '',
          'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
          'DeliveredStatus': deliveredStatusForApi,
          'FormType': listFormType,
          'PageSize': pageSize,
          'PageNum': requestPage,
        },
        'Product_ID': productId,
      };

      if (requestPage == 0) {
        print('========== get-Sale-Return-Delivery OFFICE REQUEST ==========');
        print(
          const JsonEncoder.withIndent('  ').convert(
            Map<String, dynamic>.from(requestData)..remove('login'),
          ),
        );
      }

      final response = await apiService.postRequest(
        ApiConstants.getSaleReturnDelivery,
        data: requestData,
      );
      final raw = response.data;
      if (requestPage == 0) {
        printFullJson('get-Sale-Return-Delivery OFFICE RESPONSE', raw);
      }

      if (raw is! Map) {
        _error = 'Invalid response from server';
        if (reset) _clear();
        return;
      }

      final parsed = InvoiceReturnOfficeStockResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!parsed.isListSuccess) {
        _error = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load invoice office returns');
        if (reset) _clear();
        return;
      }

      final rows = parsed.result;
      var added = 0;
      if (reset) {
        _items = List.of(rows);
        added = rows.length;
      } else {
        final ids = _items.map((e) => e.saleReturnInvoiceId).toSet();
        for (final row in rows) {
          if (ids.add(row.saleReturnInvoiceId)) {
            _items.add(row);
            added++;
          }
        }
      }
      _pageNum = requestPage;
      _hasMore = rows.isNotEmpty && added > 0 && rows.length >= pageSize;
      _applySearch();
    } catch (e) {
      debugPrint('Invoice office return list ERROR: $e');
      _error = 'Unable to load invoice office returns. Please try again.';
      if (reset) _clear();
    } finally {
      _isLoading = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  Future<void> loadMore() => loadStock(reset: false);

  Future<List<InvoiceReturnOfficeStockDetailItem>> loadStockDetail(
    String saleReturnNo,
  ) async {
    final tranNo = saleReturnNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Sale return number is required');
    }

    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }
    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': {
        'Type': 2,
        'Tran_No': tranNo,
        'PartyIDs': '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': listFormType,
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };
    print(
      '========== get-Sale-Return-Delivery OFFICE (DETAIL) REQUEST ==========',
    );
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );

    final response = await apiService.postRequest(
      ApiConstants.getSaleReturnDelivery,
      data: requestData,
    );
    final raw = response.data;
    printFullJson('get-Sale-Return-Delivery OFFICE (DETAIL) RESPONSE', raw);

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }
    final parsed = InvoiceReturnOfficeStockDetailResponse.fromJson(
      Map<String, dynamic>.from(raw),
    );
    if (!parsed.isListSuccess) {
      throw StateError(
        parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load invoice office return details'),
      );
    }
    return parsed.result;
  }

  Future<void> setActiveModule(String moduleId) async {
    if (_activeModule == moduleId) return;
    _activeModule = moduleId;
    _selectedParty = null;
    _selectedDeliveredStatus = 'PENDING';
    searchController.clear();
    notifyListeners();
    if (isRough) {
      await loadRough();
    } else if (isMix) {
      await loadMix();
    } else if (isJewellery) {
      await loadJewellery();
    } else {
      await loadStock();
    }
  }

  Future<void> refreshActive({bool silent = false}) {
    if (isRough) return loadRough(silent: silent);
    if (isMix) return loadMix(silent: silent);
    if (isJewellery) return loadJewellery(silent: silent);
    return loadStock(reset: true, silent: silent);
  }

  Future<void> loadMoreActive() {
    if (isRough) return loadRough(reset: false);
    if (isMix) return loadMix(reset: false);
    if (isJewellery) return loadJewellery(reset: false);
    return loadStock(reset: false);
  }

  Future<void> loadJewellery({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isJewelleryLoading) return;
      _jewelleryPageNum = 0;
      _jewelleryHasMore = true;
      _jewelleryError = null;
      if (!silent) {
        _isJewelleryLoading = true;
        notifyListeners();
      }
    } else {
      if (!_jewelleryHasMore ||
          _isJewelleryLoading ||
          _isJewelleryLoadingMore) {
        return;
      }
      _isJewelleryLoadingMore = true;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _jewelleryError = loginUser == null
            ? 'Login session not found. Please login again.'
            : 'Product id not found.';
        if (reset) _clearJewellery();
        return;
      }

      final requestPage = reset ? 0 : _jewelleryPageNum + 1;
      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Type': 1,
          'Tran_No': '',
          'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
          'DeliveredStatus': deliveredStatusForApi,
          'FormType': listFormType,
          'PageSize': pageSize,
          'PageNum': requestPage,
        },
        'Product_ID': productId,
      };

      if (requestPage == 0) {
        print(
          '========== get-Jewellery-Sale_Return-Delivery OFFICE REQUEST ==========',
        );
        print(
          const JsonEncoder.withIndent('  ').convert(
            Map<String, dynamic>.from(requestData)..remove('login'),
          ),
        );
      }

      final response = await apiService.postRequest(
        ApiConstants.getJewellerySaleReturnDelivery,
        data: requestData,
      );
      final raw = response.data;
      if (requestPage == 0) {
        printFullJson(
          'get-Jewellery-Sale_Return-Delivery OFFICE RESPONSE',
          raw,
        );
      }

      if (raw is! Map) {
        _jewelleryError = 'Invalid response from server';
        if (reset) _clearJewellery();
        return;
      }

      final parsed = InvoiceReturnOfficeJewelleryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!parsed.isListSuccess) {
        _jewelleryError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load jewellery invoice office returns');
        if (reset) _clearJewellery();
        return;
      }

      final rows = parsed.result;
      var added = 0;
      if (reset) {
        _jewelleryItems = List.of(rows);
        added = rows.length;
      } else {
        final ids = _jewelleryItems.map((e) => e.saleReturnInvoiceId).toSet();
        for (final row in rows) {
          if (ids.add(row.saleReturnInvoiceId)) {
            _jewelleryItems.add(row);
            added++;
          }
        }
      }
      _jewelleryPageNum = requestPage;
      _jewelleryHasMore =
          rows.isNotEmpty && added > 0 && rows.length >= pageSize;
      _applySearch();
    } catch (e) {
      debugPrint('Jewellery invoice office return list ERROR: $e');
      _jewelleryError =
          'Unable to load jewellery invoice office returns. Please try again.';
      if (reset) _clearJewellery();
    } finally {
      _isJewelleryLoading = false;
      _isJewelleryLoadingMore = false;
      notifyListeners();
    }
  }

  void _clearJewellery() {
    _jewelleryItems = [];
    _filteredJewellery = [];
    _jewelleryPageNum = 0;
    _jewelleryHasMore = false;
  }

  Future<List<InvoiceReturnOfficeJewelleryDetailItem>> loadJewelleryDetail(
    String saleReturnNo,
  ) async {
    final tranNo = saleReturnNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Sale return number is required');
    }

    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }
    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': {
        'Type': 2,
        'Tran_No': tranNo,
        'PartyIDs': '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': listFormType,
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };
    print(
      '========== get-Jewellery-Sale_Return-Delivery OFFICE (DETAIL) REQUEST ==========',
    );
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );

    final response = await apiService.postRequest(
      ApiConstants.getJewellerySaleReturnDelivery,
      data: requestData,
    );
    final raw = response.data;
    printFullJson(
      'get-Jewellery-Sale_Return-Delivery OFFICE (DETAIL) RESPONSE',
      raw,
    );

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }
    final parsed = InvoiceReturnOfficeJewelleryDetailResponse.fromJson(
      Map<String, dynamic>.from(raw),
    );
    if (!parsed.isListSuccess) {
      throw StateError(
        parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load jewellery invoice office return details'),
      );
    }
    return parsed.result;
  }

  Future<void> loadMix({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isMixLoading) return;
      _mixPageNum = 0;
      _mixHasMore = true;
      _mixError = null;
      if (!silent) {
        _isMixLoading = true;
        notifyListeners();
      }
    } else {
      if (!_mixHasMore || _isMixLoading || _isMixLoadingMore) return;
      _isMixLoadingMore = true;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _mixError = loginUser == null
            ? 'Login session not found. Please login again.'
            : 'Product id not found.';
        if (reset) _clearMix();
        return;
      }

      final requestPage = reset ? 0 : _mixPageNum + 1;
      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Type': 1,
          'Tran_No': '',
          'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
          'DeliveredStatus': deliveredStatusForApi,
          'FormType': listFormType,
          'PageSize': pageSize,
          'PageNum': requestPage,
        },
        'Product_ID': productId,
      };

      if (requestPage == 0) {
        print(
          '========== get-Mix-Invoice-Return-Delivery OFFICE REQUEST ==========',
        );
        print(
          const JsonEncoder.withIndent('  ').convert(
            Map<String, dynamic>.from(requestData)..remove('login'),
          ),
        );
      }

      final response = await apiService.postRequest(
        ApiConstants.getMixInvoiceReturnDelivery,
        data: requestData,
      );
      final raw = response.data;
      if (requestPage == 0) {
        printFullJson('get-Mix-Invoice-Return-Delivery OFFICE RESPONSE', raw);
      }

      if (raw is! Map) {
        _mixError = 'Invalid response from server';
        if (reset) _clearMix();
        return;
      }

      final parsed = InvoiceReturnOfficeMixResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!parsed.isListSuccess) {
        _mixError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load mix invoice office returns');
        if (reset) _clearMix();
        return;
      }

      final rows = parsed.result;
      var added = 0;
      if (reset) {
        _mixItems = List.of(rows);
        added = rows.length;
      } else {
        final ids = _mixItems.map((e) => e.returnId).toSet();
        for (final row in rows) {
          if (ids.add(row.returnId)) {
            _mixItems.add(row);
            added++;
          }
        }
      }
      _mixPageNum = requestPage;
      _mixHasMore = rows.isNotEmpty && added > 0 && rows.length >= pageSize;
      _applySearch();
    } catch (e) {
      debugPrint('Mix invoice office return list ERROR: $e');
      _mixError = 'Unable to load mix invoice office returns. Please try again.';
      if (reset) _clearMix();
    } finally {
      _isMixLoading = false;
      _isMixLoadingMore = false;
      notifyListeners();
    }
  }

  void _clearMix() {
    _mixItems = [];
    _filteredMix = [];
    _mixPageNum = 0;
    _mixHasMore = false;
  }

  Future<List<InvoiceReturnOfficeMixDetailItem>> loadMixDetail(
    String invoiceNo,
  ) async {
    final tranNo = invoiceNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Sale return number is required');
    }

    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }
    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': {
        'Type': 2,
        'Tran_No': tranNo,
        'PartyIDs': '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': listFormType,
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };
    print(
      '========== get-Mix-Invoice-Return-Delivery OFFICE (DETAIL) REQUEST ==========',
    );
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );

    final response = await apiService.postRequest(
      ApiConstants.getMixInvoiceReturnDelivery,
      data: requestData,
    );
    final raw = response.data;
    printFullJson(
      'get-Mix-Invoice-Return-Delivery OFFICE (DETAIL) RESPONSE',
      raw,
    );

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }
    final parsed = InvoiceReturnOfficeMixDetailResponse.fromJson(
      Map<String, dynamic>.from(raw),
    );
    if (!parsed.isListSuccess) {
      throw StateError(
        parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load mix invoice office return details'),
      );
    }
    return parsed.result;
  }

  Future<void> loadRough({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isRoughLoading) return;
      _roughPageNum = 0;
      _roughHasMore = true;
      _roughError = null;
      if (!silent) {
        _isRoughLoading = true;
        notifyListeners();
      }
    } else {
      if (!_roughHasMore || _isRoughLoading || _isRoughLoadingMore) return;
      _isRoughLoadingMore = true;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _roughError = loginUser == null
            ? 'Login session not found. Please login again.'
            : 'Product id not found.';
        if (reset) _clearRough();
        return;
      }

      final requestPage = reset ? 0 : _roughPageNum + 1;
      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Type': 1,
          'Tran_No': '',
          'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
          'DeliveredStatus': deliveredStatusForApi,
          'FormType': listFormType,
          'PageSize': pageSize,
          'PageNum': requestPage,
        },
        'Product_ID': productId,
      };

      if (requestPage == 0) {
        print(
          '========== get-Rough-Invoice-Return-Delivery OFFICE REQUEST ==========',
        );
        print(
          const JsonEncoder.withIndent('  ').convert(
            Map<String, dynamic>.from(requestData)..remove('login'),
          ),
        );
      }

      final response = await apiService.postRequest(
        ApiConstants.getRoughInvoiceReturnDelivery,
        data: requestData,
      );
      final raw = response.data;
      if (requestPage == 0) {
        printFullJson(
          'get-Rough-Invoice-Return-Delivery OFFICE RESPONSE',
          raw,
        );
      }

      if (raw is! Map) {
        _roughError = 'Invalid response from server';
        if (reset) _clearRough();
        return;
      }

      final parsed = InvoiceReturnOfficeRoughResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!parsed.isListSuccess) {
        _roughError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load rough invoice office returns');
        if (reset) _clearRough();
        return;
      }

      final rows = parsed.result;
      var added = 0;
      if (reset) {
        _roughItems = List.of(rows);
        added = rows.length;
      } else {
        final ids = _roughItems.map((e) => e.salesReturnId).toSet();
        for (final row in rows) {
          if (ids.add(row.salesReturnId)) {
            _roughItems.add(row);
            added++;
          }
        }
      }
      _roughPageNum = requestPage;
      _roughHasMore = rows.isNotEmpty && added > 0 && rows.length >= pageSize;
      _applySearch();
    } catch (e) {
      debugPrint('Rough invoice office return list ERROR: $e');
      _roughError =
          'Unable to load rough invoice office returns. Please try again.';
      if (reset) _clearRough();
    } finally {
      _isRoughLoading = false;
      _isRoughLoadingMore = false;
      notifyListeners();
    }
  }

  void _clearRough() {
    _roughItems = [];
    _filteredRough = [];
    _roughPageNum = 0;
    _roughHasMore = false;
  }

  Future<List<InvoiceReturnOfficeRoughDetailItem>> loadRoughDetail(
    String salesReturnNo,
  ) async {
    final tranNo = salesReturnNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Sale return number is required');
    }

    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }
    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': {
        'Type': 2,
        'Tran_No': tranNo,
        'PartyIDs': '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': listFormType,
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };
    print(
      '========== get-Rough-Invoice-Return-Delivery OFFICE (DETAIL) REQUEST ==========',
    );
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );

    final response = await apiService.postRequest(
      ApiConstants.getRoughInvoiceReturnDelivery,
      data: requestData,
    );
    final raw = response.data;
    printFullJson(
      'get-Rough-Invoice-Return-Delivery OFFICE (DETAIL) RESPONSE',
      raw,
    );

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }
    final parsed = InvoiceReturnOfficeRoughDetailResponse.fromJson(
      Map<String, dynamic>.from(raw),
    );
    if (!parsed.isListSuccess) {
      throw StateError(
        parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load rough invoice office return details'),
      );
    }
    return parsed.result;
  }

  Future<void> selectParty(Party? party) async {
    _selectedParty = party;
    notifyListeners();
    await refreshActive();
  }

  Future<void> selectDeliveredStatus(String status) async {
    final normalized = status.trim().toUpperCase();
    if (!deliveredStatusOptions.contains(normalized)) return;
    if (_selectedDeliveredStatus == normalized) return;
    _selectedDeliveredStatus = normalized;
    notifyListeners();
    await refreshActive();
  }

  void _clear() {
    _items = [];
    _filtered = [];
    _pageNum = 0;
    _hasMore = false;
  }

  void _applySearch() {
    final q = searchController.text.trim().toLowerCase();
    _filtered = q.isEmpty
        ? List.of(_items)
        : _items
            .where(
              (e) =>
                  e.saleReturnInvoiceNo.toLowerCase().contains(q) ||
                  e.partyName.toLowerCase().contains(q) ||
                  e.entryBy.toLowerCase().contains(q),
            )
            .toList();
    _filteredJewellery = q.isEmpty
        ? List.of(_jewelleryItems)
        : _jewelleryItems
            .where(
              (e) =>
                  e.saleReturnInvoiceNo.toLowerCase().contains(q) ||
                  e.partyName.toLowerCase().contains(q) ||
                  e.entryBy.toLowerCase().contains(q),
            )
            .toList();
    _filteredMix = q.isEmpty
        ? List.of(_mixItems)
        : _mixItems
            .where(
              (e) =>
                  e.invoiceNo.toLowerCase().contains(q) ||
                  e.partyName.toLowerCase().contains(q) ||
                  e.entryBy.toLowerCase().contains(q),
            )
            .toList();
    _filteredRough = q.isEmpty
        ? List.of(_roughItems)
        : _roughItems
            .where(
              (e) =>
                  e.salesReturnNo.toLowerCase().contains(q) ||
                  e.partyName.toLowerCase().contains(q) ||
                  e.entryBy.toLowerCase().contains(q),
            )
            .toList();
    notifyListeners();
  }

  @override
  void dispose() {
    searchController
      ..removeListener(_applySearch)
      ..dispose();
    super.dispose();
  }
}
