import 'dart:convert';

import 'package:flutter/material.dart';

import '../constant/api_constants.dart';
import '../models/login.dart';
import '../providers/delivery_print_provider.dart';
import '../services/api_service.dart';
import '../services/client_code_storage.dart';
import '../services/get_stroage_data.dart';
import '../utills/app_permissions.dart';
import '../widgets/app_loader.dart';
import 'app_toast.dart';

bool _emailSignatureSending = false;

String deliveryEmailTransactionType({
  required String moduleId,
  required bool isMemo,
}) {
  if (isMemo) {
    if (moduleId == AppPermissions.moduleJewellery) {
      return DeliveryPrintProvider.jewelleryMemoIssueType;
    }
    if (moduleId == AppPermissions.moduleMix) {
      return DeliveryPrintProvider.mixMemoIssueType;
    }
    if (moduleId == AppPermissions.moduleRough) {
      return DeliveryPrintProvider.roughMemoIssueType;
    }
    return DeliveryPrintProvider.memoFormType;
  }

  if (moduleId == AppPermissions.moduleJewellery) {
    return DeliveryPrintProvider.jewellerySalesInvoiceType;
  }
  if (moduleId == AppPermissions.moduleMix) {
    return DeliveryPrintProvider.mixSalesInvoiceType;
  }
  if (moduleId == AppPermissions.moduleRough) {
    return DeliveryPrintProvider.roughSaleInvoiceType;
  }
  return DeliveryPrintProvider.salesInvoiceType;
}

Future<void> sendEmailSignature({
  required BuildContext context,
  required int transactionId,
  required String transactionType,
}) async {
  if (_emailSignatureSending) return;

  if (transactionId <= 0) {
    Utils().showToast(
      context: context,
      title: 'Error',
      message: 'Transaction id not found.',
      isSuccess: false,
    );
    return;
  }

  _emailSignatureSending = true;
  AppLoader.show(context, message: 'Sending email...');

  String? successMessage;
  String? errorMessage;

  try {
    final loginUser = _readSavedLoginUser();
    if (loginUser == null) {
      throw StateError('Login session not found. Please login again.');
    }

    final productId = await const ClientCodeStorage().getClientCode();
    if (productId == null || productId.isEmpty) {
      throw StateError('Product id not found.');
    }

    final loginPayload = loginUser.toJson();
    if ((loginPayload['Product_ID']?.toString() ?? '').trim().isEmpty) {
      loginPayload['Product_ID'] = productId;
    }

    final requestBody = {
      'login': loginPayload,
      'Obj': {
        'Transaction_ID': transactionId.toString(),
        'Transaction_Type': transactionType,
      },
      'Product_ID': productId,
    };

    debugPrint('========== send-email-signature REQUEST ==========');
    debugPrint(
      const JsonEncoder.withIndent('  ').convert(
        Map<String, dynamic>.from(requestBody)..remove('login'),
      ),
    );

    final response = await ApiService.shared().postRequest(
      ApiConstants.sendEmailSignature,
      data: requestBody,
    );

    final map = _asMap(response.data);
    debugPrint('========== send-email-signature RESPONSE ==========');
    debugPrint(map?.toString() ?? response.data?.toString() ?? 'null');

    if (map == null) {
      throw StateError('Invalid response from server');
    }

    final statusCode = response.statusCode ?? 0;
    final error = map['Error']?.toString().trim() ?? '';
    final message = map['Message']?.toString().trim() ?? '';
    final isSuccess = map['IsSuccess'] == true ||
        map['IsSuccess']?.toString().toLowerCase() == 'true';

    if (statusCode >= 400 || !isSuccess || error.isNotEmpty) {
      errorMessage = error.isNotEmpty
          ? error
          : (message.isNotEmpty ? message : 'Unable to send email.');
    } else {
      successMessage =
          message.isNotEmpty ? message : 'Email sent successfully.';
    }
  } catch (error) {
    final text = error.toString().replaceFirst('Bad state: ', '').trim();
    errorMessage = text.isNotEmpty ? text : 'Unable to send email.';
  } finally {
    AppLoader.hide();
    _emailSignatureSending = false;
  }

  if (!context.mounted) return;

  if (errorMessage != null) {
    Utils().showToast(
      context: context,
      title: 'Error',
      message: errorMessage,
      isSuccess: false,
    );
    return;
  }

  Utils().showToast(
    context: context,
    title: 'Success',
    message: successMessage ?? 'Email sent successfully.',
    isSuccess: true,
  );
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
