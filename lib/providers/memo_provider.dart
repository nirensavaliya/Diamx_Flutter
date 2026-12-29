import 'dart:convert';
import 'package:flutter/material.dart';
import '../constant/api_constants.dart';
import '../models/delivery_jewellery_memo_model.dart';
import '../models/delivery_mix_memo_model.dart';
import '../models/delivery_rough_memo_model.dart';
import '../models/login.dart';
import '../models/memo.dart';
import '../models/party.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import '../utills/app_permissions.dart';
import '../utills/print_full_json.dart';

class MemoProvider extends ChangeNotifier {
  MemoProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
    bool bootstrap = true,
    String initialDeliveredStatus = 'PENDING',
  }) : apiService = apiService ?? ApiService.shared(),
       _defaultDeliveredStatus = _normalizeDeliveredStatus(initialDeliveredStatus),
       _selectedDeliveredStatus = _normalizeDeliveredStatus(initialDeliveredStatus) {
    searchController.addListener(_filterMemos);
    if (bootstrap) {
      _bootstrap();
    }
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  final TextEditingController searchController = TextEditingController();
  List<Memo> _memos = [];
  List<Memo> _filteredMemos = [];

  bool _isPartiesLoading = false;
  bool _isMemosLoading = false;
  bool _isLoadingMore = false;
  bool _isSilentRefreshing = false;
  String? _partiesError;
  String? _memosError;
  List<Party> _parties = [];
  Party? _selectedParty;
  final String _defaultDeliveredStatus;
  String _selectedDeliveredStatus;
  double _totalPcs = 0;
  double _totalRate = 0;
  double _totalAmt = 0;
  double _totalCts = 0;
  int _totalCount = 0;
  int _pageNum = 0;
  bool _hasMore = true;

  static const int pageSize = 10;
  static const String listFormType = '';
  /// Party list form-wise API (`get-PartyList-Form-Wise`).
  static const String partyFormType = 'Memo Issue';

  static const List<String> deliveredStatusOptions = [
    'ALL',
    'PENDING',
    'DELIVERED',
  ];

  List<Memo> get memos => List.unmodifiable(_filteredMemos);
  double get totalPcs => _totalPcs;
  double get totalRate => _totalRate;
  double get totalAmt => _totalAmt;
  double get totalCts => _totalCts;
  int get totalCount => _totalCount;
  int get totalMemos => _totalCount > 0 ? _totalCount : _memos.length;
  int get pageNum => _pageNum;
  bool get hasMore => _hasMore;
  bool get isLoadingMore => _isLoadingMore;

  bool get isPartiesLoading => _isPartiesLoading;
  bool get isMemosLoading => _isMemosLoading;
  bool get isBusy => _isPartiesLoading || _isMemosLoading;
  String? get partiesError => _partiesError;
  String? get memosError => _memosError;
  List<Party> get parties => List.unmodifiable(_parties);
  Party? get selectedParty => _selectedParty;
  String get selectedDeliveredStatus => _selectedDeliveredStatus;


  // ---- Module tabs (Stock / Jewellery / Mix / Rough) ----
  String _activeModule = AppPermissions.moduleStock;
  List<Memo> _jewelleryMemos = [];
  List<Memo> _filteredJewellery = [];
  bool _isJewelleryLoading = false;
  String? _jewelleryError;

  List<MixMemoDeliveryItem> _mixItems = [];
  List<MixMemoDeliveryItem> _filteredMix = [];
  bool _isMixLoading = false;
  String? _mixError;

  List<RoughMemoDeliveryItem> _roughItems = [];
  List<RoughMemoDeliveryItem> _filteredRough = [];
  bool _isRoughLoading = false;
  String? _roughError;

  String get activeModule => _activeModule;
  bool get isJewellery => _activeModule == AppPermissions.moduleJewellery;
  bool get isMix => _activeModule == AppPermissions.moduleMix;
  bool get isRough => _activeModule == AppPermissions.moduleRough;
  List<Memo> get jewelleryMemos => List.unmodifiable(_filteredJewellery);
  bool get isJewelleryLoading => _isJewelleryLoading;
  String? get jewelleryError => _jewelleryError;
  List<MixMemoDeliveryItem> get mixItems => List.unmodifiable(_filteredMix);
  bool get isMixLoading => _isMixLoading;
  String? get mixError => _mixError;
  List<RoughMemoDeliveryItem> get roughItems =>
      List.unmodifiable(_filteredRough);
  bool get isRoughLoading => _isRoughLoading;
  String? get roughError => _roughError;

  /// Dropdown disable / loader ke liye: active tab ka loading state
  bool get isListLoading {
    if (isJewellery) return _isJewelleryLoading;
    if (isMix) return _isMixLoading;
    if (isRough) return _isRoughLoading;
    return _isMemosLoading;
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
      await loadMemos(reset: true);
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
      await loadMemos(reset: true, silent: silent);
    }
  }

  // Summary chips: active tab ke hisaab se
  double get _jTotalAmt =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.dollarPrice);
  double get _jTotalCts =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.totalStoneWeight);
  double get _jTotalMetalWeight =>
      _filteredJewellery.fold(0.0, (s, e) => s + e.totalMetalWeight);
  double get _mTotalAmt => _filteredMix.fold(0.0, (s, e) => s + e.finalAmt);
  double get _mTotalCts => _filteredMix.fold(0.0, (s, e) => s + e.cts);
  double get _mTotalPcs => _filteredMix.fold(0.0, (s, e) => s + e.pcs);
  double get _mPricePerCts => _weightedPricePerCts(
        _filteredMix,
        (e) => e.pricePerCts,
        (e) => e.cts,
      );
  double get _rTotalAmt =>
      _filteredRough.fold(0.0, (s, e) => s + e.displayAmt);
  double get _rTotalCts =>
      _filteredRough.fold(0.0, (s, e) => s + e.totalCts);
  double get _rTotalPcs =>
      _filteredRough.fold(0.0, (s, e) => s + e.totalPcs);
  double get _rPricePerCts => _weightedPricePerCts(
        _filteredRough,
        (e) => e.pricePerCts,
        (e) => e.totalCts,
      );

  int get summaryCount {
    if (isJewellery) return _filteredJewellery.length;
    if (isMix) return _filteredMix.length;
    if (isRough) return _filteredRough.length;
    return _totalCount;
  }

  double get summaryAmt {
    if (isJewellery) return _jTotalAmt;
    if (isMix) return _mTotalAmt;
    if (isRough) return _rTotalAmt;
    return _totalAmt;
  }

  double get summaryCts {
    if (isJewellery) return _jTotalCts;
    if (isMix) return _mTotalCts;
    if (isRough) return _rTotalCts;
    return _totalCts;
  }

  double get summaryPcs {
    if (isMix) return _mTotalPcs;
    if (isRough) return _rTotalPcs;
    return _totalPcs;
  }

  double get summaryMetalWeight => isJewellery ? _jTotalMetalWeight : 0;
  double get summaryStoneWeight => isJewellery ? _jTotalCts : summaryCts;

  double get summaryAvgRate {
    if (isJewellery) return _jTotalCts > 0 ? _jTotalAmt / _jTotalCts : 0;
    if (isMix) return _mTotalCts > 0 ? _mTotalAmt / _mTotalCts : 0;
    if (isRough) return _rTotalCts > 0 ? _rTotalAmt / _rTotalCts : 0;
    return _totalRate;
  }

  double get summaryPricePerCts {
    if (isMix) return _mPricePerCts;
    if (isRough) return _rPricePerCts;
    return 0;
  }

  Future<void> _bootstrap() async {
    await loadParties();
    await loadMemos();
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

  Future<MemoIssueSummaryResponse> getMemoIssueDelivery({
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
      'DeliveredStatus': deliveredStatus,
    };

    if (type == 1) {
      filters['FormType'] = formType;
      filters['PageSize'] = pageSize ?? MemoProvider.pageSize;
      filters['PageNum'] = pageNum ?? 0;
    }

    final requestData = {
      'login': loginUser.toJson(),
      'filters': filters,
      'Product_ID': productId,
    };

    final logVerbose = type != 1 || (pageNum ?? 0) == 0;
    if (logVerbose) {
      print('========== get-Memo-Issue-Delivery REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestData)..remove('login'),
        ),
      );
      print('====================================================');
    } else {
      debugPrint(
        'get-Memo-Issue-Delivery page=${pageNum ?? 0} '
        'size=${pageSize ?? MemoProvider.pageSize}',
      );
    }

    final response = await apiService.postRequest(
      ApiConstants.getMemoIssueDelivery,
      data: requestData,
    );

    final raw = response.data;
    if (logVerbose) {
      printFullJson('get-Memo-Issue-Delivery RESPONSE', raw);
    }

    if (raw is Map<String, dynamic>) {
      return MemoIssueSummaryResponse.fromJson(raw);
    }
    if (raw is Map) {
      return MemoIssueSummaryResponse.fromJson(Map<String, dynamic>.from(raw));
    }

    return const MemoIssueSummaryResponse(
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

  Future<List<Diamond>> loadMemoDiamonds(String memoNumber) async {
    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }

    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    debugPrint(
      'Memo detail filter → Type=2, Tran_No=$memoNumber, '
      'Product_ID=$productId',
    );

    final response = await getMemoIssueDelivery(
      loginUser: loginUser,
      productId: productId,
      type: 2,
      tranNo: memoNumber,
      deliveredStatus: deliveredStatusForApi,
    );

    if (!response.isMemoListSuccess) {
      throw StateError(
        response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                ? response.message
                : 'Unable to load diamond details'),
      );
    }

      final diamonds = <Diamond>[];
    for (final memo in response.rows) {
      diamonds.addAll(memo.diamonds);
    }

    debugPrint(
      'Memo diamonds loaded → memo=$memoNumber, count=${diamonds.length}',
    );
    return diamonds;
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

  void _clearMemoSummary() {
    _memos = [];
    _filteredMemos = [];
    _totalPcs = 0;
    _totalRate = 0;
    _totalAmt = 0;
    _totalCts = 0;
    _totalCount = 0;
    _pageNum = 0;
    _hasMore = true;
  }

  Future<void> loadMemos({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isMemosLoading || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _memosError = null;
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        _isMemosLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore ||
          _isMemosLoading ||
          _isLoadingMore ||
          _isSilentRefreshing) {
        return;
      }
      // Show bottom pagination loader (notify after flag so UI updates).
      _isLoadingMore = true;
      _memosError = null;
      notifyListeners();
    }

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _memosError = 'Login session not found. Please login again.';
        if (reset && !silent) _clearMemoSummary();
        _isMemosLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _memosError = 'Product id not found.';
        if (reset && !silent) _clearMemoSummary();
        _isMemosLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final requestPage = reset ? 0 : _pageNum + 1;
      final partyIds = _selectedParty?.ledgerId.toString() ?? '';
      debugPrint(
        'Memo delivery filter → Type=1, PartyIDs=$partyIds, '
        'DeliveredStatus=$deliveredStatusForApi, '
        'PageNum=$requestPage, PageSize=$pageSize, '
        'party=${_selectedParty?.displayName ?? 'All'}',
      );
      final response = await getMemoIssueDelivery(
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


      if (!response.isMemoListSuccess) {
        _memosError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                  ? response.message
                  : 'Unable to load memos');
        if (reset && !silent) _clearMemoSummary();
        _isMemosLoading = false;
        _isLoadingMore = false;
        _isSilentRefreshing = false;
        notifyListeners();
        return;
      }

      final rows = response.rows;
      var addedCount = 0;
      if (reset) {
        _memos = rows;
        addedCount = rows.length;
      } else {
        final existingIds = _memos.map((m) => m.memoId).toSet();
        for (final memo in rows) {
          if (!existingIds.contains(memo.memoId)) {
            _memos.add(memo);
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
      _totalCount = apiTotalCount > 0 ? apiTotalCount : _memos.length;
      _hasMore = rows.isNotEmpty &&
          addedCount > 0 &&
          rows.length >= pageSize &&
          (apiTotalCount <= 0 || _memos.length < apiTotalCount);
      _applyMemoFilter(notify: false);

      debugPrint(
        'Memo list loaded → page=$_pageNum, pageRows=${rows.length}, '
        'added=$addedCount, totalLoaded=${_memos.length}, '
        'apiTotal=$apiTotalCount, hasMore=$_hasMore',
      );

      _isMemosLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    } catch (error) {
      debugPrint('Memo list ERROR: $error');
      _memosError = 'Unable to load memos. Please try again.';
      if (reset && !silent) _clearMemoSummary();
      _isMemosLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      notifyListeners();
    }
  }

  Future<void> loadMoreMemos() => loadMemos(reset: false);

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

  /// UI shows ALL / PENDING / DELIVERED; API gets blank for ALL.
  String get deliveredStatusForApi =>
      _selectedDeliveredStatus == 'ALL' ? '' : _selectedDeliveredStatus;

  /// Map a memo card status to list filter value for Type=2 detail calls.
  static String deliveredStatusFromMemo(Memo memo) {
    final raw = memo.memoStatusRaw.trim().toUpperCase();
    if (raw.contains('DELIVERED') ||
        raw.contains('DISPATCH') ||
        raw == 'RETURN') {
      return 'DELIVERED';
    }
    if (raw.contains('PENDING')) return 'PENDING';
    return memo.status == MemoStatus.dispatched ? 'DELIVERED' : 'PENDING';
  }

  static String _normalizeDeliveredStatus(String status) {
    final normalized = status.trim().toUpperCase();
    if (deliveredStatusOptions.contains(normalized)) return normalized;
    return 'PENDING';
  }

  void _filterMemos() => _applyMemoFilter(notify: true);

  void _applyMemoFilter({required bool notify}) {
    final query = searchController.text.trim().toLowerCase();
    _filteredMemos = query.isEmpty
        ? List<Memo>.from(_memos)
        : _memos.where((memo) {
            return memo.name.toLowerCase().contains(query) ||
                memo.id.toLowerCase().contains(query) ||
                memo.description.toLowerCase().contains(query) ||
                memo.customerName.toLowerCase().contains(query) ||
                memo.entryBy.toLowerCase().contains(query) ||
                memo.billType.toLowerCase().contains(query);
          }).toList();

    _filteredJewellery = query.isEmpty
        ? List<Memo>.from(_jewelleryMemos)
        : _jewelleryMemos.where((memo) {
            return memo.name.toLowerCase().contains(query) ||
                memo.id.toLowerCase().contains(query) ||
                memo.description.toLowerCase().contains(query) ||
                memo.customerName.toLowerCase().contains(query) ||
                memo.entryBy.toLowerCase().contains(query);
          }).toList();

    _filteredMix = query.isEmpty
        ? List<MixMemoDeliveryItem>.from(_mixItems)
        : _mixItems.where((item) {
            return item.partyName.toLowerCase().contains(query) ||
                item.memoNo.toLowerCase().contains(query) ||
                item.packetName.toLowerCase().contains(query) ||
                item.entryBy.toLowerCase().contains(query) ||
                item.shape.toLowerCase().contains(query);
          }).toList();

    _filteredRough = query.isEmpty
        ? List<RoughMemoDeliveryItem>.from(_roughItems)
        : _roughItems.where((item) {
            return item.memoNo.toLowerCase().contains(query) ||
                item.itemName.toLowerCase().contains(query) ||
                item.lotName.toLowerCase().contains(query) ||
                item.packetNo.toLowerCase().contains(query) ||
                item.sellerName.toLowerCase().contains(query) ||
                item.categoryName.toLowerCase().contains(query);
          }).toList();

    if (notify) notifyListeners();
  }

  Future<List<JewelleryMemoItem>> _fetchJewelleryMemoDelivery({
    required String tranNo,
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
        'Type': 2,
        'Tran_No': tranNo,
        'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': 'Jewellery Memo Issue',
        'PageSize': 0,
        'PageNum': 0,
      },
      'Product_ID': productId,
    };

    print('========== get-Jewellery-Memo-Issue-Delivery REQUEST ==========');
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );
    print('==============================================================');

    final response = await apiService.postRequest(
      ApiConstants.getJewelleryMemoIssueDelivery,
      data: requestData,
    );

    final raw = response.data;
    printFullJson('get-Jewellery-Memo-Issue-Delivery RESPONSE', raw);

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
                : (msg.isNotEmpty ? msg : 'Unable to load jewellery memos'),
      );
    }

    final result = raw['Result'];
    if (result is! List) return [];
    return result
        .whereType<Map>()
        .map((e) => JewelleryMemoItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<MemoIssueSummaryResponse> _fetchJewelleryMemoList({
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
        'FormType': listFormType,
        'PageSize': pageSize,
        'PageNum': pageNum,
      },
      'Product_ID': productId,
    };

    final logVerbose = pageNum == 0;
    if (logVerbose) {
      print('========== get-Jewellery-Memo-Issue-Delivery REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestData)..remove('login'),
        ),
      );
      print('==============================================================');
    } else {
      debugPrint(
        'get-Jewellery-Memo-Issue-Delivery page=$pageNum size=$pageSize',
      );
    }

    final response = await apiService.postRequest(
      ApiConstants.getJewelleryMemoIssueDelivery,
      data: requestData,
    );

    final raw = response.data;
    if (logVerbose) {
      printFullJson('get-Jewellery-Memo-Issue-Delivery RESPONSE', raw);
    }

    if (raw is Map<String, dynamic>) {
      return MemoIssueSummaryResponse.fromJson(raw, totalAmtOnly: true);
    }
    if (raw is Map) {
      return MemoIssueSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
        totalAmtOnly: true,
      );
    }

    return const MemoIssueSummaryResponse(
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

  Future<void> loadJewellery({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isJewelleryLoading || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _jewelleryError = null;
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        _isJewelleryLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore ||
          _isJewelleryLoading ||
          _isLoadingMore ||
          _isSilentRefreshing) {
        return;
      }
      _isLoadingMore = true;
      _jewelleryError = null;
      notifyListeners();
    }

    try {
      final requestPage = reset ? 0 : _pageNum + 1;
      final response = await _fetchJewelleryMemoList(
        pageNum: requestPage,
        pageSize: pageSize,
      );
      if (!response.isMemoListSuccess) {
        _jewelleryError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                ? response.message
                : 'Unable to load jewellery memos');
        if (reset && !silent) _jewelleryMemos = [];
      } else {
        final rows = response.rows;
        var addedCount = 0;
        if (reset) {
          _jewelleryMemos = rows;
          addedCount = rows.length;
        } else {
          final existingIds = _jewelleryMemos
              .map((m) => m.memoId > 0 ? 'id_${m.memoId}' : 'no_${m.id}')
              .toSet();
          for (final memo in rows) {
            final key = memo.memoId > 0 ? 'id_${memo.memoId}' : 'no_${memo.id}';
            if (!existingIds.contains(key)) {
              _jewelleryMemos.add(memo);
              addedCount++;
            }
          }
        }
        _pageNum = requestPage;
        final apiTotalCount = response.totalCount;
        _totalCount =
            apiTotalCount > 0 ? apiTotalCount : _jewelleryMemos.length;
        _hasMore = rows.isNotEmpty &&
            addedCount > 0 &&
            rows.length >= pageSize &&
            (apiTotalCount <= 0 || _jewelleryMemos.length < apiTotalCount);
        _jewelleryError = null;
      }
    } catch (e) {
      debugPrint('Jewellery memo ERROR: $e');
      _jewelleryError = e.toString().replaceFirst('Bad state: ', '');
      if (_jewelleryError == null || _jewelleryError!.isEmpty) {
        _jewelleryError = 'Unable to load jewellery memos. Please try again.';
      }
      if (reset && !silent) _jewelleryMemos = [];
    } finally {
      _isJewelleryLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      _applyMemoFilter(notify: false);
      notifyListeners();
    }
  }

  /// Detail: same API, [Tran_No] = Memo_No (e.g. JM/0027).
  Future<List<JewelleryMemoItem>> loadJewelleryMemoDetail(String memoNo) async {
    final tranNo = memoNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Memo number is required');
    }
    return _fetchJewelleryMemoDelivery(tranNo: tranNo);
  }

  Future<List<MixMemoDeliveryItem>> _fetchMixMemoDelivery({
    required String tranNo,
    int type = 1,
    int pageNum = 0,
    int pageSize = 0,
    String formType = 'Mix Memo Issue',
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
        'Type': type,
        'Tran_No': tranNo,
        'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': formType,
        'PageSize': pageSize,
        'PageNum': pageNum,
      },
      'Product_ID': productId,
    };

    print('========== get-Mix-Memo-Issue-Delivery REQUEST ==========');
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );
    print('========================================================');

    final response = await apiService.postRequest(
      ApiConstants.getMixMemoIssueDelivery,
      data: requestData,
    );

    final raw = response.data;
    printFullJson('get-Mix-Memo-Issue-Delivery RESPONSE', raw);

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
                : (msg.isNotEmpty ? msg : 'Unable to load mix memos'),
      );
    }

    final result = raw['Result'];
    if (result is! List) return [];
    return result
        .whereType<Map>()
        .map((e) => MixMemoDeliveryItem.fromJson(Map<String, dynamic>.from(e)))
        .toList();
  }

  Future<void> loadMix({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isMixLoading || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _mixError = null;
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        _isMixLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore || _isMixLoading || _isLoadingMore || _isSilentRefreshing) {
        return;
      }
      _isLoadingMore = true;
      _mixError = null;
      notifyListeners();
    }

    try {
      final requestPage = reset ? 0 : _pageNum + 1;
      final rows = await _fetchMixMemoDelivery(
        tranNo: '',
        pageNum: requestPage,
        pageSize: pageSize,
        formType: listFormType,
      );
      var addedCount = 0;
      if (reset) {
        _mixItems = rows;
        addedCount = rows.length;
      } else {
        final existing = _mixItems.map((e) => '${e.memoId}_${e.memoNo}').toSet();
        for (final item in rows) {
          final key = '${item.memoId}_${item.memoNo}';
          if (!existing.contains(key)) {
            _mixItems.add(item);
            addedCount++;
          }
        }
      }
      _pageNum = requestPage;
      _hasMore = rows.isNotEmpty && addedCount > 0 && rows.length >= pageSize;
      _mixError = null;
    } catch (e) {
      debugPrint('Mix memo ERROR: $e');
      _mixError = e.toString().replaceFirst('Bad state: ', '');
      if (_mixError == null || _mixError!.isEmpty) {
        _mixError = 'Unable to load mix memos. Please try again.';
      }
      if (reset && !silent) _mixItems = [];
    } finally {
      _isMixLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      _applyMemoFilter(notify: false);
      notifyListeners();
    }
  }

  /// Detail: same API, [Tran_No] = Memo_No (e.g. /0126).
  Future<List<MixMemoDeliveryItem>> loadMixMemoDetail(String memoNo) async {
    final tranNo = memoNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Memo number is required');
    }
    return _fetchMixMemoDelivery(tranNo: tranNo, type: 2);
  }

  Future<List<RoughMemoDeliveryItem>> _fetchRoughMemoDelivery({
    required String tranNo,
    int type = 1,
    int pageNum = 0,
    int pageSize = 0,
    String formType = 'Rough Memo Issue',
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
        'Type': type,
        'Tran_No': tranNo,
        'PartyIDs': _selectedParty?.ledgerId.toString() ?? '',
        'DeliveredStatus': deliveredStatusForApi,
        'FormType': formType,
        'PageSize': pageSize,
        'PageNum': pageNum,
      },
      'Product_ID': productId,
    };

    print('========== get-Rough-Memo-Issue-Delivery REQUEST ==========');
    print(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestData)..remove('login'),
      ),
    );
    print('==========================================================');

    final response = await apiService.postRequest(
      ApiConstants.getRoughMemoIssueDelivery,
      data: requestData,
    );

    final raw = response.data;
    printFullJson('get-Rough-Memo-Issue-Delivery RESPONSE', raw);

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
                : (msg.isNotEmpty ? msg : 'Unable to load rough memos'),
      );
    }

    final result = raw['Result'];
    if (result is! List) return [];
    return result
        .whereType<Map>()
        .map(
          (e) => RoughMemoDeliveryItem.fromJson(Map<String, dynamic>.from(e)),
        )
        .toList();
  }

  Future<void> loadRough({bool reset = true, bool silent = false}) async {
    if (reset) {
      if (_isRoughLoading || _isSilentRefreshing) return;
      _pageNum = 0;
      _hasMore = true;
      _isLoadingMore = false;
      _roughError = null;
      if (silent) {
        _isSilentRefreshing = true;
      } else {
        _isRoughLoading = true;
        notifyListeners();
      }
    } else {
      if (!_hasMore ||
          _isRoughLoading ||
          _isLoadingMore ||
          _isSilentRefreshing) {
        return;
      }
      _isLoadingMore = true;
      _roughError = null;
      notifyListeners();
    }

    try {
      final requestPage = reset ? 0 : _pageNum + 1;
      final rows = await _fetchRoughMemoDelivery(
        tranNo: '',
        pageNum: requestPage,
        pageSize: pageSize,
        formType: listFormType,
      );
      var addedCount = 0;
      if (reset) {
        _roughItems = rows;
        addedCount = rows.length;
      } else {
        final existing =
            _roughItems.map((e) => '${e.memoId}_${e.memoNo}').toSet();
        for (final item in rows) {
          final key = '${item.memoId}_${item.memoNo}';
          if (!existing.contains(key)) {
            _roughItems.add(item);
            addedCount++;
          }
        }
      }
      _pageNum = requestPage;
      _hasMore = rows.isNotEmpty && addedCount > 0 && rows.length >= pageSize;
      _roughError = null;
    } catch (e) {
      debugPrint('Rough memo ERROR: $e');
      _roughError = e.toString().replaceFirst('Bad state: ', '');
      if (_roughError == null || _roughError!.isEmpty) {
        _roughError = 'Unable to load rough memos. Please try again.';
      }
      if (reset && !silent) _roughItems = [];
    } finally {
      _isRoughLoading = false;
      _isLoadingMore = false;
      _isSilentRefreshing = false;
      _applyMemoFilter(notify: false);
      notifyListeners();
    }
  }

  Future<void> loadMoreActive() {
    if (isJewellery) return loadJewellery(reset: false);
    if (isMix) return loadMix(reset: false);
    if (isRough) return loadRough(reset: false);
    return loadMoreMemos();
  }

  /// Detail: same API, [Tran_No] = Memo_No (e.g. RMI/0062).
  Future<List<RoughMemoDeliveryItem>> loadRoughMemoDetail(String memoNo) async {
    final tranNo = memoNo.trim();
    if (tranNo.isEmpty) {
      throw StateError('Memo number is required');
    }
    return _fetchRoughMemoDelivery(tranNo: tranNo, type: 2);
  }

  @override
  void dispose() {
    searchController
      ..removeListener(_filterMemos)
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
