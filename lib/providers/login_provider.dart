import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/branch.dart';
import '../models/login.dart';
import '../providers/permission_provider.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class LoginProvider extends ChangeNotifier {
  LoginProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared() {
    loadBranches();
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  final TextEditingController usernameController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool _isPasswordVisible = false;
  bool _isLoading = false;
  bool _isBranchesLoading = false;
  String? _usernameError;
  String? _passwordError;
  String? _branchError;
  String? _branchesError;
  String? _loginError;
  List<Branch> _branches = [];
  Branch? _selectedBranch;
  LoginResult? _loginResult;

  bool get isPasswordVisible => _isPasswordVisible;
  bool get isLoading => _isLoading;
  bool get isBranchesLoading => _isBranchesLoading;
  String? get usernameError => _usernameError;
  String? get passwordError => _passwordError;
  String? get branchError => _branchError;
  String? get branchesError => _branchesError;
  String? get loginError => _loginError;
  List<Branch> get branches => List.unmodifiable(_branches);
  Branch? get selectedBranch => _selectedBranch;
  LoginResult? get loginResult => _loginResult;

  bool _canOpenAdminDashboard = false;
  bool _canOpenDeliveryDashboard = false;

  String? _permissionError;

  bool get canOpenAdminDashboard => _canOpenAdminDashboard;
  bool get canOpenDeliveryDashboard => _canOpenDeliveryDashboard;
  String? get permissionError => _permissionError;


  // ---- Two factor auth (memory only, never written to storage) ----
  Map<String, dynamic>? _rawLogin; // "login" object exactly as the API sent it
  LoginResult? _pendingResult;
  String? _pendingPassword;
  String? _pendingProductId;
  bool _isVerifyingOtp = false;
  String? _otpError;

  bool get isVerifyingOtp => _isVerifyingOtp;
  String? get otpError => _otpError;
  bool get requiresTwoFa => _pendingResult != null;
  /// Clears the saved company (client) code so the user can enter another one.
  Future<void> changeCompanyCode() async {
    await clientCodeStorage.clearClientCode();
  }

  void togglePasswordVisibility() {
    _isPasswordVisible = !_isPasswordVisible;
    notifyListeners();
  }

  void selectBranch(Branch? branch) {
    _selectedBranch = branch;
    _branchError = null;
    notifyListeners();
  }

  Future<BranchListResponse> getAllBranches({
    required String productId,
    int userId = 0,
  }) async {
    final response = await apiService.postRequest(
      ApiConstants.getAllBranch,
      data: {'Product_ID': productId, 'UserID': userId},
    );

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return BranchListResponse.fromJson(raw);
    }
    if (raw is Map) {
      return BranchListResponse.fromJson(Map<String, dynamic>.from(raw));
    }

    return const BranchListResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      result: [],
    );
  }

  Future<LoginApiResponse> postLogin({
    required String productId,
    required String loginName,
    required String password,
    required int branchId,
  }) async {
    final response = await apiService.postRequest(
      ApiConstants.login,
      data: {
        'loginModel': {
          'LoginName': loginName,
          'Password': password,
          'BranchID': branchId,
          'OTP': 0,
          'UserOTP': 0,
        },
        'Product_ID': productId,
      },
    );

    final raw = response.data;
    Map<String, dynamic>? rawMap;
    if (raw is Map<String, dynamic>) {
      rawMap = raw;
    } else if (raw is Map) {
      rawMap = Map<String, dynamic>.from(raw);
    }

    if (rawMap != null) {
      final result = rawMap['Result'];
      if (result is Map && result['login'] is Map) {
        _rawLogin = Map<String, dynamic>.from(result['login'] as Map);
      }
      return LoginApiResponse.fromJson(rawMap);
    }

    return const LoginApiResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  Future<void> loadBranches() async {
    _isBranchesLoading = true;
    _branchesError = null;
    _branches = [];
    _selectedBranch = null;
    notifyListeners();

    try {
      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _branchesError =
            'Product id not found. Please enter client code again.';
        _isBranchesLoading = false;
        notifyListeners();
        return;
      }

      final response = await getAllBranches(productId: productId);

      if (response.hasError && response.result.isEmpty) {
        _branchesError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                  ? response.message
                  : 'Unable to load branches');
        _isBranchesLoading = false;
        notifyListeners();
        return;
      }

      _branches = response.result
          .where((branch) => branch.displayName.isNotEmpty)
          .toList();

      if (_branches.isEmpty) {
        _branchesError = response.message.isNotEmpty
            ? response.message
            : 'No branches found for this product';
      }

      _isBranchesLoading = false;
      notifyListeners();
    } catch (_) {
      _branchesError = 'Unable to load branches. Please try again.';
      _isBranchesLoading = false;
      notifyListeners();
    }
  }

  Future<bool> login() async {
    _usernameError = usernameController.text.trim().isEmpty
        ? 'Username is required'
        : null;
    _passwordError = passwordController.text.isEmpty
        ? 'Password is required'
        : null;
    _branchError = _selectedBranch == null ? 'Branch is required' : null;
    _loginError = null;
    cancelTwoFa();
    notifyListeners();

    if (_usernameError != null ||
        _passwordError != null ||
        _branchError != null) {
      return false;
    }

    _isLoading = true;
    notifyListeners();

    try {
      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _loginError = 'Product id not found. Please enter client code again.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      final response = await postLogin(
        productId: productId,
        loginName: usernameController.text.trim(),
        password: passwordController.text,
        branchId: _selectedBranch!.ledgerId,
      );

      if (!response.isLoginSuccess || response.result == null) {
        _loginError = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                  ? response.message
                  : 'Login failed. Please try again.');
        cancelTwoFa();
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (response.result!.login.twoFaAuth) {
        if (_rawLogin == null) {
          _loginError = 'Login failed. Please try again.';
          cancelTwoFa();
          _isLoading = false;
          notifyListeners();
          return false;
        }
        _pendingResult = response.result;
        _pendingPassword = passwordController.text;
        _pendingProductId = productId;
        _isLoading = false;
        notifyListeners();
        return true;
      }

      await _finishLogin(
        response.result!,
        passwordController.text,
        productId,
      );
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (_) {
      _loginError = 'Unable to login. Please try again.';
      cancelTwoFa();
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> _saveLoginSession(LoginResult result) async {
    final user = result.login;
    await GetStorageData.saveString(
      GetStorageData.loginData,
      jsonEncode(result.toJson()),
    );
    await GetStorageData.saveString(
      GetStorageData.token,
      user.loginToken,
    );
    await GetStorageData.saveString(
      GetStorageData.userId,
      user.userId.toString(),
    );
    await GetStorageData.saveString(
      GetStorageData.currencyCode,
      user.currencyName,
    );
  }

  Future<void> _loadFormPermissions({
    required LoginUser loginUser,
    required String productId,
  }) async {
    try {
      final permissionProvider = PermissionProvider(bootstrap: false);
      final response = await permissionProvider.fetchUserPermissions(
        loginUser: loginUser,
        productId: productId,
      );
      if (response.isPermissionSuccess) {
        await PermissionProvider.savePermissions(response.permissions);
      }
    } catch (_) {
      // Home will retry; don't block login.
    }
  }


  /// POST verify-TwoFA. The session is saved only when this succeeds.
  Future<bool> verifyOtp(String otp) async {
    if (_isVerifyingOtp) return false;

    final result = _pendingResult;
    final login = _rawLogin;
    final password = _pendingPassword;
    final productId = _pendingProductId;
    if (result == null ||
        login == null ||
        password == null ||
        productId == null) {
      _otpError = 'Session expired. Please login again.';
      notifyListeners();
      return false;
    }

    _isVerifyingOtp = true;
    _otpError = null;
    notifyListeners();

    try {
      final requestData = {
        'login': login,
        'OTP': otp,
        'Product_ID': productId,
      };

      debugPrint('========== VERIFY 2FA REQUEST ==========');
      debugPrint('URL: ${ApiConstants.verifyTwoFA}');
      debugPrint('REQUEST: ${const JsonEncoder.withIndent('  ').convert(requestData)}');

      final response = await apiService.postRequest(
        ApiConstants.verifyTwoFA,
        data: requestData,
      );

      final raw = response.data;

      final bodyStatus = raw is Map ? '${raw['StatusCode']}' : '';
      if (response.statusCode == 204 || bodyStatus == '204') {
        _otpError = 'Incorrect Code. Please try again.';
        return false;
      }
      if (raw is! Map || raw['IsSuccess'] != true) {
        final error = raw is Map ? '${raw['Error'] ?? ''}' : '';
        final message = raw is Map ? '${raw['Message'] ?? ''}' : '';
        _otpError = error.isNotEmpty
            ? error
            : (message.isNotEmpty ? message : 'Invalid code. Please try again.');
        return false;
      }

      await _finishLogin(result, password, productId);
      cancelTwoFa();
      return true;
    } catch (e) {
      debugPrint('Verify 2FA error: $e');
      _otpError = 'Unable to verify the code. Please try again.';
      return false;
    } finally {
      _isVerifyingOtp = false;
      notifyListeners();
    }
  }

  /// Drops the half-finished login (back from the OTP screen).
  void cancelTwoFa() {
    _pendingResult = null;
    _rawLogin = null;
    _pendingPassword = null;
    _pendingProductId = null;
    _otpError = null;
  }

  void clearOtpError() {
    if (_otpError == null) return;
    _otpError = null;
    notifyListeners();
  }

  /// Saves the session, password and permissions.
  Future<void> _finishLogin(
      LoginResult result,
      String password,
      String productId,
      ) async {
    await _saveLoginSession(result);
    // Needed to call the login API again when the user changes branch.
    await GetStorageData.saveString(GetStorageData.loginPassword, password);

    for (final department in result.departmentList) {
      debugPrint(
        'Login Department → id=${department.departmentId}, '
            'name=${department.departmentName}, '
            'code=${department.deptCode}, '
            'branch=${department.branchId} ${department.branchName}, '
            'default=${department.isDefault}, '
            'mfg=${department.mfgDeptId}',
      );
    }
    await _loadFormPermissions(loginUser: result.login, productId: productId);
    _loginResult = result;
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }
}
