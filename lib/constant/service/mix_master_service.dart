import 'dart:convert';

import '../../models/login.dart';
import '../../services/api_service.dart';
import '../../services/client_code_storage.dart';
import '../../services/get_stroage_data.dart';
import '../../utills/print_full_json.dart';
import '../api_constants.dart';
import 'jewellery_master_service.dart';

class MixMasterService {
  MixMasterService({
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  }) : apiService = apiService ?? ApiService.shared();

  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  LoginUser? _readSavedLoginUser() {
    final raw = GetStorageData.readString(GetStorageData.loginData);
    if (raw == null || raw.toString().isEmpty) return null;
    try {
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return null;
      return LoginResult.fromJson(Map<String, dynamic>.from(decoded)).login;
    } catch (_) {
      return null;
    }
  }

  /// Saari master APIs ka common call: login + Product_ID apne aap jaata hai.
  Future<List<Map<String, dynamic>>> _post(
      String endpoint, [
        Map<String, dynamic> extra = const {},
      ]) async {
    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }
    final productId = await clientCodeStorage.getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final response = await apiService.postRequest(
      endpoint,
      data: {
        'login': loginUser.toJson(),
        'Product_ID': productId,
        ...extra,
      },
    );
    final raw = response.data;
    printFullJson('$endpoint RESPONSE', raw);

    if (raw is! Map) {
      throw StateError('Invalid response from server');
    }
    if (raw['IsSessionExpire'] == true) {
      throw StateError('Session expired. Please login again.');
    }
    if (raw['IsSuccess'] == false) {
      throw StateError('${raw['Error'] ?? raw['Message']}');
    }

    return (raw['Result'] as List? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();
  }

  /// Key = MasterType_Code (jaise SHAPE), value = us type ke options.
  Future<Map<String, List<FilterOption>>> masterData() async {
    final rows = await _post(ApiConstants.getMixMasterDataList, {
      'MasterTypes': '',
    });
    rows.sort((a, b) => _order(a).compareTo(_order(b)));

    final result = <String, List<FilterOption>>{};
    for (final r in rows) {
      (result['${r['MasterType_Code']}'] ??= []).add(
        FilterOption('${r['MasterTypeValue_Id']}', '${r['DisplayName']}'),
      );
    }
    return result;
  }

  /// [shapeIds] khaali ho to saare shapes ke sizes aate hain.
  Future<List<Map<String, dynamic>>> sizes([String shapeIds = '']) async {
    final rows = await _post(ApiConstants.getMixSizeList, {
      'ShapeIds': shapeIds,
    });
    rows.sort((a, b) => _order(a).compareTo(_order(b)));
    return rows;
  }

  Future<List<FilterOption>> branches() async {
    final rows = await _post(ApiConstants.getBranchList);
    return rows
        .map((r) => FilterOption('${r['Ledger_Id']}', '${r['Ledger_Name']}'))
        .toList();
  }

  int _order(Map<String, dynamic> r) =>
      int.tryParse('${r['Display_Order']}') ?? 0;
}