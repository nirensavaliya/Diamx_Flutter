import 'package:flutter/material.dart';

double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => (v ?? '').toString();

class AdminJewelleryMemoSummary {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final int totalQty;
  final double totalMetalWeight;
  final double totalExtraMetalWeight;
  final double totalStoneWeight;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final String status;
  final String partyName;

  const AdminJewelleryMemoSummary({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.totalQty,
    required this.totalMetalWeight,
    required this.totalExtraMetalWeight,
    required this.totalStoneWeight,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.status,
    required this.partyName,
  });

  factory AdminJewelleryMemoSummary.fromJson(Map<String, dynamic> j) =>
      AdminJewelleryMemoSummary(
        memoId: _toInt(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
        totalQty: _toInt(j['Total_Qty']),
        totalMetalWeight: _toDouble(j['Total_Metal_Weight']),
        totalExtraMetalWeight: _toDouble(j['Total_Extra_Metal_Weight']),
        totalStoneWeight: _toDouble(j['Total_Stone_Weight']),
        totalAmt: _toDouble(j['Total_Amt']),
        netAmt: _toDouble(j['Net_Amt']),
        grossAmt: _toDouble(j['Gross_Amt']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewelleryMemoSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final List<AdminJewelleryMemoSummary> rows;

  const AdminJewelleryMemoSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList && !isSessionExpire;

  factory AdminJewelleryMemoSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewelleryMemoSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminJewelleryMemoSummary.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

/// COMPLETE -> green, PENDING -> orange, baaki -> blue
Color jewelleryStatusColor(String status) {
  switch (status.trim().toUpperCase()) {
    case 'COMPLETE':
      return const Color(0xFF269B5B);
    case 'PENDING':
      return const Color(0xFFE58A32);
    default:
      return const Color(0xFF3269C8);
  }
}

//jewellery details model
class AdminJewelleryMemoDetailItem {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final int stockId;
  final String jewelleryNo;
  final String jewelleryName;
  final String type;
  final String subType;
  final String lab;
  final String labReportNo;
  final double metalWeight;
  final double totalMetalGrossWeight;
  final double extraMetalWeight;
  final int stonePcs;
  final double stoneWeight;
  final double memoAmt;
  final double finalAmt;
  final String jewellerySize;
  final String location;
  final String metal;
  final double metalRate;
  final double metalAmt;
  final String otherMetal;
  final double extraMetalAmt;
  final double finalCost;
  final String status;
  final String partyName;

  const AdminJewelleryMemoDetailItem({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.stockId,
    required this.jewelleryNo,
    required this.jewelleryName,
    required this.type,
    required this.subType,
    required this.lab,
    required this.labReportNo,
    required this.metalWeight,
    required this.totalMetalGrossWeight,
    required this.extraMetalWeight,
    required this.stonePcs,
    required this.stoneWeight,
    required this.memoAmt,
    required this.finalAmt,
    required this.jewellerySize,
    required this.location,
    required this.metal,
    required this.metalRate,
    required this.metalAmt,
    required this.otherMetal,
    required this.extraMetalAmt,
    required this.finalCost,
    required this.status,
    required this.partyName,
  });

  factory AdminJewelleryMemoDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminJewelleryMemoDetailItem(
        memoId: _toInt(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
        stockId: _toInt(j['Stock_ID']),
        jewelleryNo: _s(j['Jewellery_No']),
        jewelleryName: _s(j['Jewellery_Name']),
        type: _s(j['Type']),
        subType: _s(j['Sub_Type']),
        lab: _s(j['Lab']),
        labReportNo: _s(j['Lab_Report_No']),
        metalWeight: _toDouble(j['Metal_Weight']),
        totalMetalGrossWeight: _toDouble(j['Total_Metal_Gross_Weight']),
        extraMetalWeight: _toDouble(j['Extra_Metal_Weight']),
        stonePcs: _toInt(j['Stone_Pcs']),
        stoneWeight: _toDouble(j['Stone_Weight']),
        memoAmt: _toDouble(j['Memo_Amt']),
        finalAmt: _toDouble(j['Final_Amt']),
        jewellerySize: _s(j['Jewellery_Size']),
        location: _s(j['Location']),
        metal: _s(j['Metal']),
        metalRate: _toDouble(j['Metal_Rate']),
        metalAmt: _toDouble(j['MetalAmt']),
        otherMetal: _s(j['OtherMetal']),
        extraMetalAmt: _toDouble(j['ExtraMetalAmt']),
        finalCost: _toDouble(j['Final_Cost']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewelleryMemoDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final List<AdminJewelleryMemoDetailItem> rows;

  const AdminJewelleryMemoDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList && !isSessionExpire;

  factory AdminJewelleryMemoDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewelleryMemoDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminJewelleryMemoDetailItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList()
          : [],
    );
  }
}

class AdminJewellerySaleSummary {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final int totalQty;
  final double totalMetalWeight;
  final double totalExtraMetalWeight;
  final double totalStoneWeight;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final double paymentAmount;
  final double outstandingAmount;
  final String status;
  final String partyName;

  const AdminJewellerySaleSummary({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.totalQty,
    required this.totalMetalWeight,
    required this.totalExtraMetalWeight,
    required this.totalStoneWeight,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.paymentAmount,
    required this.outstandingAmount,
    required this.status,
    required this.partyName,
  });

  factory AdminJewellerySaleSummary.fromJson(Map<String, dynamic> j) =>
      AdminJewellerySaleSummary(
        saleInvoiceId: _toInt(j['Sale_Invoice_ID']),
        saleInvoiceNo: _s(j['Sale_Invoice_No']),
        saleInvoiceDate: _s(j['Sale_Invoicedate'] ?? j['Sale_Invoice_Date']),
        totalQty: _toInt(j['Total_Qty']),
        totalMetalWeight: _toDouble(j['Total_Metal_Weight']),
        totalExtraMetalWeight: _toDouble(j['Total_Extra_Metal_Weight']),
        totalStoneWeight: _toDouble(j['Total_Stone_Weight']),
        totalAmt: _toDouble(j['Total_Amt']),
        netAmt: _toDouble(j['Net_Amt']),
        grossAmt: _toDouble(j['Gross_Amt']),
        paymentAmount: _toDouble(j['Payment_Amount']),
        outstandingAmount: _toDouble(j['Outstanding_Amount']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewellerySaleSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final List<AdminJewellerySaleSummary> rows;

  const AdminJewellerySaleSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList && !isSessionExpire;

  factory AdminJewellerySaleSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewellerySaleSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      rows: result is List
          ? result
              .whereType<Map>()
              .map(
                (e) => AdminJewellerySaleSummary.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : [],
    );
  }
}

class AdminJewelleryHoldSummary {
  final int holdId;
  final String holdTransactionNo;
  final String holdTransactionType;
  final String holdDate;
  final int totalPcs;
  final double stoneWeight;
  final double metalWeight;
  final double otherMetalWeight;
  final double totalMetalGrossWeight;
  final double totalAmt;
  final double totalMetalAmt;
  final double totalOtherMetalAmt;
  final String status;
  final String partyName;

  const AdminJewelleryHoldSummary({
    required this.holdId,
    required this.holdTransactionNo,
    required this.holdTransactionType,
    required this.holdDate,
    required this.totalPcs,
    required this.stoneWeight,
    required this.metalWeight,
    required this.otherMetalWeight,
    required this.totalMetalGrossWeight,
    required this.totalAmt,
    required this.totalMetalAmt,
    required this.totalOtherMetalAmt,
    required this.status,
    required this.partyName,
  });

  factory AdminJewelleryHoldSummary.fromJson(Map<String, dynamic> j) =>
      AdminJewelleryHoldSummary(
        holdId: _toInt(j['Jwl_Hold_ID']),
        holdTransactionNo: _s(j['Jwl_Hold_Transaction_No']),
        holdTransactionType: _s(j['Jwl_Hold_Transaction_Type']),
        holdDate: _s(j['HoldDate']),
        totalPcs: _toInt(j['Total_Pcs']),
        stoneWeight: _toDouble(j['Stone_Weight']),
        metalWeight: _toDouble(j['Metal_Weight']),
        otherMetalWeight: _toDouble(j['Other_Metal_Weight']),
        totalMetalGrossWeight: _toDouble(j['Total_Metal_Gross_Weight']),
        totalAmt: _toDouble(j['Total_Amt']),
        totalMetalAmt: _toDouble(j['Total_Metal_Amt']),
        totalOtherMetalAmt: _toDouble(j['Total_OtherMetal_Amt']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewelleryHoldSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final List<AdminJewelleryHoldSummary> rows;

  const AdminJewelleryHoldSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList && !isSessionExpire;

  factory AdminJewelleryHoldSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewelleryHoldSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      rows: result is List
          ? result
              .whereType<Map>()
              .map(
                (e) => AdminJewelleryHoldSummary.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : [],
    );
  }
}

class AdminJewelleryHoldDetailItem {
  final int holdId;
  final String holdTransactionNo;
  final String holdDate;
  final String jewelleryNo;
  final String jewelleryName;
  final int stockId;
  final String type;
  final String subType;
  final String lab;
  final String labReportNo;
  final double metalWeight;
  final double totalMetalGrossWeight;
  final double extraMetalWeight;
  final double totalStoneWeight;
  final int stonePcs;
  final double stoneWeight;
  final double totalAmt;
  final double holdAmt;
  final String jewellerySize;
  final String location;
  final String diamondLab;
  final String shape;
  final String color;
  final String clarity;
  final String diamondType;
  final String diamondPosition;
  final String diamondSize;
  final double stoneCost;
  final double diamondRate;
  final String metal;
  final double metalAmt;
  final String otherMetal;
  final double metalRate;
  final double otherMetalRate;
  final double extraMetalAmt;
  final double finalCost;
  final String status;
  final String partyName;

  const AdminJewelleryHoldDetailItem({
    required this.holdId,
    required this.holdTransactionNo,
    required this.holdDate,
    required this.jewelleryNo,
    required this.jewelleryName,
    required this.stockId,
    required this.type,
    required this.subType,
    required this.lab,
    required this.labReportNo,
    required this.metalWeight,
    required this.totalMetalGrossWeight,
    required this.extraMetalWeight,
    required this.totalStoneWeight,
    required this.stonePcs,
    required this.stoneWeight,
    required this.totalAmt,
    required this.holdAmt,
    required this.jewellerySize,
    required this.location,
    required this.diamondLab,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.diamondType,
    required this.diamondPosition,
    required this.diamondSize,
    required this.stoneCost,
    required this.diamondRate,
    required this.metal,
    required this.metalAmt,
    required this.otherMetal,
    required this.metalRate,
    required this.otherMetalRate,
    required this.extraMetalAmt,
    required this.finalCost,
    required this.status,
    required this.partyName,
  });

  factory AdminJewelleryHoldDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminJewelleryHoldDetailItem(
        holdId: _toInt(j['Jwl_Hold_ID']),
        holdTransactionNo: _s(j['Jwl_Hold_Transaction_No']),
        holdDate: _s(j['HoldDate']),
        jewelleryNo: _s(j['Jewellery_No']),
        jewelleryName: _s(j['Jewellery_Name']),
        stockId: _toInt(j['Stock_ID']),
        type: _s(j['Type']),
        subType: _s(j['Sub_Type']),
        lab: _s(j['Lab']),
        labReportNo: _s(j['Lab_Report_No']),
        metalWeight: _toDouble(j['Metal_Weight']),
        totalMetalGrossWeight: _toDouble(j['Total_Metal_Gross_Weight']),
        extraMetalWeight: _toDouble(j['Extra_Metal_Weight']),
        totalStoneWeight: _toDouble(j['Total_Stone_Weight']),
        stonePcs: _toInt(j['Stone_Pcs'] ?? j['StonePcs']),
        stoneWeight: _toDouble(j['Stone_Weight']),
        totalAmt: _toDouble(j['Total_Amt']),
        holdAmt: _toDouble(j['Hold_Amt']),
        jewellerySize: _s(j['Jewellery_Size']),
        location: _s(j['Location']),
        diamondLab: _s(j['Diamond_Lab']),
        shape: _s(j['Shape']),
        color: _s(j['Color']),
        clarity: _s(j['Clarity']),
        diamondType: _s(j['Diamond_Type']),
        diamondPosition: _s(j['Diamond_Position']),
        diamondSize: _s(j['Diamond_Size']),
        stoneCost: _toDouble(j['Stone_Cost']),
        diamondRate: _toDouble(j['Diamond_Rate']),
        metal: _s(j['Metal']),
        metalAmt: _toDouble(j['MetalAmt']),
        otherMetal: _s(j['OtherMetal']),
        metalRate: _toDouble(j['Metal_Rate']),
        otherMetalRate: _toDouble(j['OtherMetal_Rate']),
        extraMetalAmt: _toDouble(j['ExtraMetalAmt']),
        finalCost: _toDouble(j['Final_Cost']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewelleryHoldDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final List<AdminJewelleryHoldDetailItem> rows;

  const AdminJewelleryHoldDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList && !isSessionExpire;

  factory AdminJewelleryHoldDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewelleryHoldDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      rows: result is List
          ? result
              .whereType<Map>()
              .map(
                (e) => AdminJewelleryHoldDetailItem.fromJson(
                  Map<String, dynamic>.from(e),
                ),
              )
              .toList()
          : [],
    );
  }
}