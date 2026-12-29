import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/branch.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import 'permission_provider.dart';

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
  int _yearId = 0;
  String _yearName = '';
  List<Branch> _branches = [];
  List<LoginDepartment> _departments = [];
  List<LoginYear> _years = [];
  bool _isLoading = false;
  String? _error;
  Future<void>? _loadBranchesFuture;

  int get branchId => _branchId;
  String get branchName => _branchName;
  int get departmentId => _departmentId;
  String get departmentName => _departmentName;
  int get yearId => _yearId;
  String get yearName => _yearName;
  List<Branch> get branches => List.unmodifiable(_branches);
  List<LoginDepartment> get departments => List.unmodifiable(_departments);
  List<LoginYear> get years => List.unmodifiable(_years);
  bool get isLoading => _isLoading;
  String? get error => _error;

  void reloadFromStorage({bool notify = true}) {
    final loginUser = _readLoginUser();
    _branchId = loginUser?.branchId ?? 0;
    _branchName = loginUser?.branchName.trim() ?? '';
    _departmentId = loginUser?.departmentId ?? 0;
    _departmentName = loginUser?.departmentName.trim() ?? '';
    _yearId = loginUser?.yearId ?? 0;
    _yearName = loginUser?.yearName.trim() ?? '';
    _departments = _readDepartments();
    _years = _readYears();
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

  List<LoginYear> yearsForPicker() {
    final active = _years.where((year) => year.isActive).toList();
    return List<LoginYear>.unmodifiable(active.isNotEmpty ? active : _years);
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

  /// Password saved at login, or empty for users who logged in before the app
  /// started saving it.
  String get savedPassword =>
      GetStorageData.readString(GetStorageData.loginPassword)?.toString() ?? '';

  /// Logs in again on [branch] and replaces the saved login JSON.
  /// Returns null on success, otherwise the error to show. On failure the
  /// current login and branch stay as they are.
  Future<String?> changeBranch(
    Branch branch, {
    required String password,
  }) async {
    const genericError = 'Unable to change branch. Please try again.';
    final loginUser = _readLoginUser();
    final productId = await clientCodeStorage.getClientCode();
    if (loginUser == null || productId == null || productId.isEmpty) {
      return genericError;
    }

    apiService.pauseAutoLogout = true;
    try {
      final raw = (await apiService.postRequest(
        ApiConstants.login,
        data: {
          'loginModel': {
            'LoginName': loginUser.loginName,
            'Password': password,
            'BranchID': branch.ledgerId,
            'OTP': 0,
            'UserOTP': 0,
          },
          'Product_ID': productId,
        },
      ))
          .data;
      if (raw is! Map) return genericError;

      final response =
          LoginApiResponse.fromJson(Map<String, dynamic>.from(raw));
      final result = response.result;
      if (!response.isLoginSuccess || result == null) {
        // The saved password may be outdated, so ask for it next time.
        await GetStorageData.removeData(GetStorageData.loginPassword);
        if (response.error.isNotEmpty) return response.error;
        return response.message.isNotEmpty ? response.message : genericError;
      }

      await _saveLogin(result, password);
      await _loadPermissions(result.login, productId);
      reloadFromStorage();
      return null;
    } catch (error) {
      debugPrint('Branch change login failed: $error');
      return genericError;
    } finally {
      apiService.pauseAutoLogout = false;
    }
  }

  Future<void> _saveLogin(LoginResult result, String password) async {
    final user = result.login;
    await GetStorageData.saveString(
      GetStorageData.loginData,
      jsonEncode(result.toJson()),
    );
    await GetStorageData.saveString(GetStorageData.token, user.loginToken);
    await GetStorageData.saveString(
      GetStorageData.userId,
      user.userId.toString(),
    );
    await GetStorageData.saveString(
      GetStorageData.currencyCode,
      user.currencyName,
    );
    await GetStorageData.saveString(GetStorageData.loginPassword, password);
  }

  Future<void> _loadPermissions(LoginUser user, String productId) async {
    try {
      final response = await PermissionProvider(
        apiService: apiService,
        bootstrap: false,
      ).fetchUserPermissions(loginUser: user, productId: productId);
      if (response.isPermissionSuccess) {
        await PermissionProvider.savePermissions(response.permissions);
      }
    } catch (error) {
      debugPrint('Branch change permissions failed: $error');
    }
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

  Future<bool> changeYear(LoginYear year) async {
    final loginJson = _readLoginJson();
    if (loginJson == null) return false;

    final loginMap = loginJson['login'] is Map
        ? Map<String, dynamic>.from(loginJson['login'] as Map)
        : null;
    if (loginMap == null) return false;

    loginMap['YearID'] = year.id;
    loginMap['YearName'] = year.yearName;
    if (year.fromDate.trim().isNotEmpty) {
      loginMap['FromYear'] = year.fromDate.trim();
    }
    if (year.toDate.trim().isNotEmpty) {
      loginMap['ToYear'] = year.toDate.trim();
    }

    loginJson['login'] = loginMap;
    await GetStorageData.saveString(
      GetStorageData.loginData,
      jsonEncode(loginJson),
    );

    _yearId = year.id;
    _yearName = year.yearName.trim();
    debugPrint('Year changed → ${year.yearName} (${year.id})');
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

  List<LoginYear> _readYears() {
    final json = _readLoginJson();
    if (json == null) return const [];
    try {
      return LoginResult.fromJson(json).yearList;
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
