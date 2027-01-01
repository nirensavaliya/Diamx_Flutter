import 'dart:convert';

import '../../models/login.dart';
import '../../services/api_service.dart';
import '../../services/client_code_storage.dart';
import '../../services/get_stroage_data.dart';
import '../../utills/print_full_json.dart';
import '../api_constants.dart';

/// Dropdown ka ek option.
class FilterOption {
  final String id;
  final String name;

  const FilterOption(this.id, this.name);
}

class JewelleryMasterService {
  /// Metal name -> GoldType_Id (search filter ke Metal_ID ke liye).
  final Map<String, String> metalIds = {};

  JewelleryMasterService({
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

  /// Saare master types. Key = MasterType_Code (lowercase, bina space/_).
  Future<Map<String, List<FilterOption>>> masterData() async {
    final rows = await _post(ApiConstants.getJewelleryMasterDataList, {'MasterTypes': ''});
    rows.sort((a, b) => _order(a).compareTo(_order(b)));

    final result = <String, List<FilterOption>>{};
    for (final r in rows) {
      final key = '${r['MasterType_Code']}'
          .toLowerCase()
          .replaceAll(RegExp(r'[\s_]'), '');
      (result[key] ??= []).add(
        FilterOption('${r['MasterTypeValue_Id']}', '${r['DisplayName']}'),
      );
    }
    return result;
  }

  Future<List<FilterOption>> subTypes(String typeId) async {
    final rows = await _post(ApiConstants.getJewellerySubTypeList, {
      'J_MasterTypeValue_Id': typeId,
    });
    return rows
        .map(
          (r) => FilterOption(
        '${r['J_MasterSubTypeValue_Id']}',
        '${r['MasterSubTypeValue']}',
      ),
    )
        .toList();
  }

  Future<List<FilterOption>> categories() async {
    final rows = await _post(ApiConstants.getJewelleryCategoryList);
    rows.sort((a, b) => _order(a).compareTo(_order(b)));
    return rows
        .where((r) => r['IsActive'] != false)
        .map((r) => FilterOption('${r['Category_ID']}', '${r['Category_Name']}'))
        .toList();
  }

  Future<List<FilterOption>> metals() async {
    final rows = await _post(ApiConstants.getJewelleryMetalList);
    final unique = <String, FilterOption>{};
    for (final r in rows) {
      final metal = '${r['Metal']}';
      unique[metal] = FilterOption(metal, metal);
      metalIds[metal] = '${r['GoldType_Id']}';
    }
    return unique.values.toList();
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