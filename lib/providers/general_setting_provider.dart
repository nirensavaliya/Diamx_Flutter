import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/login.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

class GeneralSettingProvider extends ChangeNotifier {
  GeneralSettingProvider({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
    bool bootstrap = true,
  }) : apiService = apiService ?? ApiService.shared() {
    _restoreFromStorage();
    if (bootstrap) {
      load();
    }
  }

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  bool _isDiamxAppMailSend = false;
  bool _isLoading = false;
  bool _hasLoadedFromApi = false;

  bool get isDiamxAppMailSend => _isDiamxAppMailSend;
  bool get isLoading => _isLoading;
  bool get hasLoadedFromApi => _hasLoadedFromApi;

  Future<void> load() async {
    if (_isLoading) return;

    _isLoading = true;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      final productId = await clientCodeStorage.getClientCode();
      if (loginUser == null || productId == null || productId.isEmpty) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final response = await apiService.postRequest(
        ApiConstants.getGeneralSetting,
        data: {
          'login': loginUser.toJson(),
          'Product_ID': productId,
        },
      );

      final map = _asMap(response.data);
      if (map == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      final isSuccess = map['IsSuccess'] == true ||
          map['IsSuccess']?.toString().toLowerCase() == 'true';
      final flag = _findMailSendFlag(map);
      if (!isSuccess || flag == null) {
        _isLoading = false;
        notifyListeners();
        return;
      }

      _isDiamxAppMailSend = flag;
      _hasLoadedFromApi = true;
      await GetStorageData.saveBool(GetStorageData.diamxAppMailSend, flag);
      _isLoading = false;
      notifyListeners();
    } catch (error) {
      debugPrint('get-general-setting ERROR: $error');
      _isLoading = false;
      notifyListeners();
    }
  }

  void _restoreFromStorage() {
    final saved = GetStorageData.readBool(GetStorageData.diamxAppMailSend);
    if (saved is bool) {
      _isDiamxAppMailSend = saved;
    }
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

Map<String, dynamic>? _asMap(dynamic raw) {
  if (raw is Map<String, dynamic>) return raw;
  if (raw is Map) return Map<String, dynamic>.from(raw);
  if (raw is String && raw.trim().isNotEmpty) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      if (decoded is Map) return Map<String, dynamic>.from(decoded);
    } catch (_) {
      return null;
    }
  }
  return null;
}

bool? _findMailSendFlag(dynamic node) {
  if (node is Map) {
    if (node.containsKey('Is_DiamxApp_Mail_Send')) {
      return _asBool(node['Is_DiamxApp_Mail_Send']);
    }
    for (final value in node.values) {
      final found = _findMailSendFlag(value);
      if (found != null) return found;
    }
  } else if (node is List) {
    for (final item in node) {
      final found = _findMailSendFlag(item);
      if (found != null) return found;
    }
  }
  return null;
}

bool _asBool(dynamic value) {
  if (value == true) return true;
  if (value == false || value == null) return false;
  final text = value.toString().trim().toLowerCase();
  return text == 'true' || text == '1' || text == 'yes';
}
