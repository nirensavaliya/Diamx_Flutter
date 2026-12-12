import 'dart:convert';
import 'package:flutter/material.dart';
import '../constant/api_constants.dart';
import '../models/login.dart';
import '../models/rough_memo_model.dart';
import '../models/rough_sale_invoice_model.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class RoughTransactionProvider extends ChangeNotifier {
  RoughTransactionProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  List<AdminRoughMemoSummary> _memoList = [];
  bool _isMemoLoading = false;
  String? _memoError;
  bool _hasLoadedMemo = false;

  String _memoNo = '';
  String _partyIds = '';
  String _memoStatus = '';
  String _fromDate = '';
  String _toDate = '';

  List<AdminRoughMemoSummary> get memoList => List.unmodifiable(_memoList);
  bool get isMemoLoading => _isMemoLoading;
  String? get memoError => _memoError;
  bool get hasLoadedMemo => _hasLoadedMemo;

  double get memoTotalAmount =>
      _memoList.fold(0.0, (sum, item) => sum + item.netAmt);

  double get memoTotalCarat =>
      _memoList.fold(0.0, (sum, item) => sum + item.totalCarat);

//rough-memo-details
  List<AdminRoughMemoDetailItem> _memoDetailList = [];
  bool _isMemoDetailLoading = false;
  String? _memoDetailError;

  List<AdminRoughMemoDetailItem> get memoDetailList =>
      List.unmodifiable(_memoDetailList);
  bool get isMemoDetailLoading => _isMemoDetailLoading;
  String? get memoDetailError => _memoDetailError;

//rough-sale-invoice-summary
  List<AdminRoughSaleSummary> _saleList = [];
  bool _isSaleLoading = false;
  String? _saleError;
  bool _hasLoadedSale = false;

  String _saleInvoiceNo = '';
  String _salePartyIds = '';
  String _saleStatus = '';
  String _salePaymentType = 'ALL';
  String _saleFromDate = '';
  String _saleToDate = '';

  List<AdminRoughSaleSummary> get saleList => List.unmodifiable(_saleList);
  bool get isSaleLoading => _isSaleLoading;
  String? get saleError => _saleError;
  bool get hasLoadedSale => _hasLoadedSale;

  double get saleTotalAmount =>
      _saleList.fold(0.0, (sum, item) => sum + item.netAmt);

  double get saleTotalCarat =>
      _saleList.fold(0.0, (sum, item) => sum + item.totalCts);

  double get saleTotalOutstanding =>
      _saleList.fold(0.0, (sum, item) => sum + item.outstandingAmount);

//rough-sale-invoice-details
  List<AdminRoughSaleDetailItem> _saleDetailList = [];
  bool _isSaleDetailLoading = false;
  String? _saleDetailError;

  List<AdminRoughSaleDetailItem> get saleDetailList =>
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
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isMemoLoading) return;
    final hasNewFilter = memoNo != null ||
        partyIds != null ||
        memoStatus != null ||
        fromDate != null ||
        toDate != null;
    if (_hasLoadedMemo && !forceRefresh && !hasNewFilter) return;

    if (memoNo != null) _memoNo = memoNo;
    if (partyIds != null) _partyIds = partyIds;
    if (memoStatus != null) _memoStatus = memoStatus;
    if (fromDate != null) _fromDate = fromDate;
    if (toDate != null) _toDate = toDate;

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
          'ToDate': _toDate,
        },
        'Product_ID': productId,
      };

      final response = await apiService.postRequest(
        ApiConstants.getRoughMemoIssueSummary,
        data: {
          'login': loginUser.toJson(),
          'filters': {
            'Memo_No': _memoNo,
            'PartyIDs': _partyIds,
            'MemoStatus': _memoStatus,
            'FromDate': _fromDate,
            'ToDate': _toDate,
          },
          'Product_ID': productId,
        },
      );

      print('getRoughMemoIssueSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _memoError = 'Invalid response from server';
        return;
      }

      final parsed = AdminRoughMemoSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _memoError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load rough memos');
      } else {
        _memoList = parsed.rows;
        _hasLoadedMemo = true;
      }
    } catch (e) {
      debugPrint('Rough memo summary ERROR: $e');
      _memoError = 'Unable to load rough memos. Please try again.';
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
        ApiConstants.getRoughMemoIssueDetail,
        data: requestData
      );

      print('getRoughMemoIssueDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _memoDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminRoughMemoDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _memoDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load rough memo details');
      } else {
        _memoDetailList = parsed.rows;
      }
    } catch (e) {
      debugPrint('Rough memo detail ERROR: $e');
      _memoDetailError = 'Unable to load rough memo details. Please try again.';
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
        ApiConstants.getRoughSalesInvoiceSummary,
        data: requestData
      );

      print('getRoughSalesInvoiceSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _saleError = 'Invalid response from server';
        return;
      }

      final parsed = AdminRoughSaleSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load rough sales');
      } else {
        _saleList = parsed.rows;
        _hasLoadedSale = true;
      }
    } catch (e) {
      debugPrint('Rough sale summary ERROR: $e');
      _saleError = 'Unable to load rough sales. Please try again.';
    } finally {
      _isSaleLoading = false;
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
        ApiConstants.getRoughSalesInvoiceDetail,
        data: requestData
      );

      print('getRoughSalesInvoiceDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final raw = response.data;
      if (raw is! Map) {
        _saleDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminRoughSaleDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleDetailError = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load rough sale details');
      } else {
        _saleDetailList = parsed.rows;
      }
    } catch (e) {
      debugPrint('Rough sale detail ERROR: $e');
      _saleDetailError = 'Unable to load rough sale details. Please try again.';
    } finally {
      _isSaleDetailLoading = false;
      notifyListeners();
    }
  }

}