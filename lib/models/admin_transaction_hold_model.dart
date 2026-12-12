double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

class AdminHoldSummary {
  final int holdId;
  final String holdNo;
  final String holdType;
  final String holdDate;
  final int totalStone;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final String status;
  final String partyName;

  const AdminHoldSummary({
    required this.holdId,
    required this.holdNo,
    required this.holdType,
    required this.holdDate,
    required this.totalStone,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.status,
    required this.partyName,
  });

  factory AdminHoldSummary.fromJson(Map<String, dynamic> j) {
    return AdminHoldSummary(
      holdId: _toInt(j['Hold_ID']),
      holdNo: (j['Hold_Transaction_No'] ?? '').toString(),
      holdType: (j['Hold_Transaction_Type'] ?? '').toString(),
      holdDate: (j['Hold_Date'] ?? '').toString(),
      totalStone: _toInt(j['Total_Stone']),
      totalCarat: _toDouble(j['Total_Carat']),
      pricePerCts: _toDouble(j['Price_Per_Cts']),
      totalAmt: _toDouble(j['Total_Amt']),
      status: (j['Status'] ?? '').toString(),
      partyName: (j['Party_Name'] ?? '').toString(),
    );
  }
}

class AdminHoldSummaryResponse {
  final String message;
  final String error;
  final List<AdminHoldSummary> rows;
  final bool hasResultList;

  const AdminHoldSummaryResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.hasResultList,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList;

  factory AdminHoldSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminHoldSummaryResponse(
      message: (j['Message'] ?? '').toString(),
      error: (j['Error'] ?? '').toString(),
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          AdminHoldSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}


//hold-details-model

class AdminHoldDetailStone {
  final int holdId;
  final String holdNo;
  final String holdDate;
  final int stockId;
  final String stoneNo;
  final String locationId;
  final String labReportNo;
  final String labName;
  final String shapeName;
  final int pcs;
  final double cts;
  final double liveRap;
  final double holdDiscount;
  final double holdRate;
  final double holdAmt;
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
  final String stoneImgUrl;
  final String videoUrl;
  final String cvdHpht;
  final String status;
  final String partyName;

  const AdminHoldDetailStone({
    required this.holdId,
    required this.holdNo,
    required this.holdDate,
    required this.stockId,
    required this.stoneNo,
    required this.locationId,
    required this.labReportNo,
    required this.labName,
    required this.shapeName,
    required this.pcs,
    required this.cts,
    required this.liveRap,
    required this.holdDiscount,
    required this.holdRate,
    required this.holdAmt,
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
    required this.stoneImgUrl,
    required this.videoUrl,
    required this.cvdHpht,
    required this.status,
    required this.partyName,
  });

  factory AdminHoldDetailStone.fromJson(Map<String, dynamic> j) {
    String s(String k) => (j[k] ?? '').toString();
    final holdAmt = _toDouble(j['Hold_Amt']);
    return AdminHoldDetailStone(
      holdId: _toInt(j['Hold_ID']),
      holdNo: s('Hold_Transaction_No'),
      holdDate: s('Hold_Date'),
      stockId: _toInt(j['Stock_ID']),
      stoneNo: s('Stone_NO'),
      locationId: s('Location_ID'),
      labReportNo: s('Lab_Report_No'),
      labName: s('Lab_Name'),
      shapeName: s('Shape_Name'),
      pcs: _toInt(j['Pcs']),
      cts: _toDouble(j['Cts']),
      liveRap: _toDouble(j['Live_Rap']),
      holdDiscount: _toDouble(j['Hold_Discount']),
      holdRate: _toDouble(j['Hold_Rate']),
      holdAmt: holdAmt,
      // Final_Amt null aaye to Hold_Amt use hoga
      finalAmt: j['Final_Amt'] == null ? holdAmt : _toDouble(j['Final_Amt']),
      liveRapAmount: _toDouble(j['Live_Rap_Amount']),
      colorName: s('Color_Name'),
      clarityName: s('Clarity_Name'),
      cutName: s('Cut_Name'),
      polishName: s('Polish_Name'),
      symmName: s('Symm_Name'),
      flrIntensName: s('FlrIntens_Name'),
      flrColorName: s('FlrColor_Name'),
      measurement: s('Measurement'),
      labLink: s('LabLink'),
      stoneImgUrl: s('Stone_Img_url'),
      videoUrl: s('Video_url'),
      cvdHpht: s('CVD_HPHT'),
      status: s('Status'),
      partyName: s('Party_Name'),
    );
  }
}

class AdminHoldDetailResponse {
  final String message;
  final String error;
  final List<AdminHoldDetailStone> rows;
  final bool hasResultList;

  const AdminHoldDetailResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.hasResultList,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList;

  factory AdminHoldDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminHoldDetailResponse(
      message: (j['Message'] ?? '').toString(),
      error: (j['Error'] ?? '').toString(),
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminHoldDetailStone.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}