double _d(dynamic v) => v == null ? 0.0 : (double.tryParse(v.toString()) ?? 0.0);
int _i(dynamic v) => v == null ? 0 : (int.tryParse(v.toString()) ?? 0);
String _s(dynamic v) => v?.toString() ?? '';

class AdminRoughMemoSummary {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final int totalStone;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final String status;
  final String partyName;

  const AdminRoughMemoSummary({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.totalStone,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.status,
    required this.partyName,
  });

  factory AdminRoughMemoSummary.fromJson(Map<String, dynamic> j) =>
      AdminRoughMemoSummary(
        memoId: _i(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
        totalStone: _i(j['Total_Stone']),
        totalCarat: _d(j['Total_Carat']),
        pricePerCts: _d(j['Price_Per_Cts']),
        totalAmt: _d(j['Total_Amt']),
        netAmt: _d(j['Net_Amt']),
        grossAmt: _d(j['Gross_Amt']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminRoughMemoSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminRoughMemoSummary> rows;

  const AdminRoughMemoSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminRoughMemoSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminRoughMemoSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminRoughMemoSummary.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

//rough-memo-details

class AdminRoughMemoDetailItem {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final int roughStockId;
  final int rejeCateId;
  final String lotName;
  final String mainLotNo;
  final String itemName;
  final String categoryName;
  final String sievesName;
  final String packetNo;
  final int pcs;
  final double cts;
  final double transAmt;
  final double pricePerCts;
  final double premium;
  final double premiumAmt;
  final double totalPricePerCts;
  final double totalAmt;
  final String rejectionOrLot;
  final double stockCts;
  final double stockAvgPrice;
  final String rejeCateName;
  final String status;
  final String partyName;

  const AdminRoughMemoDetailItem({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.roughStockId,
    required this.rejeCateId,
    required this.lotName,
    required this.mainLotNo,
    required this.itemName,
    required this.categoryName,
    required this.sievesName,
    required this.packetNo,
    required this.pcs,
    required this.cts,
    required this.transAmt,
    required this.pricePerCts,
    required this.premium,
    required this.premiumAmt,
    required this.totalPricePerCts,
    required this.totalAmt,
    required this.rejectionOrLot,
    required this.stockCts,
    required this.stockAvgPrice,
    required this.rejeCateName,
    required this.status,
    required this.partyName,
  });

  bool get isRejWise => rejectionOrLot.toLowerCase().contains('rej');

  /// Card ka title: Lot Wise me lot name, Rej Wise me rejection category.
  String get title {
    final t = isRejWise ? rejeCateName : lotName;
    if (t.trim().isNotEmpty) return t.trim();
    if (mainLotNo.trim().isNotEmpty) return mainLotNo.trim();
    return '-';
  }

  factory AdminRoughMemoDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminRoughMemoDetailItem(
        memoId: _i(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
        roughStockId: _i(j['Rough_Stock_ID']),
        rejeCateId: _i(j['RejeCate_ID']),
        lotName: _s(j['LotName']),
        mainLotNo: _s(j['Main_LotNo']),
        itemName: _s(j['ItemName']),
        categoryName: _s(j['Category_Name']),
        sievesName: _s(j['Sieves_Name']),
        packetNo: _s(j['PacketNo']),
        pcs: _i(j['Pcs']),
        cts: _d(j['Cts']),
        transAmt: _d(j['Tans_Amt']),
        pricePerCts: _d(j['Price_Per_Cts']),
        premium: _d(j['Premium']),
        premiumAmt: _d(j['Premium_Amt']),
        totalPricePerCts: _d(j['Total_Price_Per_Cts']),
        totalAmt: _d(j['Total_Amt']),
        rejectionOrLot: _s(j['RejectionOrLot']),
        stockCts: _d(j['Stock_Cts']),
        stockAvgPrice: _d(j['Stock_AvgPrice']),
        rejeCateName: _s(j['Reje_Cate_Name']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminRoughMemoDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminRoughMemoDetailItem> rows;

  const AdminRoughMemoDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminRoughMemoDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminRoughMemoDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminRoughMemoDetailItem.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}
