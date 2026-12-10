class AdminMemoSummaryResponse {
  const AdminMemoSummaryResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  final String message;
  final String error;
  final List<AdminMemoSummary> rows;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  bool get hasError => error.trim().isNotEmpty;
  bool get isValidSuccess => isSuccess && !hasError;

  factory AdminMemoSummaryResponse.fromJson(Map<String, dynamic> json) {
    final rawResult = json['Result'];
    final rows = <AdminMemoSummary>[];
    if (rawResult is List) {
      for (final item in rawResult) {
        if (item is Map) {
          rows.add(AdminMemoSummary.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }

    return AdminMemoSummaryResponse(
      message: json['Message']?.toString() ?? '',
      error: json['Error']?.toString() ?? '',
      rows: rows,
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: json['StatusCode']?.toString() ?? '',
    );
  }
}

class AdminMemoSummary {
  const AdminMemoSummary({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.totalStone,
    required this.totalPacketPcs,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.status,
    required this.partyName,
  });

  final int memoId;
  final String memoNo;
  final String memoDate;
  final int totalStone;
  final int totalPacketPcs;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final String status;
  final String partyName;

  factory AdminMemoSummary.fromJson(Map<String, dynamic> json) {
    return AdminMemoSummary(
      memoId: _asInt(json['Memo_ID']),
      memoNo: json['Memo_No']?.toString() ?? '',
      memoDate: json['Memo_Date']?.toString() ?? '',
      totalStone: _asInt(json['Total_Stone']),
      totalPacketPcs: _asInt(json['Total_PacketPcs']),
      totalCarat: _asDouble(json['Total_Carat']),
      pricePerCts: _asDouble(json['Price_Per_Cts']),
      totalAmt: _asDouble(json['Total_Amt']),
      netAmt: _asDouble(json['Net_Amt']),
      grossAmt: _asDouble(json['Gross_Amt']),
      status: json['Status']?.toString() ?? '',
      partyName: (json['Party_Name'] ??
              json['PartyName'] ??
              json['Ledger_Name'] ??
              json['LedgerName'] ??
              json['Customer_Name'] ??
              json['Account_Name'] ??
              '')
          .toString()
          .trim(),
    );
  }

  static int _asInt(dynamic v) =>
      v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);

  static double _asDouble(dynamic v) =>
      v is double ? v : (v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0);
}

class AdminMemoDetailResponse {
  const AdminMemoDetailResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  final String message;
  final String error;
  final List<AdminMemoDetailStone> rows;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  bool get hasError => error.trim().isNotEmpty;
  bool get isValidSuccess => isSuccess && !hasError;

  factory AdminMemoDetailResponse.fromJson(Map<String, dynamic> json) {
    final rawResult = json['Result'];
    final rows = <AdminMemoDetailStone>[];
    if (rawResult is List) {
      for (final item in rawResult) {
        if (item is Map) {
          rows.add(
            AdminMemoDetailStone.fromJson(Map<String, dynamic>.from(item)),
          );
        }
      }
    }

    return AdminMemoDetailResponse(
      message: json['Message']?.toString() ?? '',
      error: json['Error']?.toString() ?? '',
      rows: rows,
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: json['StatusCode']?.toString() ?? '',
    );
  }
}

class AdminMemoDetailStone {
  const AdminMemoDetailStone({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.stockId,
    required this.stoneNo,
    required this.locationId,
    required this.labReportNo,
    required this.labName,
    required this.shapeName,
    required this.pcs,
    required this.cts,
    required this.liveRap,
    required this.memoDiscount,
    required this.memoRate,
    required this.memoAmt,
    required this.finalAmt,
    required this.liveRapAmount,
    required this.colorName,
    required this.clarityName,
    required this.cutName,
    required this.polishName,
    required this.symmName,
    required this.flrIntensName,
    required this.flrColorName,
    required this.measurement,
    required this.labLink,
    required this.status,
    required this.partyName,
  });

  final int memoId;
  final String memoNo;
  final String memoDate;
  final int stockId;
  final String stoneNo;
  final String locationId;
  final String labReportNo;
  final String labName;
  final String shapeName;
  final int pcs;
  final double cts;
  final double liveRap;
  final double memoDiscount;
  final double memoRate;
  final double memoAmt;
  final double finalAmt;
  final double liveRapAmount;
  final String colorName;
  final String clarityName;
  final String cutName;
  final String polishName;
  final String symmName;
  final String flrIntensName;
  final String flrColorName;
  final String measurement;
  final String labLink;
  final String status;
  final String partyName;

  factory AdminMemoDetailStone.fromJson(Map<String, dynamic> json) {
    return AdminMemoDetailStone(
      memoId: AdminMemoSummary._asInt(json['Memo_ID']),
      memoNo: json['Memo_No']?.toString() ?? '',
      memoDate: json['Memo_Date']?.toString() ?? '',
      stockId: AdminMemoSummary._asInt(json['Stock_ID']),
      stoneNo: json['Stone_NO']?.toString() ?? '',
      locationId: json['Location_ID']?.toString() ?? '',
      labReportNo: json['Lab_Report_No']?.toString() ?? '',
      labName: json['Lab_Name']?.toString() ?? '',
      shapeName: json['Shape_Name']?.toString() ?? '',
      pcs: AdminMemoSummary._asInt(json['Pcs']),
      cts: AdminMemoSummary._asDouble(json['Cts']),
      liveRap: AdminMemoSummary._asDouble(json['Live_Rap']),
      memoDiscount: AdminMemoSummary._asDouble(json['Memo_Discount']),
      memoRate: AdminMemoSummary._asDouble(json['Memo_Rate']),
      memoAmt: AdminMemoSummary._asDouble(json['Memo_Amt']),
      finalAmt: AdminMemoSummary._asDouble(json['Final_Amt']),
      liveRapAmount: AdminMemoSummary._asDouble(json['Live_Rap_Amount']),
      colorName: json['Color_Name']?.toString() ?? '',
      clarityName: json['Clarity_Name']?.toString() ?? '',
      cutName: json['Cut_Name']?.toString() ?? '',
      polishName: json['Polish_Name']?.toString() ?? '',
      symmName: json['Symm_Name']?.toString() ?? '',
      flrIntensName: json['FlrIntens_Name']?.toString() ?? '',
      flrColorName: json['FlrColor_Name']?.toString() ?? '',
      measurement: json['Measurement']?.toString() ?? '',
      labLink: json['LabLink']?.toString() ?? '',
      status: json['Status']?.toString() ?? '',
      partyName: (json['Party_Name'] ?? json['PartyName'] ?? '').toString().trim(),
    );
  }
}