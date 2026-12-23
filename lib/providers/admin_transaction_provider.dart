import 'dart:convert';
import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/admin_transaction_hold_model.dart';
import '../models/admin_transaction_memo_model.dart';
import '../models/admin_transaction_sale_model.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class AdminTransactionProvider extends ChangeNotifier {
  AdminTransactionProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared(){
    loadSaleSummary();
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  List<AdminMemoSummary> _memoList = [];
  bool _isMemoLoading = false;
  String? _memoError;
  bool _hasLoadedMemo = false;

  // Memo Detail state
  List<AdminMemoDetailStone> _memoDetailStones = [];
  bool _isMemoDetailLoading = false;
  String? _memoDetailError;

  // Filters
  String _memoNo = '';
  String _partyIds = '';
  String _memoStatus = 'PENDING';
  String _certificateStatus = '';
  String _fromDate = '';
  String _toDate = '';

  List<AdminMemoSummary> get memoList => List.unmodifiable(_memoList);
  bool get isMemoLoading => _isMemoLoading;
  String? get memoError => _memoError;
  bool get hasLoadedMemo => _hasLoadedMemo;
  String get memoStatus => _memoStatus;

  List<AdminMemoDetailStone> get memoDetailStones =>
      List.unmodifiable(_memoDetailStones);
  bool get isMemoDetailLoading => _isMemoDetailLoading;
  String? get memoDetailError => _memoDetailError;

  double get memoTotalAmount =>
      _memoList.fold(0.0, (sum, item) => sum + item.netAmt);


//get-sales-invoice-summary
  List<AdminSaleInvoiceSummary> _saleList = [];
  bool _isSaleLoading = false;
  String? _saleError;
  bool _hasLoadedSale = false;

  String _saleInvoiceNo = '';
  String _salePartyIds = '';
  String _saleStatus = '';
  String _saleCertificateStatus = '';
  String _salePaymentType = 'ALL';
  String _saleFromDate = '';
  String _saleToDate = '';

  List<AdminSaleInvoiceSummary> get saleList => List.unmodifiable(_saleList);
  bool get isSaleLoading => _isSaleLoading;
  String? get saleError => _saleError;
  bool get hasLoadedSale => _hasLoadedSale;

  double get saleTotalAmount =>
      _saleList.fold(0.0, (sum, item) => sum + item.netAmt);

  // get-sales-invoice-detail
  List<AdminSaleDetailStone> _saleDetailStones = [];
  bool _isSaleDetailLoading = false;
  String? _saleDetailError;

  List<AdminSaleDetailStone> get saleDetailStones =>
      List.unmodifiable(_saleDetailStones);
  bool get isSaleDetailLoading => _isSaleDetailLoading;
  String? get saleDetailError => _saleDetailError;

// get-hold-summary
  List<AdminHoldSummary> _holdList = [];
  bool _isHoldLoading = false;
  String? _holdError;
  bool _hasLoadedHold = false;

  String _holdTransactionNo = '';
  String _holdPartyIds = '';
  String _holdStatus = '';
  String _holdCertificateStatus = '';
  String _holdFromDate = '';
  String _holdToDate = '';

  List<AdminHoldSummary> get holdList => List.unmodifiable(_holdList);
  bool get isHoldLoading => _isHoldLoading;
  String? get holdError => _holdError;
  bool get hasLoadedHold => _hasLoadedHold;

  double get holdTotalAmount =>
      _holdList.fold(0.0, (sum, item) => sum + item.totalAmt);

 //get-hold-details
  List<AdminHoldDetailStone> _holdDetailStones = [];
  bool _isHoldDetailLoading = false;
  String? _holdDetailError;

  List<AdminHoldDetailStone> get holdDetailStones =>
      List.unmodifiable(_holdDetailStones);
  bool get isHoldDetailLoading => _isHoldDetailLoading;
  String? get holdDetailError => _holdDetailError;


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

  Future<void> loadMemoSummary({
    String? memoNo,
    String? partyIds,
    String? memoStatus,
    String? certificateStatus,
    String? fromDate,
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isMemoLoading) return;
    if (_hasLoadedMemo && !forceRefresh && memoStatus == null) return;

    if (memoNo != null) _memoNo = memoNo;
    if (partyIds != null) _partyIds = partyIds;
    if (memoStatus != null) _memoStatus = memoStatus;
    if (certificateStatus != null) _certificateStatus = certificateStatus;
    if (fromDate != null) _fromDate = fromDate;
    if (toDate != null) _toDate = toDate;

    _isMemoLoading = true;
    _memoError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _memoError = 'Login session not found. Please login again.';
        _isMemoLoading = false;
        notifyListeners();
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _memoError = 'Product id not found.';
        _isMemoLoading = false;
        notifyListeners();
        return;
      }

      final requestData = {
        'login': loginUser.toJson(),
        'filters': {
          'Memo_No': _memoNo,
          'PartyIDs': _partyIds,
          'MemoStatus': _memoStatus,
          'CertificateStatus': _certificateStatus,
          'FromDate': _fromDate,
          'ToDate': _toDate,
        },
        'Product_ID': productId,
      };

      print('loadMemoSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final response = await apiService.postRequest(
        ApiConstants.getAdminMemoIssueSummary,
        data: requestData,
      );

      final raw = response.data;
      if (raw is! Map) {
        _memoError = 'Invalid response from server';
        _isMemoLoading = false;
        notifyListeners();
        return;
      }

      final parsed = AdminMemoSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _memoError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load memo summary');
      } else {
        _memoList = parsed.rows;
        _hasLoadedMemo = true;
        if (raw['Result'] is List && (raw['Result'] as List).isNotEmpty) {
          debugPrint('Admin memo first raw item: ${(raw['Result'] as List).first}');
        }
      }
    } catch (e) {
      debugPrint('Admin memo summary ERROR: $e');
      _memoError = 'Unable to load memo summary. Please try again.';
    } finally {
      _isMemoLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSaleDetail({
    required int invoiceId,
    required String invoiceNo,
  }) async {
    _isSaleDetailLoading = true;
    _saleDetailError = null;
    _saleDetailStones = [];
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
          'Sale_Invoice_ID': invoiceId,
          'Sale_Invoice_No': invoiceNo,
          'PartyIDs': '',
          'Status': '',
          'CertificateStatus': '',
          'PaymentType': 'ALL',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      print('loadSaleDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final response = await apiService.postRequest(
        ApiConstants.getAdminSalesInvoiceDetail,
        data: requestData,
      );

      final raw = response.data;
      debugPrint('Admin sale detail RAW: $raw');

      if (raw is! Map) {
        _saleDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminSaleDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleDetailError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load sale details');
      } else {
        _saleDetailStones = parsed.rows;
      }
    } catch (e) {
      debugPrint('Admin sale detail ERROR: $e');
      _saleDetailError = 'Unable to load sale details. Please try again.';
    } finally {
      _isSaleDetailLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMemoDetail({
    required int memoId,
    required String memoNo,
  }) async {
    _isMemoDetailLoading = true;
    _memoDetailError = null;
    _memoDetailStones = [];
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
          'CertificateStatus': '',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      print('loadMemoDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final response = await apiService.postRequest(
        ApiConstants.getAdminMemoIssueDetail,
        data: requestData,
      );

      final raw = response.data;
      if (raw is! Map) {
        _memoDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminMemoDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _memoDetailError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
                ? parsed.message
                : 'Unable to load memo details');
      } else {
        _memoDetailStones = parsed.rows;
      }
    } catch (e) {
      debugPrint('Admin memo detail ERROR: $e');
      _memoDetailError = 'Unable to load memo details. Please try again.';
    } finally {
      _isMemoDetailLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSaleSummary({
    String? invoiceNo,
    String? partyIds,
    String? status,
    String? certificateStatus,
    String? paymentType,
    String? fromDate,
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isSaleLoading) return;
    final hasNewFilter = invoiceNo != null || partyIds != null ||
        status != null || certificateStatus != null ||
        paymentType != null || fromDate != null || toDate != null;
    if (_hasLoadedSale && !forceRefresh && !hasNewFilter) return;

    if (invoiceNo != null) _saleInvoiceNo = invoiceNo;
    if (partyIds != null) _salePartyIds = partyIds;
    if (status != null) _saleStatus = status;
    if (certificateStatus != null) _saleCertificateStatus = certificateStatus;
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
          'CertificateStatus': _saleCertificateStatus,
          'PaymentType': _salePaymentType,
          'FromDate': _saleFromDate,
          'ToDate': _saleToDate,
        },
        'Product_ID': productId,
      };

      print('loadSaleSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final response = await apiService.postRequest(
        ApiConstants.getAdminSalesInvoiceSummary,
        data: requestData,
      );

      final raw = response.data;
      if (raw is! Map) {
        _saleError = 'Invalid response from server';
        return;
      }

      final parsed = AdminSaleInvoiceSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _saleError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load sales');
      } else {
        _saleList = parsed.rows;
        _hasLoadedSale = true;
      }
    } catch (e) {
      debugPrint('Admin sale summary ERROR: $e');
      _saleError = 'Unable to load sales. Please try again.';
    } finally {
      _isSaleLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHoldSummary({
    String? transactionNo,
    String? partyIds,
    String? status,
    String? certificateStatus,
    String? fromDate,
    String? toDate,
    bool forceRefresh = false,
  }) async {
    if (_isHoldLoading) return;
    final hasNewFilter = transactionNo != null || partyIds != null ||
        status != null || certificateStatus != null ||
        fromDate != null || toDate != null;
    if (_hasLoadedHold && !forceRefresh && !hasNewFilter) return;

    if (transactionNo != null) _holdTransactionNo = transactionNo;
    if (partyIds != null) _holdPartyIds = partyIds;
    if (status != null) _holdStatus = status;
    if (certificateStatus != null) _holdCertificateStatus = certificateStatus;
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
          'CertificateStatus': _holdCertificateStatus,
          'FromDate': _holdFromDate,
          'ToDate': _holdToDate,
        },
        'Product_ID': productId,
      };

      print('loadHoldSummary-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');


      final response = await apiService.postRequest(
        ApiConstants.getAdminHoldSummary,
        data: requestData,
      );

      final raw = response.data;
      if (raw is! Map) {
        _holdError = 'Invalid response from server';
        return;
      }

      final parsed = AdminHoldSummaryResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _holdError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load holds');
      } else {
        _holdList = parsed.rows;
        _hasLoadedHold = true;
      }
    } catch (e) {
      debugPrint('Admin hold summary ERROR: $e');
      _holdError = 'Unable to load holds. Please try again.';
    } finally {
      _isHoldLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHoldDetail({
    required int holdId,
    required String holdNo,
  }) async {
    _isHoldDetailLoading = true;
    _holdDetailError = null;
    _holdDetailStones = [];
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
          'Hold_Transaction_No': holdNo,
          'PartyIDs': '',
          'Status': '',
          'CertificateStatus': '',
          'FromDate': '',
          'ToDate': '',
        },
        'Product_ID': productId,
      };

      print('loadHoldDetail-------${const JsonEncoder.withIndent('  ').convert(requestData['filters'])}');

      final response = await apiService.postRequest(
        ApiConstants.getHoldDetail,
        data: requestData,
      );

      final raw = response.data;
      debugPrint('Admin hold detail RAW: $raw');

      if (raw is! Map) {
        _holdDetailError = 'Invalid response from server';
        return;
      }

      final parsed = AdminHoldDetailResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _holdDetailError = parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load hold details');
      } else {
        _holdDetailStones = parsed.rows;
      }
    } catch (e) {
      debugPrint('Admin hold detail ERROR: $e');
      _holdDetailError = 'Unable to load hold details. Please try again.';
    } finally {
      _isHoldDetailLoading = false;
      notifyListeners();
    }
  }

}