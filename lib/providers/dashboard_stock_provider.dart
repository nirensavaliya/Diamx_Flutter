import 'dart:convert';
import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/dashboard_stock_model.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class DashboardStockProvider extends ChangeNotifier {
  DashboardStockProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  bool _isLoading = false;
  String? _error;
  String _selectedType = '';
  List<DashboardStockSummary> _stockSummary = [];
  List<DashboardSaleMemo> _saleMemo = [];
  List<DashboardTransaction> _transactions = [];

  bool get isLoading => _isLoading;
  String? get error => _error;
  String get selectedType => _selectedType;
  List<DashboardStockSummary> get stockSummary =>
      List.unmodifiable(_stockSummary);
  List<DashboardSaleMemo> get saleMemo => List.unmodifiable(_saleMemo);
  List<DashboardTransaction> get transactions =>
      List.unmodifiable(_transactions);

  DashboardStockSummary? summaryByName(String name) {
    for (final s in _stockSummary) {
      if (s.name.toLowerCase() == name.toLowerCase()) return s;
    }
    return null;
  }

  DashboardStockSummary? get polishDiamond => summaryByName('Stock');
  DashboardStockSummary? get jewelleryStock =>
      summaryByName('Jewellery_Stock');
  DashboardStockSummary? get looseDiamond => summaryByName('Mix_Stock');

  double get totalSalesAmount =>
      _saleMemo.fold(0.0, (sum, e) => sum + e.saleAmount);
  int get totalSalesPcs => _saleMemo.fold(0, (sum, e) => sum + e.salePcs);
  double get totalSalesCts =>
      _saleMemo.fold(0.0, (sum, e) => sum + e.saleCts);

  /// Ascending order me last 7 available dates chart ke liye.
  List<DashboardSaleMemo> get chartLast7 {
    final sorted = List<DashboardSaleMemo>.from(_saleMemo)
      ..sort((a, b) => (a.date ?? DateTime(1970))
          .compareTo(b.date ?? DateTime(1970)));
    if (sorted.length <= 7) return sorted;
    return sorted.sublist(sorted.length - 7);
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

  /// [branchId] == null ya 0 ("All Branches") hone par loginUser.branchId bhejega.
  /// [type] null ho to last selected type use hoga. Default "".
  Future<void> loadDashboardStock({int? branchId, String? type}) async {
    if (_isLoading) return;

    if (type != null) _selectedType = type;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _error = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _error = 'Product id not found.';
        return;
      }

      final effectiveBranchId =
      (branchId == null || branchId == 0) ? loginUser.branchId : branchId;

      final response = await apiService.postRequest(
        ApiConstants.getDashboardStock,
        data: {
          'login': loginUser.toJson(),
          'filters': {
            'Branch_Id': effectiveBranchId,
            'Type': _selectedType,
          },
          'Product_ID': productId,
        },
      );

      debugPrint('DASHBOARD STOCK RAW: ${jsonEncode(response.data)}');

      final raw = response.data;
      if (raw is! Map) {
        _error = 'Invalid response from server';
        return;
      }

      final parsed = DashboardStockResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );

      if (!parsed.isValidSuccess) {
        _error = parsed.isSessionExpire
            ? 'Session expired. Please login again.'
            : parsed.error.isNotEmpty
            ? parsed.error
            : (parsed.message.isNotEmpty
            ? parsed.message
            : 'Unable to load dashboard stock');
        return;
      }

      _stockSummary = parsed.stockSummary;
      _saleMemo = parsed.saleMemo;
      _transactions = parsed.transactions;
    } catch (e) {
      debugPrint('Dashboard stock ERROR: $e');
      _error = 'Unable to load dashboard stock. Please try again.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}