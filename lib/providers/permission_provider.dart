import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/form_permission.dart';
import '../models/login.dart';
import '../routes/app_routes.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class PermissionProvider extends ChangeNotifier {
  PermissionProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
    bool bootstrap = true,
  }) : apiService = apiService ?? ApiService.shared() {
    _restoreFromStorage();
    if (bootstrap) {
      loadPermissions();
    }
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  Map<String, FormPermission> _byCode = {};
  bool _isLoading = false;
  bool _hasLoadedFromApi = false;
  String? _error;

  bool get isLoading => _isLoading;
  bool get hasLoadedFromApi => _hasLoadedFromApi;
  String? get error => _error;
  List<FormPermission> get permissions =>
      List.unmodifiable(_byCode.values.toList());

  bool get canViewMemoDelivery => canView(FormCodes.memoDelivery);
  bool get canViewSaleDelivery => canView(FormCodes.saleDelivery);
  bool get canViewMemoOfficeDelivery =>
      canView(FormCodes.memoOfficeDelivery);
  bool get canViewSaleOfficeDelivery =>
      canView(FormCodes.saleOfficeDelivery);

  bool get canViewJewelleryMemoDelivery =>
      canView(FormCodes.jewelleryMemoDelivery);
  bool get canViewJewelleryMemoOfficeDelivery =>
      canView(FormCodes.jewelleryMemoOfficeDelivery);
  bool get canViewJewellerySaleDelivery =>
      canView(FormCodes.jewellerySaleDelivery);
  bool get canViewJewellerySaleOfficeDelivery =>
      canView(FormCodes.jewellerySaleOfficeDelivery);

  bool get canViewMixMemoDelivery => canView(FormCodes.mixMemoDelivery);
  bool get canViewMixMemoOfficeDelivery =>
      canView(FormCodes.mixMemoOfficeDelivery);
  bool get canViewMixSaleDelivery => canView(FormCodes.mixSaleDelivery);
  bool get canViewMixSaleOfficeDelivery =>
      canView(FormCodes.mixSaleOfficeDelivery);

  bool get canViewRoughMemoDelivery => canView(FormCodes.roughMemoDelivery);
  bool get canViewRoughMemoOfficeDelivery =>
      canView(FormCodes.roughMemoOfficeDelivery);
  bool get canViewRoughSaleDelivery => canView(FormCodes.roughSaleDelivery);
  bool get canViewRoughSaleOfficeDelivery =>
      canView(FormCodes.roughSaleOfficeDelivery);

  bool get canViewMemoReturnDelivery =>
      canView(FormCodes.memoReturnDelivery);
  bool get canViewMemoReturnOfficeDelivery =>
      canView(FormCodes.memoReturnOfficeDelivery);
  bool get canViewSaleReturnDelivery =>
      canView(FormCodes.saleReturnDelivery);
  bool get canViewSaleReturnOfficeDelivery =>
      canView(FormCodes.saleReturnOfficeDelivery);

  bool get canViewJewelleryMemoReturnDelivery =>
      canView(FormCodes.jewelleryMemoReturnDelivery);
  bool get canViewJewelleryMemoReturnOfficeDelivery =>
      canView(FormCodes.jewelleryMemoReturnOfficeDelivery);
  bool get canViewJewellerySaleReturnDelivery =>
      canView(FormCodes.jewellerySaleReturnDelivery);
  bool get canViewJewellerySaleReturnOfficeDelivery =>
      canView(FormCodes.jewellerySaleReturnOfficeDelivery);

  bool get canViewMixMemoReturnDelivery =>
      canView(FormCodes.mixMemoReturnDelivery);
  bool get canViewMixMemoReturnOfficeDelivery =>
      canView(FormCodes.mixMemoReturnOfficeDelivery);
  bool get canViewMixSaleReturnDelivery =>
      canView(FormCodes.mixSaleReturnDelivery);
  bool get canViewMixSaleReturnOfficeDelivery =>
      canView(FormCodes.mixSaleReturnOfficeDelivery);

  bool get canViewRoughMemoReturnDelivery =>
      canView(FormCodes.roughMemoReturnDelivery);
  bool get canViewRoughMemoReturnOfficeDelivery =>
      canView(FormCodes.roughMemoReturnOfficeDelivery);
  bool get canViewRoughSaleReturnDelivery =>
      canView(FormCodes.roughSaleReturnDelivery);
  bool get canViewRoughSaleReturnOfficeDelivery =>
      canView(FormCodes.roughSaleReturnOfficeDelivery);

  /// Home card: show if Stock form OR any module delivery form is viewable.
  bool get canAccessMemoDeliveryScreen =>
      canViewMemoDelivery ||
      canViewJewelleryMemoDelivery ||
      canViewMixMemoDelivery ||
      canViewRoughMemoDelivery;

  bool get canAccessSaleDeliveryScreen =>
      canViewSaleDelivery ||
      canViewJewellerySaleDelivery ||
      canViewMixSaleDelivery ||
      canViewRoughSaleDelivery;

  bool get canAccessMemoOfficeDeliveryScreen =>
      canViewMemoOfficeDelivery ||
      canViewJewelleryMemoOfficeDelivery ||
      canViewMixMemoOfficeDelivery ||
      canViewRoughMemoOfficeDelivery;

  bool get canAccessSaleOfficeDeliveryScreen =>
      canViewSaleOfficeDelivery ||
      canViewJewellerySaleOfficeDelivery ||
      canViewMixSaleOfficeDelivery ||
      canViewRoughSaleOfficeDelivery;

  bool get canAccessMemoReturnScreen =>
      canViewMemoReturnDelivery ||
      canViewJewelleryMemoReturnDelivery ||
      canViewMixMemoReturnDelivery ||
      canViewRoughMemoReturnDelivery;

  bool get canAccessSaleReturnScreen =>
      canViewSaleReturnDelivery ||
      canViewJewellerySaleReturnDelivery ||
      canViewMixSaleReturnDelivery ||
      canViewRoughSaleReturnDelivery;

  bool get canAccessMemoReturnOfficeScreen =>
      canViewMemoReturnOfficeDelivery ||
      canViewJewelleryMemoReturnOfficeDelivery ||
      canViewMixMemoReturnOfficeDelivery ||
      canViewRoughMemoReturnOfficeDelivery;

  bool get canAccessSaleReturnOfficeScreen =>
      canViewSaleReturnOfficeDelivery ||
      canViewJewellerySaleReturnOfficeDelivery ||
      canViewMixSaleReturnOfficeDelivery ||
      canViewRoughSaleReturnOfficeDelivery;

  bool get hasAnyReturnScreen =>
      canAccessMemoReturnScreen ||
      canAccessSaleReturnScreen ||
      canAccessMemoReturnOfficeScreen ||
      canAccessSaleReturnOfficeScreen;

  bool get canPrintMemoDelivery => canPrint(FormCodes.memoDelivery);
  bool get canPrintSaleDelivery => canPrint(FormCodes.saleDelivery);
  bool get canPrintMemoOfficeDelivery =>
      canPrint(FormCodes.memoOfficeDelivery);
  bool get canPrintSaleOfficeDelivery =>
      canPrint(FormCodes.saleOfficeDelivery);


  /// After a successful API load, missing form = no access.
  /// Before first successful load, keep cards visible (fail-open).
  bool canView(String formCode) {
    final permission = _byCode[formCode];
    if (permission != null) return permission.canView;
    if (!_hasLoadedFromApi) return true;
    return false;
  }

  bool canPrint(String formCode) {
    final permission = _byCode[formCode];
    if (permission != null) return permission.canPrint;
    if (!_hasLoadedFromApi) return true;
    return false;
  }

  FormPermission? permissionFor(String formCode) => _byCode[formCode];

  Future<void> loadPermissions() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _error = 'Session or product id missing';
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await fetchUserPermissions(
        loginUser: loginUser,
        productId: productId,
      );

      if (!response.isPermissionSuccess) {
        _error = response.error.isNotEmpty
            ? response.error
            : (response.message.isNotEmpty
                ? response.message
                : 'Unable to load permissions');
        _isLoading = false;
        notifyListeners();
        return;
      }

      await savePermissions(response.permissions);
      _applyPermissions(response.permissions);
      _hasLoadedFromApi = true;
      _isLoading = false;
      notifyListeners();
    } catch (_) {
      _error = 'Unable to load permissions';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<FormPermissionListResponse> fetchUserPermissions({
    required LoginUser loginUser,
    required String productId,
  }) async {
    final response = await apiService.postRequest(
      ApiConstants.getUserPermission,
      data: {
        'login': loginUser.toJson(),
        'Product_ID': productId,
      },
    );

    final raw = response.data;
    if (raw is Map<String, dynamic>) {
      return FormPermissionListResponse.fromJson(raw);
    }
    if (raw is Map) {
      return FormPermissionListResponse.fromJson(
        Map<String, dynamic>.from(raw),
      );
    }

    return const FormPermissionListResponse(
      message: 'Invalid response from server',
      error: 'Invalid response from server',
      permissions: [],
      isSessionExpire: false,
      isSuccess: false,
      statusCode: '',
    );
  }

  static Future<void> savePermissions(List<FormPermission> permissions) async {
    await GetStorageData.saveString(
      GetStorageData.formPermissions,
      jsonEncode(permissions.map((e) => e.toJson()).toList()),
    );
  }

  static Future<void> clearPermissions() async {
    await GetStorageData.removeData(GetStorageData.formPermissions);
  }

  /// Storage me saved form permissions (login ke waqt save hote hain).
  static List<FormPermission> readSavedPermissions() {
    final raw = GetStorageData.readString(GetStorageData.formPermissions);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return const [];
      return decoded
          .whereType<Map>()
          .map((e) => FormPermission.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Login / splash ke baad kaunsi screen khulegi, saved permissions se decide hota hai.
  /// - `Dashboard` Can_View == true        → admin dashboard
  /// - `DeliveryDashboard` Can_View == true → main screen
  /// - dono false / missing                → null (no access)
  static String? resolveLandingRoute() {
    final byCode = {
      for (final permission in readSavedPermissions())
        if (permission.formCode.isNotEmpty) permission.formCode: permission,
    };
    bool canViewForm(String formCode) => byCode[formCode]?.canView ?? false;

    if (canViewForm(FormCodes.dashboard)) return AppRoutes.adminDashboard;
    if (canViewForm(FormCodes.deliveryDashboard)) return AppRoutes.main;
    return null;
  }

  void _restoreFromStorage() {
    final permissions = readSavedPermissions();
    if (permissions.isEmpty) return;
    _applyPermissions(permissions);
    _hasLoadedFromApi = true;
  }

  /// Re-read saved form permissions (e.g. after login).
  void reloadFromStorage() {
    final permissions = readSavedPermissions();
    _applyPermissions(permissions);
    _hasLoadedFromApi = permissions.isNotEmpty;
    notifyListeners();
  }

  void _applyPermissions(List<FormPermission> permissions) {
    _byCode = {
      for (final permission in permissions)
        if (permission.formCode.isNotEmpty) permission.formCode: permission,
    };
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
}
