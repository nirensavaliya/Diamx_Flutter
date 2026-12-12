import 'dart:convert';
import 'package:flutter/material.dart';
import '../constant/api_constants.dart';
import '../models/jewellery_memo_model.dart';
import '../models/jewellery_sale_detail_model.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
// + ApiService, ApiConstants, ClientCodeStorage, GetStorageData,
//   LoginResult, LoginUser ke imports (AdminTransactionProvider jaise)

class JewelleryTransactionProvider extends ChangeNotifier {
  JewelleryTransactionProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  List<AdminJewelleryMemoSummary> _memoList = [];
  bool _isMemoLoading = false;
  String? _memoError;
  bool _hasLoadedMemo = false;

  String _memoNo = '';
  String _partyIds = '';
  String _memoStatus = '';
  String _fromDate = '';

  List<AdminJewelleryMemoSummary> get memoList =>
      List.unmodifiable(_memoList);
  bool get isMemoLoading => _isMemoLoading;
  String? get memoError => _memoError;
  bool get hasLoadedMemo => _hasLoadedMemo;

  double get memoTotalAmount =>
      _memoList.fold(0.0, (sum, item) => sum + item.netAmt);

  // Sale Invoice Summary
  List<AdminJewellerySaleSummary> _saleList = [];
  bool _isSaleLoading = false;
  String? _saleError;
  bool _hasLoadedSale = false;

  String _saleInvoiceNo = '';
  String _salePartyIds = '';
  String _saleStatus = '';
  String _salePaymentType = 'ALL';
  String _saleFromDate = '';
  String _saleToDate = '';

  List<AdminJewellerySaleSummary> get saleList => List.unmodifiable(_saleList);
  bool get isSaleLoading => _isSaleLoading;
  String? get saleError => _saleError;
  bool get hasLoadedSale => _hasLoadedSale;

  double get saleTotalAmount =>
      _saleList.fold(0.0, (sum, item) => sum + item.netAmt);

  // Hold Summary & Detail
  List<AdminJewelleryHoldSummary> _holdList = [];
  bool _isHoldLoading = false;
  String? _holdError;
  bool _hasLoadedHold = false;

  String _holdTransactionNo = '';
  String _holdPartyIds = '';
  String _holdStatus = '';
  String _holdFromDate = '';
  String _holdToDate = '';

  List<AdminJewelleryHoldDetailItem> _holdDetailList = [];
  bool _isHoldDetailLoading = false;
  String? _holdDetailError;

  List<AdminJewelleryHoldSummary> get holdList => List.unmodifiable(_holdList);
  bool get isHoldLoading => _isHoldLoading;
  String? get holdError => _holdError;
  bool get hasLoadedHold => _hasLoadedHold;

  double get holdTotalAmount =>
      _holdList.fold(0.0, (sum, item) => sum + item.totalAmt);

  List<AdminJewelleryHoldDetailItem> get holdDetailList =>
      List.unmodifiable(_holdDetailList);
  bool get isHoldDetailLoading => _isHoldDetailLoading;
  String? get holdDetailError => _holdDetailError;

//jewellery details
  List<AdminJewelleryMemoDetailItem> _memoDetailList = [];
  bool _isMemoDetailLoading = false;
  String? _memoDetailError;
  List<AdminJewelleryMemoDetailItem> get memoDetailList =>
      List.unmodifiable(_memoDetailList);
  bool get isMemoDetailLoading => _isMemoDetailLoading;
  String? get memoDetailError => _memoDetailError;

// Sale Invoice Detail
  List<AdminJewellerySaleDetailItem> _saleDetailList = [];
  bool _isSaleDetailLoading = false;
  String? _saleDetailError;

  List<AdminJewellerySaleDetailItem> get saleDetailList =>
      List.unmodifiable(_saleDetailList);
  bool get isSaleDetailLoading => _isSaleDetailLoading;
  String? get saleDetailError => _saleDetailError;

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

  Future<void> loadMemoSummary({
    String? memoNo,
    String? partyIds,
    String? memoStatus,
    String? fromDate,
    bool forceRefresh = false,
  }) async {
    if (_isMemoLoading) return;
    final hasNewFilter = memoNo != null ||
        partyIds != null ||
        memoStatus != null ||
        fromDate != null;
    if (_hasLoadedMemo && !forceRefresh && !hasNewFilter) return;

    if (memoNo != null) _memoNo = memoNo;
    if (partyIds != null) _partyIds = partyIds;
    if (memoStatus != null) _memoStatus = memoStatus;
    if (fromDate != null) _fromDate = fromDate;

    _isMemoLoading = true;
    _memoError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _memoError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _memoError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Memo_No': _memoNo,
          'PartyIDs': _partyIds,
          'MemoStatus': _memoStatus,
          'FromDate': _fromDate,
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewelleryMemoIssueSummary,
        data:requestData
      );

      print('getJewelleryMemoIssueSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _memoError = 'Invalid response from server';
        return;
      }

      final parsed = AdminJewelleryMemoSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _memoError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load jewellery memos');
      } else {
        _memoList = parsed.rows;
        _hasLoadedMemo = true;
      }
    } catch (e) {
      debugPrint('Jewellery memo summary ERROR: $e');
      _memoError = 'Unable to load jewellery memos. Please try again.';
    } finally {
      _isMemoLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMemoDetail({
    required int memoId,
    String memoNo = '',
  }) async {
    _isMemoDetailLoading = true;
    _memoDetailError = null;
    _memoDetailList = [];
    notifyListeners();
    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _memoDetailError = 'Login session not found. Please login again.';
        return;
      }
      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _memoDetailError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Memo_ID': memoId,
          'Memo_No': memoNo,
          'PartyIDs': '',
          'MemoStatus': '',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewelleryMemoIssueDetail,
        data: requestData
      );

      print('getJewelleryMemoIssueDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final raw = response.data;
      if (raw is! Map) {
        _memoDetailError = 'Invalid response from server';
        return;
      }
      final parsed = AdminJewelleryMemoDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
      if (!parsed.isValidSuccess) {
        _memoDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load jewellery memo details');
      } else {
        _memoDetailList = parsed.rows;
      }
    } catch (e) {
      debugPrint('Jewellery memo detail ERROR: $e');
      _memoDetailError = 'Unable to load jewellery memo details. Please try again.';
    } finally {
      _isMemoDetailLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSaleSummary({
    String? saleInvoiceNo,
    String? partyIds,
    String? status,
    String? paymentType,
    String? fromDate,
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isSaleLoading) return;
    final hasNewFilter = saleInvoiceNo != null ||
        partyIds != null ||
        status != null ||
        paymentType != null ||
        fromDate != null ||
        toDate != null;
    if (_hasLoadedSale && !forceRefresh && !hasNewFilter) return;

    if (saleInvoiceNo != null) _saleInvoiceNo = saleInvoiceNo;
    if (partyIds != null) _salePartyIds = partyIds;
    if (status != null) _saleStatus = status;
    if (paymentType != null) _salePaymentType = paymentType;
    if (fromDate != null) _saleFromDate = fromDate;
    if (toDate != null) _saleToDate = toDate;

    _isSaleLoading = true;
    _saleError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _saleError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _saleError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Sale_Invoice_No': _saleInvoiceNo,
          'PartyIDs': _salePartyIds,
          'Status': _saleStatus,
          'PaymentType': _salePaymentType,
          'FromDate': _saleFromDate,
          'ToDate': _saleToDate,
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewellerySalesInvoiceSummary,
        data:requestData
      );

      print('getJewellerySalesInvoiceSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _saleError = 'Invalid response from server';
        return;
      }

      final parsed = AdminJewellerySaleSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
                ? parsed.error
                : (parsed.message.isNotEmpty
                    ? parsed.message
                    : 'Unable to load jewellery sales');
      } else {
        _saleList = parsed.rows;
        _hasLoadedSale = true;
      }
    } catch (e) {
      debugPrint('Jewellery sale summary ERROR: $e');
      _saleError = 'Unable to load jewellery sales. Please try again.';
    } finally {
      _isSaleLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHoldSummary({
    String? holdTransactionNo,
    String? partyIds,
    String? status,
    String? fromDate,
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isHoldLoading) return;
    final hasNewFilter = holdTransactionNo != null ||
        partyIds != null ||
        status != null ||
        fromDate != null ||
        toDate != null;
    if (_hasLoadedHold && !forceRefresh && !hasNewFilter) return;

    if (holdTransactionNo != null) _holdTransactionNo = holdTransactionNo;
    if (partyIds != null) _holdPartyIds = partyIds;
    if (status != null) _holdStatus = status;
    if (fromDate != null) _holdFromDate = fromDate;
    if (toDate != null) _holdToDate = toDate;

    _isHoldLoading = true;
    _holdError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _holdError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _holdError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Hold_Transaction_No': _holdTransactionNo,
          'PartyIDs': _holdPartyIds,
          'Status': _holdStatus,
          'FromDate': _holdFromDate,
          'ToDate': _holdToDate,
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewelleryHoldSummary,
        data: requestData
      );

      print('getJewelleryHoldSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _holdError = 'Invalid response from server';
        return;
      }

      final parsed = AdminJewelleryHoldSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _holdError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
                ? parsed.error
                : (parsed.message.isNotEmpty
                    ? parsed.message
                    : 'Unable to load jewellery holds');
      } else {
        _holdList = parsed.rows;
        _hasLoadedHold = true;
      }
    } catch (e) {
      debugPrint('Jewellery hold summary ERROR: $e');
      _holdError = 'Unable to load jewellery holds. Please try again.';
    } finally {
      _isHoldLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHoldDetail({
    required int holdId,
    String holdTransactionNo = '',
  }) async {
    _isHoldDetailLoading = true;
    _holdDetailError = null;
    _holdDetailList = [];
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _holdDetailError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _holdDetailError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Hold_ID': holdId,
          'Hold_Transaction_No': holdTransactionNo,
          'PartyIDs': '',
          'Status': '',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewelleryHoldDetail,
        data: requestData
      );

      print('getJewelleryHoldDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _holdDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminJewelleryHoldDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _holdDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
                ? parsed.error
                : (parsed.message.isNotEmpty
                    ? parsed.message
                    : 'Unable to load jewellery hold details');
      } else {
        _holdDetailList = parsed.rows;
      }
    } catch (e) {
      debugPrint('Jewellery hold detail ERROR: $e');
      _holdDetailError =
          'Unable to load jewellery hold details. Please try again.';
    } finally {
      _isHoldDetailLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSaleDetail({
    required int saleInvoiceId,
    String saleInvoiceNo = '',
  }) async {
    _isSaleDetailLoading = true;
    _saleDetailError = null;
    _saleDetailList = [];
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _saleDetailError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _saleDetailError = 'Product id not found.';
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Sale_Invoice_ID': saleInvoiceId,
          'Sale_Invoice_No': saleInvoiceNo,
          'PartyIDs': '',
          'Status': '',
          'PaymentType': 'ALL',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getJewellerySalesInvoiceDetail,
        data: requestData
      );

      print('getJewellerySalesInvoiceDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _saleDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminJewellerySaleDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load jewellery sale details');
      } else {
        _saleDetailList = parsed.rows;
      }
    } catch (e) {
      debugPrint('Jewellery sale detail ERROR: $e');
      _saleDetailError =
      'Unable to load jewellery sale details. Please try again.';
    } finally {
      _isSaleDetailLoading = false;
      notifyListeners();
    }
  }

}