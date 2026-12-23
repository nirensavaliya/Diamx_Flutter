import 'dart:convert';

import 'package:flutter/material.dart';

import '../models/branch.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class BranchSessionProvider extends ChangeNotifier {
  BranchSessionProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared() {
    reloadFromStorage(notify: false);
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  int _branchId = 0;
  String _branchName = '';
  List<Branch> _branches = [];
  bool _isLoading = false;
  String? _error;
  Future<void>? _loadBranchesFuture;

  int get branchId => _branchId;
  String get branchName => _branchName;
  List<Branch> get branches => List.unmodifiable(_branches);
  bool get isLoading => _isLoading;
  String? get error => _error;

  void reloadFromStorage({bool notify = true}) {
    final loginUser = _readLoginUser();
    _branchId = loginUser?.branchId ?? 0;
    _branchName = loginUser?.branchName.trim() ?? '';
    if (notify) notifyListeners();
  }

  Future<void> loadBranches() {
    return _loadBranchesFuture ??= _loadBranchesInternal().whenComplete(() {
      _loadBranchesFuture = null;
    });
  }

  Future<void> _loadBranchesInternal() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final saved = _readBranchList();
      if (saved.isNotEmpty) {
        _branches = saved;
        return;
      }

      final loginJson = _readLoginJson();
      final savedCode = await clientCodeStorage.getClientCode();
      final productId = (savedCode != null && savedCode.isNotEmpty)
          ? savedCode
          : (loginJson?['Product_ID']?.toString() ??
              (loginJson?['login'] is Map
                  ? (loginJson!['login'] as Map)['Product_ID']?.toString()
                  : null) ??
              '');
      if (loginJson == null || productId.isEmpty) {
        _error = 'Unable to load branches';
        return;
      }

      final loginPayload = loginJson['login'] is Map
          ? Map<String, dynamic>.from(loginJson['login'] as Map)
          : loginJson;
      final response = await apiService.getAllBranch(
        loginJson: loginPayload,
        productId: productId,
      );
      if (response.hasError || response.result.isEmpty) {
        _error = response.error.isNotEmpty
            ? response.error
            : 'No branches found';
      } else {
        _branches = response.result;
      }
    } catch (_) {
      _error = 'Unable to load branches';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> changeBranch(Branch branch) async {
    final loginJson = _readLoginJson();
    if (loginJson == null) return false;

    final loginMap = loginJson['login'] is Map
        ? Map<String, dynamic>.from(loginJson['login'] as Map)
        : null;
    if (loginMap == null) return false;

    loginMap['Branch_Id'] = branch.ledgerId;
    loginMap['Branch_Name'] = branch.displayName;
    if (branch.defaultStockLocationId > 0) {
      loginMap['DefaultStockLocationID'] = branch.defaultStockLocationId;
    }
    final location = branch.location?.trim() ?? '';
    if (location.isNotEmpty) {
      loginMap['Loaction'] = location;
    }
    if (branch.currencyName.trim().isNotEmpty) {
      loginMap['Currency_Name'] = branch.currencyName.trim();
    }
    if (branch.currencyId > 0) {
      loginMap['Base_Currency'] = branch.baseCurrency ?? branch.currencyId;
      loginMap['Stock_Currency_ID'] =
          branch.stockCurrencyId ?? branch.currencyId;
    }

    loginJson['login'] = loginMap;
    await GetStorageData.saveString(
      GetStorageData.loginData,
      jsonEncode(loginJson),
    );
    if (branch.currencyName.trim().isNotEmpty) {
      await GetStorageData.saveString(
        GetStorageData.currencyCode,
        branch.currencyName.trim(),
      );
    }

    _branchId = branch.ledgerId;
    _branchName = branch.displayName;
    notifyListeners();
    return true;
  }

  LoginUser? _readLoginUser() {
    final json = _readLoginJson();
    if (json == null) return null;
    try {
      return LoginResult.fromJson(json).login;
    } catch (_) {
      return null;
    }
  }

  List<Branch> _readBranchList() {
    final json = _readLoginJson();
    if (json == null) return const [];
    try {
      return LoginResult.fromJson(json).branchList;
    } catch (_) {
      return const [];
    }
  }

  Map<String, dynamic>? _readLoginJson() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.toString().isEmpty) return null;
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return null;
      return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }
}
