import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/delivery_jewellery_invoice_model.dart';
import '../models/delivery_mix_invoice_model.dart';
import '../models/delivery_rough_invoice_model.dart';
import '../models/invoice.dart';
import '../models/login.dart';
import '../models/party.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import '../utills/app_permissions.dart';
import '../utills/print_full_json.dart';

class InvoiceOfficeDeliveryProvider extends ChangeNotifier {
  InvoiceOfficeDeliveryProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
    bool bootstrap = true,
    String initialDeliveredStatus = 'PENDING',
  }) : apiService = apiService ?? ApiService.shared(),
       _defaultDeliveredStatus =
           _normalizeDeliveredStatus(initialDeliveredStatus),
       _selectedDeliveredStatus =
           _normalizeDeliveredStatus(initialDeliveredStatus) {
    searchController.addListener(_filterInvoices);
    if (bootstrap) {
      _bootstrap();
    }
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;
ScrollController cOntroller = ScrollController();
  final TextEditingController searchController = TextEditingController();
  List<Invoice> _invoices = [];
  List<Invoice> _filteredInvoices = [];

  bool _isPartiesLoading = false;
  bool _isInvoicesLoading = false;
  bool _isLoadingMore = false;
  bool _isSilentRefreshing = false;
  String? _partiesError;
  String? _invoicesError;
  List<Party> _parties = [];
  Party? _selectedParty;
  final String _defaultDeliveredStatus;
  String _selectedDeliveredStatus;  int _totalCount = 0;
  double _totalPcs = 0;
  double _totalRate = 0;
  double _totalAmt = 0;
  double _totalCts = 0;
  int _pageNum = 0;
  bool _hasMore = true;

  static const int pageSize = 10;
  static const String listFormType = 'OFFICE';
  /// Party list form-wise API (`get-PartyList-Form-Wise`).
  /// Swagger / SP expects exact value: "Sales Invoice".
  static const String partyFormType = 'Sales Invoice';

  static const List<String> deliveredStatusOptions = [
    'ALL',
    'PENDING',
    'DELIVERED',
  ];

  List<Invoice> get invoices => List.unmodifiable(_filteredInvoices);
  int get totalInvoices => _totalCount > 0 ? _totalCount : _invoices.length;
  double get totalPcs => _totalPcs;
  double get totalRate => _totalRate;
  double get totalAmt => _totalAmt;
  double get totalCts => _totalCts;
  int get totalCount => _totalCount;
  int get pageNum => _pageNum;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;
  int get pendingInvoices => _invoices
      .where((invoice) => invoice.status == InvoiceStatus.pending)
      .length;
  int get paidInvoices =>
      _invoices.where((invoice) => invoice.status == InvoiceStatus.paid).length;

  bool get isPartiesLoading => _isPartiesLoading;
  bool get isInvoicesLoading => _isInvoicesLoading;
  bool get isBusy => _isPartiesLoading || _isInvoicesLoading;
  String? get partiesError => _partiesError;
  String? get invoicesError => _invoicesError;
  List<Party> get parties => List.unmodifiable(_parties);
  Party? get selectedParty => _selectedParty;
  String get selectedDeliveredStatus => _selectedDeliveredStatus;
  String get deliveredStatusForApi =>
      _selectedDeliveredStatus == 'ALL' ? '' : _selectedDeliveredStatus;

  // ---- Module tabs (Stock / Jewellery / Mix / Rough) ----
  String _activeModule = AppPermissions.moduleStock;
  List<Invoice> _jewelleryInvoices = [];
  List<Invoice> _filteredJewellery = [];
  bool _isJewelleryLoading = false;
  String? _jewelleryError;

  List<Invoice> _mixInvoices = [];
  List<Invoice> _filteredMix = [];
  bool _isMixLoading = false;
  String? _mixError;

  List<Invoice> _roughInvoices = [];
  List<Invoice> _filteredRough = [];
  bool _isRoughLoading = false;
  String? _roughError;

  String get activeModule => _activeModule;
  bool get isJewellery => _activeModule == AppPermissions.moduleJewellery;
  bool get isMix => _activeModule == AppPermissions.moduleMix;
  bool get isRough => _activeModule == AppPermissions.moduleRough;
  List<Invoice> get jewelleryInvoices => List.unmodifiable(_filteredJewellery);
  bool get isJewelleryLoading => _isJewelleryLoading;
  String? get jewelleryError => _jewelleryError;
  List<Invoice> get mixInvoices => List.unmodifiable(_filteredMix);
  bool get isMixLoading => _isMixLoading;
  String? get mixError => _mixError;
  List<Invoice> get roughInvoices => List.unmodifiable(_filteredRough);
  bool get isRoughLoading => _isRoughLoading;
  String? get roughError => _roughError;

  bool get isListLoading {
    if (isJewellery) return _isJewelleryLoading;
    if (isMix) return _isMixLoading;
    if (isRough) return _isRoughLoading;
    return _isInvoicesLoading;
  }

  double _moduleAmt(List<Invoice> rows) => rows.fold(
        0.0,
        (s, e) => s + (e.listGrandTotal != 0 ? e.listGrandTotal : e.grandTotal),
      );
  double _moduleCts(List<Invoice> rows) =>
      rows.fold(0.0, (s, e) => s + e.totalCarat);
  double _modulePcs(List<Invoice> rows) =>
      rows.fold(0.0, (s, e) => s + e.totalPcs);
  double _moduleMetalWeight(List<Invoice> rows) =>
      rows.fold(0.0, (s, e) => s + e.totalMetalWeight);

  int get summaryCount {
    if (isJewellery) return _filteredJewellery.length;
    if (isMix) return _filteredMix.length;
    if (isRough) return _filteredRough.length;
    return _totalCount;
  }

  double get summaryAmt {
    if (isJewellery) return _moduleAmt(_filteredJewellery);
    if (isMix) return _moduleAmt(_filteredMix);
    if (isRough) {
      return _filteredRough.fold(0.0, (s, e) => s + e.totalPrice);
    }
    return _totalAmt;
  }

  double get summaryCts {
    if (isJewellery) return _moduleCts(_filteredJewellery);
    if (isMix) return _moduleCts(_filteredMix);
    if (isRough) return _moduleCts(_filteredRough);
    return _totalCts;
  }

  double get summaryPcs {
    if (isMix) return _modulePcs(_filteredMix);
    if (isRough) return _modulePcs(_filteredRough);
    return _totalPcs;
  }

  double get summaryMetalWeight =>
      isJewellery ? _moduleMetalWeight(_filteredJewellery) : 0;
  double get summaryStoneWeight => isJewellery
      ? _filteredJewellery.fold(0.0, (s, e) => s + e.totalStoneWeight)
      : summaryCts;

  double get summaryAvgRate {
    final cts = summaryCts;
    if (isJewellery || isMix || isRough) {
      return cts > 0 ? summaryAmt / cts : 0;
    }
    return _totalRate;
  }

  double get summaryPricePerCts {
    if (isMix) {
      return _weightedPricePerCts(
        _filteredMix,
        (e) => e.pricePerCts,
        (e) => e.totalCarat,
      );
    }
    if (isRough) {
      return _weightedPricePerCts(
        _filteredRough,
        (e) => e.pricePerCts,
        (e) => e.totalCarat,
      );
    }
    return 0;
  }

  Future<void> setActiveModule(String moduleId) async {
    if (_activeModule == moduleId) return;
    _activeModule = moduleId;
    _selectedParty = null;
    _selectedDeliveredStatus = _defaultDeliveredStatus;
    searchController.clear();
    notifyListeners();

    if (moduleId == AppPermissions.moduleJewellery) {
      await loadJewellery();
      return;
    }
    if (moduleId == AppPermissions.moduleMix) {
      await loadMix();
      return;
    }
    if (moduleId == AppPermissions.moduleRough) {
      await loadRough();
      return;
    }
    if (moduleId == AppPermissions.moduleStock) {
      await loadInvoices(reset: true);
    }
  }

  Future<void> refreshActiveList({bool silent = false}) async {
    if (isJewellery) {
      await loadJewellery(silent: silent);
    } else if (isMix) {
      await loadMix(silent: silent);
    } else if (isRough) {
      await loadRough(silent: silent);
    } else {
      await loadInvoices(reset: true, silent: silent);
    }
  }

  Future<void> _bootstrap() async {
    await loadParties();
    await loadInvoices();
  }

  LoginUser? _readSavedLoginUser() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) return null;
      final result = LoginResult.fromJson(Map<String, dynamic>.from(decoded));
      return result.login;
    } catch (_) {
      return null;
    }
  }

  Future<PartyListResponse> getPartyList({
    required LoginUser loginUser,
    required String productId,
    String groupName = '',
    String query = '',
    String filterType = '',
  }) async {
    final response = await apiService.postRequest(
      ApiConstants.getPartyList,
      data: {
        'login': loginUser.toJson(),
        'GroupName': groupName,
        'BranchID': loginUser.branchId,
        'Query': query,
        'FilterType': filterType,
        'Product_ID': productId,
        'UserID': loginUser.userId,
      },
    );

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return PartyListResponse.fromJson(raw);
    }
    if (raw is Map) {
      return PartyListResponse.fromJson(Map<String, dynamic>.from(raw));
    }

    return const PartyListResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      rows: [],
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  /// Party picker — form-wise list (`get-PartyList-Form-Wise`).
  Future<PartyListResponse> getPartyListFormWise({
    required LoginUser loginUser,
    required String productId,
    String formType = partyFormType,
  }) async {
    final requestBody = {
      'login': loginUser.toJson(),
      'FormType': formType,
      'Product_ID': productId,
    };

    print('========== get-PartyList-Form-Wise REQUEST ==========');
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestBody)..remove('login'),
      ),
    );
    print('=====================================================');

    final response = await apiService.postRequest(
      ApiConstants.getPartyListFormWise,
      data: requestBody,
    );

    final raw = response.data;
    printFullJson('get-PartyList-Form-Wise RESPONSE', raw);

    if (raw is Map<String, dynamic>) {
      return PartyListResponse.fromJson(raw);
    }
    if (raw is Map) {
      return PartyListResponse.fromJson(Map<String, dynamic>.from(raw));
    }

    return const PartyListResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      rows: [],
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  Future<InvoiceSummaryResponse> getSaleInvoiceDelivery({
    required LoginUser loginUser,
    required String productId,
    String partyIds = '',
    String tranNo = '',
    int type = 1,
    String deliveredStatus = 'PENDING',
    String formType = listFormType,
    int? pageNum,
    int? pageSize,
  }) async {
    final filters = <String, dynamic>{
      'Type': type,
      'Tran_No': tranNo,
      'PartyIDs': partyIds,
      'FormType': formType,
      'DeliveredStatus': deliveredStatus,
    };

    // Pagination only for list (Type=1), not detail (Type=2).
    if (type == 1) {
      filters['FormType'] = formType;
      filters['PageSize'] = pageSize ?? InvoiceOfficeDeliveryProvider.pageSize;
      filters['PageNum'] = pageNum ?? 0;
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': filters,
      'Product_ID': productId,
    };

    // Skip heavy JSON dumps on pagination pages — they jank the scroll thread.
    final logVerbose = type != 1 || (pageNum ?? 0) == 0;
    if (logVerbose) {
      print('========== get-Sale-Invoice-Delivery REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestData)..remove('login'),
        ),
      );
      print('======================================================');
    } else {
      debugPrint(
        'get-Sale-Invoice-Delivery page=${pageNum ?? 0} '
        'size=${pageSize ?? InvoiceOfficeDeliveryProvider.pageSize}',
      );
    }

    final response = await apiService.postRequest(
      ApiConstants.getSaleInvoiceDelivery,
      data: requestData,
    );

    final raw = response.data;
    if (logVerbose) {
      printFullJson('get-Sale-Invoice-Delivery RESPONSE', raw);
    }

    if (raw is Map<String, dynamic>) {
      return InvoiceSummaryResponse.fromJson(raw);
    }
    if (raw is Map) {
      return InvoiceSummaryResponse.fromJson(Map<String, dynamic>.from(raw));
    }

    return const InvoiceSummaryResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      rows: [],
      totalPcs: 0,
      totalCts: 0,
      totalRate: 0,
      totalAmt: 0,
      totalCount: 0,
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  Future<void> loadParties({String query = ''}) async {
    _isPartiesLoading = true;
    _partiesError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _partiesError = 'Login session not found. Please login again.';
        _isPartiesLoading = false;
        notifyListeners();
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _partiesError = 'Product id not found.';
        _isPartiesLoading = false;
        notifyListeners();
        return;
      }

      final response = await getPartyListFormWise(
        loginUser: loginUser,
        productId: productId,
        formType: partyFormType,
      );

      if (!response.isPartyListSuccess) {
        _partiesError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                  ? response.message
                  : 'Unable to load parties');
        _parties = [];
        _isPartiesLoading = false;
        notifyListeners();
        return;
      }

      _parties = response.rows
          .where((party) => party.displayName.isNotEmpty)
          .toList();

      print(
        'Party list parsed → rawRows=${response.rows.length}, '
        'withName=${_parties.length}',
      );

      if (_parties.isEmpty) {
        _partiesError = 'No parties found';
      } else {
        _partiesError = null;
      }

      _isPartiesLoading = false;
      notifyListeners();
    } catch (_) {
      _partiesError = 'Unable to load parties. Please try again.';
      _parties = [];
      _isPartiesLoading = false;
      notifyListeners();
    }
  }

  void _clearInvoiceSummary() {
    _invoices = [];
    _filteredInvoices = [];
    _totalCount = 0;
    _totalPcs = 0;
    _totalRate = 0;
    _totalAmt = 0;
    _totalCts = 0;
    _pageNum = 0;
    _hasMore = true;
  }

  Future<void> loadInvoices({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isInvoicesLoading || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _invoicesError = null;
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        _isInvoicesLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore ||
          _isInvoicesLoading ||
          _isLoadingMore ||
          _isSilentRefreshing) {
        return;
      }
      // Show bottom pagination loader (notify after flag so UI updates).
      _isLoadingMore = true;
      _invoicesError = null;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _invoicesError = 'Login session not found. Please login again.';
        if (reset && !silent) _clearInvoiceSummary();
        _isInvoicesLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _invoicesError = 'Product id not found.';
        if (reset && !silent) _clearInvoiceSummary();
        _isInvoicesLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      // Page index: 0, 1, 2... (scroll load-more → page + 1)
      final requestPage = reset ? 0 : _pageNum + 1;
      final partyIds = _selectedParty?.ledgerId.toString() ?? '';
      debugPrint(
        'Invoice office delivery filter → Type=1, PartyIDs=$partyIds, '
        'DeliveredStatus=$deliveredStatusForApi, '
        'PageNum=$requestPage, PageSize=$pageSize, '
        'party=${_selectedParty?.displayName ?? 'All'}',
      );

      final response = await getSaleInvoiceDelivery(
        loginUser: loginUser,
        productId: productId,
        partyIds: partyIds,
        type: 1,
        tranNo: '',
        deliveredStatus: deliveredStatusForApi,
        formType: listFormType,
        pageNum: requestPage,
        pageSize: pageSize,
      );

      if (!response.isInvoiceListSuccess) {
        _invoicesError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                  ? response.message
                  : 'Unable to load invoices');
        if (reset && !silent) _clearInvoiceSummary();
        _isInvoicesLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final rows = response.rows;
      var addedCount = 0;
      if (reset) {
        _invoices = rows;
        addedCount = rows.length;
      } else {
        final existingIds = _invoices.map((i) => i.invoiceId).toSet();
        for (final invoice in rows) {
          if (!existingIds.contains(invoice.invoiceId)) {
            _invoices.add(invoice);
            addedCount++;
          }
        }
      }

      _pageNum = requestPage;
      _totalPcs = response.totalPcs;
      _totalRate = response.totalRate;
      _totalAmt = response.totalAmt;
      _totalCts = response.totalCts;
      final apiTotalCount = response.totalCount;
      _totalCount = apiTotalCount > 0 ? apiTotalCount : _invoices.length;
      // Stop when: short page, no new rows (duplicates), or reached api total.
      _hasMore = rows.isNotEmpty &&
          addedCount > 0 &&
          rows.length >= pageSize &&
          (apiTotalCount <= 0 || _invoices.length < apiTotalCount);
      _applyInvoiceFilter(notify: false);

      debugPrint(
        'Invoice office list loaded → page=$_pageNum, pageRows=${rows.length}, '
        'added=$addedCount, totalLoaded=${_invoices.length}, '
        'apiTotal=$apiTotalCount, hasMore=$_hasMore',
      );

      _isInvoicesLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    } catch (error) {
      debugPrint('Invoice office list ERROR: $error');
      _invoicesError = 'Unable to load invoices. Please try again.';
      if (reset && !silent) _clearInvoiceSummary();
      _isInvoicesLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreInvoices() => loadInvoices(reset: false);

  Future<List<InvoiceItem>> loadInvoiceItems(String invoiceNumber) async {
    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }

    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    debugPrint(
      'Invoice office detail filter → Type=2, Tran_No=$invoiceNumber, '
      'Product_ID=$productId',
    );

    final response = await getSaleInvoiceDelivery(
      loginUser: loginUser,
      productId: productId,
      type: 2,
      tranNo: invoiceNumber,
      deliveredStatus: deliveredStatusForApi,
    );

    if (!response.isInvoiceListSuccess) {
      throw StateError(
        response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                ? response.message
                : 'Unable to load diamond details'),
      );
    }

    final items = <InvoiceItem>[];
    for (final invoice in response.rows) {
      items.addAll(invoice.items);
    }

    debugPrint(
      'Invoice office items loaded → invoice=$invoiceNumber, count=${items.length}',
    );
    return items;
  }

  Future<void> selectParty(Party? party) async {
    _selectedParty = party;
    notifyListeners();
    await refreshActiveList();
  }

  Future<void> selectDeliveredStatus(String status) async {
    final normalized = status.trim().toUpperCase();
    if (!deliveredStatusOptions.contains(normalized)) return;
    if (_selectedDeliveredStatus == normalized) return;
    _selectedDeliveredStatus = normalized;
    notifyListeners();
    await refreshActiveList();
  }

  /// Map an invoice card status to list filter value for Type=2 detail calls.
  static String deliveredStatusFromInvoice(Invoice invoice) {
    final raw = invoice.orderStatusRaw.trim().toUpperCase();
    if (raw.contains('DELIVERED') ||
        raw.contains('DISPATCH') ||
        raw == 'RETURN') {
      return 'DELIVERED';
    }
    if (raw.contains('PENDING')) return 'PENDING';
    return invoice.status == InvoiceStatus.paid ? 'DELIVERED' : 'PENDING';
  }

  static String _normalizeDeliveredStatus(String status) {
    final normalized = status.trim().toUpperCase();
    if (deliveredStatusOptions.contains(normalized)) return normalized;
    return 'PENDING';
  }

  void _filterInvoices() => _applyInvoiceFilter(notify: true);

  void _applyInvoiceFilter({required bool notify}) {
    final query = searchController.text.trim().toLowerCase();
    bool matches(Invoice invoice) =>
        invoice.title.toLowerCase().contains(query) ||
        invoice.id.toLowerCase().contains(query) ||
        invoice.description.toLowerCase().contains(query) ||
        invoice.customerName.toLowerCase().contains(query) ||
        invoice.entryBy.toLowerCase().contains(query) ||
        invoice.billType.toLowerCase().contains(query);

    _filteredInvoices = query.isEmpty
        ? List<Invoice>.from(_invoices)
        : _invoices.where(matches).toList();

    _filteredJewellery = query.isEmpty
        ? List<Invoice>.from(_jewelleryInvoices)
        : _jewelleryInvoices.where(matches).toList();

    _filteredMix = query.isEmpty
        ? List<Invoice>.from(_mixInvoices)
        : _mixInvoices.where(matches).toList();

    _filteredRough = query.isEmpty
        ? List<Invoice>.from(_roughInvoices)
        : _roughInvoices.where(matches).toList();

    if (notify) notifyListeners();
  }

  /// Mix office list/detail uses FormType OFFICE; Rough uses blank FormType.
  static const String mixOfficeFormType = 'OFFICE';
  static const String roughOfficeFormType = 'OFFICE';

  Future<InvoiceSummaryResponse> _fetchModuleOfficeList({
    required String endpoint,
    required String logLabel,
    required String formType,
    required int pageNum,
    required int pageSize,
  }) async {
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
        'Type': 1,
        'Tran_No': '',
        'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': formType,
        'PageSize': pageSize,
        'PageNum': pageNum,
      },
      'Product_ID': productId,
    };

    final logVerbose = pageNum == 0;
    if (logVerbose) {
      print('========== $logLabel REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestData)..remove('login'),
        ),
      );
      print('=======================================');
    } else {
      debugPrint('$logLabel page=$pageNum size=$pageSize');
    }

    final response = await apiService.postRequest(endpoint, data: requestData);
    final raw = response.data;
    if (logVerbose) {
      printFullJson('$logLabel RESPONSE', raw);
    }

    if (raw is Map<String, dynamic>) {
      return InvoiceSummaryResponse.fromJson(raw, totalAmtOnly: true);
    }
    if (raw is Map) {
      return InvoiceSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
        totalAmtOnly: true,
      );
    }

    return const InvoiceSummaryResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      rows: [],
      totalPcs: 0,
      totalCts: 0,
      totalRate: 0,
      totalAmt: 0,
      totalCount: 0,
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  Future<List<Map<String, dynamic>>> _fetchModuleOfficeDetailRows({
    required String endpoint,
    required String logLabel,
    required String saleInvoiceNo,
    required String formType,
  }) async {
    final tranNo = saleInvoiceNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Invoice number is required');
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
        'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': formType,
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };

    print('========== $logLabel REQUEST ==========');
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );
    print('=======================================');

    final response = await apiService.postRequest(endpoint, data: requestData);
    final raw = response.data;
    printFullJson('$logLabel RESPONSE', raw);

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }

    final ok = raw['IsSuccess'] == true;
    if (!ok) {
      final err = '${raw['Error'] ?? ''}'.trim();
      final msg = '${raw['Message'] ?? ''}'.trim();
      throw StateError(
        raw['IsSessionExpire'] == true
            ? 'Session expired. Please login again.'
            : err.isNotEmpty
                ? err
                : (msg.isNotEmpty ? msg : 'Unable to load invoice details'),
      );
    }

    final result = raw['Result'];
    if (result is! List) return [];
    return result
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  Future<void> _loadModulePaged({
    required bool reset,
    required bool silent,
    required String endpoint,
    required String logLabel,
    required String formType,
    required bool Function() isLoading,
    required void Function(bool) setLoading,
    required String? Function() getError,
    required void Function(String?) setError,
    required List<Invoice> Function() getItems,
    required void Function(List<Invoice>) setItems,
    required String emptyError,
  }) async {
    if (reset) {
      if (isLoading() || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      setError(null);
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        setLoading(true);
        notifyListeners();
      }
    } else {
      if (!_hasMore || isLoading() || _isLoadingMore || _isSilentRefreshing) {
        return;
      }
      _isLoadingMore = true;
      setError(null);
      notifyListeners();
    }

    try {
      final requestPage = reset ? 0 : _pageNum + 1;
      final response = await _fetchModuleOfficeList(
        endpoint: endpoint,
        logLabel: logLabel,
        formType: formType,
        pageNum: requestPage,
        pageSize: pageSize,
      );

      if (!response.isInvoiceListSuccess) {
        setError(
          response.error.isNotEmpty
              ? response.error
              : (response.message.isNotEmpty
                  ? response.message
                  : emptyError),
        );
        if (reset && !silent) setItems([]);
        setLoading(false);
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final rows = response.rows;
      var addedCount = 0;
      final current = List<Invoice>.from(getItems());
      if (reset) {
        setItems(rows);
        addedCount = rows.length;
      } else {
        final existingIds = current
            .map((i) => i.invoiceId > 0 ? 'id_${i.invoiceId}' : 'no_${i.id}')
            .toSet();
        for (final invoice in rows) {
          final key =
              invoice.invoiceId > 0 ? 'id_${invoice.invoiceId}' : 'no_${invoice.id}';
          if (!existingIds.contains(key)) {
            current.add(invoice);
            addedCount++;
          }
        }
        setItems(current);
      }

      _pageNum = requestPage;
      final loaded = getItems();
      final apiTotalCount = response.totalCount;
      _totalCount = apiTotalCount > 0 ? apiTotalCount : loaded.length;
      _totalPcs = response.totalPcs;
      _totalRate = response.totalRate;
      _totalAmt = response.totalAmt;
      _totalCts = response.totalCts;
      _hasMore = rows.isNotEmpty &&
          addedCount > 0 &&
          rows.length >= pageSize &&
          (apiTotalCount <= 0 || loaded.length < apiTotalCount);
      setError(null);
      _applyInvoiceFilter(notify: false);

      debugPrint(
        '$logLabel loaded → page=$_pageNum, pageRows=${rows.length}, '
        'added=$addedCount, totalLoaded=${loaded.length}, '
        'apiTotal=$apiTotalCount, hasMore=$_hasMore',
      );

      setLoading(false);
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    } catch (e) {
      debugPrint('$logLabel ERROR: $e');
      setError(emptyError);
      if (reset && !silent) setItems([]);
      setLoading(false);
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadJewellery({bool reset = true, bool silent = false}) {
    return _loadModulePaged(
      reset: reset,
      silent: silent,
      endpoint: ApiConstants.getJewelleryInvoiceDelivery,
      logLabel: 'get-Jewellery-Invoice-Delivery (OFFICE)',
      formType: listFormType,
      isLoading: () => _isJewelleryLoading,
      setLoading: (v) => _isJewelleryLoading = v,
      getError: () => _jewelleryError,
      setError: (v) => _jewelleryError = v,
      getItems: () => _jewelleryInvoices,
      setItems: (v) => _jewelleryInvoices = v,
      emptyError: 'Unable to load jewellery invoices. Please try again.',
    );
  }

  /// Detail: Type=2, FormType=OFFICE, [Tran_No] = Sale_Invoice_No.
  Future<List<JewelleryInvoiceItem>> loadJewelleryOfficeDetail(
    String saleInvoiceNo,
  ) async {
    final rows = await _fetchModuleOfficeDetailRows(
      endpoint: ApiConstants.getJewelleryInvoiceDelivery,
      logLabel: 'get-Jewellery-Invoice-Delivery (OFFICE DETAIL)',
      saleInvoiceNo: saleInvoiceNo,
      formType: listFormType,
    );
    return rows.map(JewelleryInvoiceItem.fromJson).toList();
  }

  Future<void> loadMix({bool reset = true, bool silent = false}) {
    return _loadModulePaged(
      reset: reset,
      silent: silent,
      endpoint: ApiConstants.getMixInvoiceDelivery,
      logLabel: 'get-Mix-Invoice-Delivery (OFFICE)',
      formType: mixOfficeFormType,
      isLoading: () => _isMixLoading,
      setLoading: (v) => _isMixLoading = v,
      getError: () => _mixError,
      setError: (v) => _mixError = v,
      getItems: () => _mixInvoices,
      setItems: (v) => _mixInvoices = v,
      emptyError: 'Unable to load mix invoices. Please try again.',
    );
  }

  /// Detail: Type=2, FormType=OFFICE, [Tran_No] = Sale_Invoice_No.
  Future<List<MixInvoiceDeliveryItem>> loadMixOfficeDetail(
    String saleInvoiceNo,
  ) async {
    final rows = await _fetchModuleOfficeDetailRows(
      endpoint: ApiConstants.getMixInvoiceDelivery,
      logLabel: 'get-Mix-Invoice-Delivery (OFFICE DETAIL)',
      saleInvoiceNo: saleInvoiceNo,
      formType: mixOfficeFormType,
    );
    return rows.map(MixInvoiceDeliveryItem.fromJson).toList();
  }

  Future<void> loadRough({bool reset = true, bool silent = false}) {
    return _loadModulePaged(
      reset: reset,
      silent: silent,
      endpoint: ApiConstants.getRoughInvoiceDelivery,
      logLabel: 'get-Rough-Invoice-Delivery',
      formType: listFormType,
      isLoading: () => _isRoughLoading,
      setLoading: (v) => _isRoughLoading = v,
      getError: () => _roughError,
      setError: (v) => _roughError = v,
      getItems: () => _roughInvoices,
      setItems: (v) => _roughInvoices = v,
      emptyError: 'Unable to load rough invoices. Please try again.',
    );
  }

  /// Detail: Type=2, FormType blank, [Tran_No] = Sale_Invoice_No.
  Future<List<RoughInvoiceDeliveryItem>> loadRoughOfficeDetail(
    String saleInvoiceNo,
  ) async {
    final rows = await _fetchModuleOfficeDetailRows(
      endpoint: ApiConstants.getRoughInvoiceDelivery,
      logLabel: 'get-Rough-Invoice-Delivery (DETAIL)',
      saleInvoiceNo: saleInvoiceNo,
      formType: roughOfficeFormType,
    );
    return rows.map(RoughInvoiceDeliveryItem.fromJson).toList();
  }

  Future<void> loadMoreActive() {
    if (isJewellery) return loadJewellery(reset: false);
    if (isMix) return loadMix(reset: false);
    if (isRough) return loadRough(reset: false);
    return loadMoreInvoices();
  }

  @override
  void dispose() {
    searchController
      ..removeListener(_filterInvoices)
      ..dispose();
    super.dispose();
  }
}

double _weightedPricePerCts<T>(
  List<T> rows,
  double Function(T row) rateOf,
  double Function(T row) ctsOf,
) {
  var weighted = 0.0;
  var cts = 0.0;
  for (final row in rows) {
    final rowCts = ctsOf(row);
    final rate = rateOf(row);
    if (rowCts <= 0 || rate == 0) continue;
    weighted += rate * rowCts;
    cts += rowCts;
  }
  return cts > 0 ? weighted / cts : 0;
}
