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
  int _departmentId = 0;
  String _departmentName = '';
  List<Branch> _branches = [];
  List<LoginDepartment> _departments = [];
  bool _isLoading = false;
  String? _error;
  Future<void>? _loadBranchesFuture;

  int get branchId => _branchId;
  String get branchName => _branchName;
  int get departmentId => _departmentId;
  String get departmentName => _departmentName;
  List<Branch> get branches => List.unmodifiable(_branches);
  List<LoginDepartment> get departments => List.unmodifiable(_departments);
  bool get isLoading => _isLoading;
  String? get error => _error;

  void reloadFromStorage({bool notify = true}) {
    final loginUser = _readLoginUser();
    _branchId = loginUser?.branchId ?? 0;
    _branchName = loginUser?.branchName.trim() ?? '';
    _departmentId = loginUser?.departmentId ?? 0;
    _departmentName = loginUser?.departmentName.trim() ?? '';
    _departments = _readDepartments();
    _printDepartments('reload');
    if (notify) notifyListeners();
  }

  List<LoginDepartment> departmentsForPicker() {
    debugPrint(
      'DepartmentList picker total=${_departments.length} '
      'branch=$_branchId selected=$_departmentId $_departmentName',
    );
    for (final department in _departments) {
      debugPrint(
        'Department → id=${department.departmentId}, '
        'name=${department.departmentName}, '
        'code=${department.deptCode}, '
        'branch=${department.branchId}, '
        'default=${department.isDefault}',
      );
    }
    return List<LoginDepartment>.unmodifiable(_departments);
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
    _departments = _readDepartments();

    final branchDepartments = _departments
        .where((department) => department.branchId == branch.ledgerId)
        .toList();
    final currentStillValid = branchDepartments.any(
      (department) => department.departmentId == _departmentId,
    );
    if (branchDepartments.isNotEmpty && !currentStillValid) {
      final next = branchDepartments.firstWhere(
        (department) => department.isDefault,
        orElse: () => branchDepartments.first,
      );
      await _writeDepartment(next);
    } else {
      _departmentId = _readLoginUser()?.departmentId ?? _departmentId;
      _departmentName = _readLoginUser()?.departmentName.trim() ?? _departmentName;
    }

    debugPrint(
      'Branch changed → ${branch.displayName} (${branch.ledgerId}), '
      'department=$_departmentId $_departmentName',
    );
    notifyListeners();
    return true;
  }

  Future<bool> changeDepartment(LoginDepartment department) async {
    final saved = await _writeDepartment(department);
    if (!saved) return false;
    debugPrint(
      'Department changed → ${department.departmentName} '
      '(${department.departmentId}), branch=${department.branchId}',
    );
    notifyListeners();
    return true;
  }

  Future<bool> _writeDepartment(LoginDepartment department) async {
    final loginJson = _readLoginJson();
    if (loginJson == null) return false;

    final loginMap = loginJson['login'] is Map
        ? Map<String, dynamic>.from(loginJson['login'] as Map)
        : null;
    if (loginMap == null) return false;

    loginMap['Department_ID'] = department.departmentId;
    loginMap['Department_Name'] = department.departmentName;
    if (department.mfgDeptId > 0) {
      loginMap['MFG_Dept_ID'] = department.mfgDeptId;
    }

    loginJson['login'] = loginMap;
    await GetStorageData.saveString(
      GetStorageData.loginData,
      jsonEncode(loginJson),
    );

    _departmentId = department.departmentId;
    _departmentName = department.departmentName.trim();
    return true;
  }

  List<LoginDepartment> _readDepartments() {
    final json = _readLoginJson();
    if (json == null) return const [];
    try {
      return LoginResult.fromJson(json).departmentList;
    } catch (_) {
      return const [];
    }
  }

  void _printDepartments(String source) {
    debugPrint(
      'DepartmentList $source count=${_departments.length} '
      'current=$_departmentId $_departmentName branch=$_branchId',
    );
    for (final department in _departments) {
      debugPrint(
        'Department → id=${department.departmentId}, '
        'name=${department.departmentName}, '
        'code=${department.deptCode}, '
        'branch=${department.branchId} ${department.branchName}, '
        'default=${department.isDefault}, '
        'mfg=${department.mfgDeptId}',
      );
    }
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
