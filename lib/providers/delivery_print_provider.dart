import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/login.dart';
import '../models/print_template.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';

/// Shared print flow for Jewellery / Mix / Rough delivery details.
/// Print list Form_Name uses the module form name
/// (Jewellery/Mix/Rough Memo Issue or Sales Invoice).
class DeliveryPrintProvider extends ChangeNotifier {
  DeliveryPrintProvider({
    required this.formType,
    required this.tranId,
    required this.transactionNo,
    String? transactionType,
    this.clientCodeStorage = const ClientCodeStorage(),
    ApiService? apiService,
  })  : transactionType = (transactionType ?? formType).trim(),
        apiService = apiService ?? ApiService.shared();

  static const int defaultPrintId = 1;
  static const String memoFormType = 'Memo Issue';
  static const String saleFormType = 'Sale Invoice';
  static const String salesInvoiceType = 'Sales Invoice';
  static const String jewellerySalesInvoiceType = 'Jewellery Sales Invoice';
  static const String jewelleryMemoIssueType = 'Jewellery Memo Issue';
  static const String mixSalesInvoiceType = 'Mix Sales Invoice';
  static const String mixMemoIssueType = 'Mix Memo Issue';
  static const String roughSaleInvoiceType = 'Rough Sale Invoice';
  static const String roughMemoIssueType = 'Rough Memo Issue';

  final String formType;
  final String transactionType;
  final int tranId;
  final String transactionNo;
  final ClientCodeStorage clientCodeStorage;
  final ApiService apiService;

  Uint8List? _signature;
  String? _uploadedSignaturePath;
  int _printId = defaultPrintId;
  List<PrintTemplate> _printOptions = [];
  PrintTemplate? _selectedPrint;
  bool _isLoadingPrintList = false;
  String? _printListError;
  bool _isGenerating = false;
  bool _isUploadingSignature = false;
  String? _lastPdfUrl;
  String? _errorMessage;
  bool _pdfUrlMissing = false;
  String? _signatureMessage;

  Uint8List? get signature => _signature;
  String? get uploadedSignaturePath => _uploadedSignaturePath;
  int get printId => _printId;
  List<PrintTemplate> get printOptions => List.unmodifiable(_printOptions);
  PrintTemplate? get selectedPrint => _selectedPrint;
  bool get isLoadingPrintList => _isLoadingPrintList;
  String? get printListError => _printListError;
  bool get hasSignature => _signature != null;
  bool get isGenerating => _isGenerating;
  bool get isUploadingSignature => _isUploadingSignature;
  bool get isBusy =>
      _isGenerating || _isUploadingSignature || _isLoadingPrintList;
  String? get lastPdfUrl => _lastPdfUrl;
  String? get errorMessage => _errorMessage;
  bool get pdfUrlMissing => _pdfUrlMissing;
  String? get signatureMessage => _signatureMessage;

  void selectPrint(PrintTemplate? template) {
    if (template == null) return;
    _selectedPrint = template;
    _printId = template.printId;
    notifyListeners();
  }

  Future<void> loadPrintList() async {
    _isLoadingPrintList = true;
    _printListError = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _printListError = 'Login session not found. Please login again.';
        return;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _printListError = 'Product id not found.';
        return;
      }

      final loginPayload = loginUser.toJson();
      if ((loginPayload['Product_ID']?.toString() ?? '').trim().isEmpty) {
        loginPayload['Product_ID'] = productId;
      }

      final requestBody = {
        'login': loginPayload,
        'Form_Name': transactionType,
        'Product_ID': productId,
      };
      print('========== get-Print-List-detail REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestBody)..remove('login'),
        ),
      );
      print('===================================================');

      final response = await apiService.postRequest(
        ApiConstants.getPrintListDetail,
        data: requestBody,
      );

      final raw = response.data;
      print('========== get-Print-List-detail RESPONSE ==========');
      try {
        if (raw is Map || raw is List) {
          print(const JsonEncoder.withIndent('  ').convert(raw));
        } else {
          print(raw?.toString() ?? 'null');
        }
      } catch (_) {
        print(raw?.toString() ?? 'null');
      }
      print('====================================================');

      final map = raw is Map<String, dynamic>
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : null);

      if (map == null) {
        _printListError = 'Invalid response from server';
        _printOptions = [];
        _selectedPrint = null;
        return;
      }

      final error = map['Error']?.toString().trim() ?? '';
      final message = map['Message']?.toString().trim() ?? '';
      if (!_isSuccess(map) || error.isNotEmpty) {
        _printListError = error.isNotEmpty
            ? error
            : (message.isNotEmpty ? message : 'Unable to load print list');
        _printOptions = [];
        _selectedPrint = null;
        return;
      }

      final result = map['Result'];
      final list = <PrintTemplate>[];
      if (result is List) {
        for (final item in result) {
          if (item is Map) {
            final template = PrintTemplate.fromJson(
              Map<String, dynamic>.from(item),
            );
            if (template.isActive && template.printId > 0) {
              list.add(template);
            }
          }
        }
      }
      list.sort((a, b) => a.seqNo.compareTo(b.seqNo));

      _printOptions = list;
      if (list.isEmpty) {
        _selectedPrint = null;
        _printId = defaultPrintId;
        _printListError = 'No print templates found';
      } else {
        PrintTemplate selected = list.first;
        for (final item in list) {
          if (item.printId == _printId) {
            selected = item;
            break;
          }
        }
        _selectedPrint = selected;
        _printId = selected.printId;
      }
    } catch (error) {
      debugPrint('Delivery loadPrintList ERROR: $error');
      _printListError = 'Unable to load print list. Please try again.';
      _printOptions = [];
      _selectedPrint = null;
    } finally {
      _isLoadingPrintList = false;
      notifyListeners();
    }
  }

  Future<bool> uploadSignature({
    required Uint8List signatureBytes,
    required String receivePartyName,
    required String receivePartyMobileNo,
    String fileName = 'signature.png',
  }) async {
    _isUploadingSignature = true;
    _signatureMessage = null;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _signatureMessage = 'Login session not found. Please login again.';
        return false;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _signatureMessage = 'Product id not found.';
        return false;
      }

      final response = await apiService.savePrintUrlPath(
        signatureBytes: signatureBytes,
        loginJson: loginUser.toJson(),
        productId: productId,
        transactionId: tranId,
        transactionNo: transactionNo,
        transactionType: transactionType,
        printId: _printId,
        fileName: fileName,
        receivePartyName: receivePartyName.trim(),
        receivePartyMobileNo: receivePartyMobileNo.trim(),
      );

      final isSuccess = _isSuccess(response);
      final error = response['Error']?.toString().trim() ?? '';
      final message = response['Message']?.toString().trim() ?? '';

      if (!isSuccess || error.isNotEmpty) {
        _signatureMessage = error.isNotEmpty
            ? error
            : (message.isNotEmpty ? message : 'Signature upload failed');
        return false;
      }

      _signature = signatureBytes;
      _uploadedSignaturePath = _extractUploadedPath(response);
      _signatureMessage = message.isNotEmpty
          ? message
          : 'Signature uploaded successfully';
      return true;
    } catch (error) {
      debugPrint('Delivery signature upload ERROR: $error');
      _signatureMessage = 'Unable to upload signature. Please try again.';
      return false;
    } finally {
      _isUploadingSignature = false;
      notifyListeners();
    }
  }

  Future<bool> generatePdf() async {
    _isGenerating = true;
    _errorMessage = null;
    _pdfUrlMissing = false;
    notifyListeners();

    try {
      final loginUser = _readSavedLoginUser();
      if (loginUser == null) {
        _errorMessage = 'Login session not found. Please login again.';
        return false;
      }

      final productId = await clientCodeStorage.getClientCode();
      if (productId == null || productId.isEmpty) {
        _errorMessage = 'Product id not found.';
        return false;
      }

      final requestBody = {
        'login': loginUser.toJson(),
        'Obj': {
          'FormType': transactionType,
          'Tran_Id': tranId.toString(),
          'Transaction_No': transactionNo,
          'PrintID': _printId,
        },
        'Product_ID': productId,
      };
      print('========== get-Print-Url-Path REQUEST ==========');
      print(
        const JsonEncoder.withIndent('  ').convert(
          Map<String, dynamic>.from(requestBody)..remove('login'),
        ),
      );
      print('================================================');

      final response = await apiService.postRequest(
        ApiConstants.getPrintUrlPath,
        data: requestBody,
      );

      final raw = response.data;
      print('========== get-Print-Url-Path RESPONSE ==========');
      try {
        if (raw is Map || raw is List) {
          print(const JsonEncoder.withIndent('  ').convert(raw));
        } else {
          print(raw?.toString() ?? 'null');
        }
      } catch (_) {
        print(raw?.toString() ?? 'null');
      }
      print('=================================================');

      final map = raw is Map<String, dynamic>
          ? raw
          : (raw is Map ? Map<String, dynamic>.from(raw) : null);

      if (map == null) {
        _errorMessage = 'Invalid response from server';
        return false;
      }

      final error = map['Error']?.toString().trim() ?? '';
      final message = map['Message']?.toString().trim() ?? '';
      if (!_isSuccess(map) || error.isNotEmpty) {
        _errorMessage = error.isNotEmpty
            ? error
            : (message.isNotEmpty ? message : 'Unable to get print PDF');
        return false;
      }

      final pdfUrl = map['Result']?.toString().trim() ?? '';
      if (pdfUrl.isEmpty) {
        _errorMessage = 'Print PDF url not found';
        _pdfUrlMissing = true;
        return false;
      }

      _lastPdfUrl = pdfUrl;
      return true;
    } catch (error) {
      debugPrint('Delivery PDF ERROR: $error');
      _errorMessage = 'Unable to generate PDF. Please try again.';
      return false;
    } finally {
      _isGenerating = false;
      notifyListeners();
    }
  }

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

  String? _extractUploadedPath(Map<String, dynamic> response) {
    final result = response['Result'];
    if (result is String && result.isNotEmpty) return result;
    if (result is Map) {
      final map = Map<String, dynamic>.from(result);
      return map['SignaturePath']?.toString() ??
          map['Path']?.toString() ??
          map['Url']?.toString() ??
          map['url']?.toString();
    }
    return null;
  }

  bool _isSuccess(Map<String, dynamic> response) {
    final value = response['IsSuccess'];
    if (value is bool) return value;
    if (value is String) return value.toLowerCase() == 'true';
    if (value is num) return value != 0;
    return false;
  }
}
