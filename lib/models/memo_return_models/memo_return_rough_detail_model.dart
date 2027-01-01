double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnRoughDetailItem {
  const MemoReturnRoughDetailItem({
    required this.memoReturnId,
    required this.memoReturnDetailId,
    required this.memoReturnNo,
    required this.memoReturnDate,
    required this.memoIssueNo,
    required this.rejectionOrLot,
    required this.lotName,
    required this.rejeCateName,
    required this.packetNo,
    required this.categoryName,
    required this.mainLotNo,
    required this.sievesName,
    required this.itemName,
    required this.sellerName,
    required this.totalPcs,
    required this.returnPcs,
    required this.pendingPcs,
    required this.totalCts,
    required this.perCtsPrice,
    required this.totalAmt,
    required this.returnCts,
    required this.returnPricePerCts,
    required this.returnAmt,
    required this.totalPrice,
    required this.pendingCts,
    required this.pendingPricePerCts,
    required this.pendingAmt,
  });

  final int memoReturnId;
  final int memoReturnDetailId;
  final String memoReturnNo;
  final String memoReturnDate;
  final String memoIssueNo;
  final String rejectionOrLot;
  final String lotName;
  final String rejeCateName;
  final String packetNo;
  final String categoryName;
  final String mainLotNo;
  final String sievesName;
  final String itemName;
  final String sellerName;
  final int totalPcs;
  final int returnPcs;
  final int pendingPcs;
  final double totalCts;
  final double perCtsPrice;
  final double totalAmt;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double totalPrice;
  final double pendingCts;
  final double pendingPricePerCts;
  final double pendingAmt;

  factory MemoReturnRoughDetailItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnRoughDetailItem(
      memoReturnId: _i(j['Memo_Return_ID']),
      memoReturnDetailId: _i(j['Memo_Return_Detail_ID']),
      memoReturnNo: _s(j['Memo_Return_No']),
      memoReturnDate: _s(j['Memo_Return_Date']),
      memoIssueNo: _s(j['Memo_Issue_No']),
      rejectionOrLot: _s(j['RejectionOrLot']),
      lotName: _s(j['LotName']),
      rejeCateName: _s(j['Reje_Cate_Name']),
      packetNo: _s(j['PacketNo']),
      categoryName: _s(j['Category_Name']),
      mainLotNo: _s(j['Main_LotNo']),
      sievesName: _s(j['Sieves_Name']),
      itemName: _s(j['ItemName']),
      sellerName: _s(j['Seller_Name']),
      totalPcs: _i(j['Total_Pcs']),
      returnPcs: _i(j['Return_Pcs']),
      pendingPcs: _i(j['Pending_Pcs']),
      totalCts: _d(j['Total_Cts']),
      perCtsPrice: _d(j['PerCts_Price']),
      totalAmt: _d(j['Total_Amt']),
      returnCts: _d(j['Return_Cts']),
      returnPricePerCts: _d(j['Return_Price_Per_Cts']),
      returnAmt: _d(j['Return_Amt']),
      totalPrice: _d(j['Total_Price']),
      pendingCts: _d(j['Pending_Cts']),
      pendingPricePerCts: _d(j['Pending_Price_Per_Cts']),
      pendingAmt: _d(j['Pending_Amt']),
    );
  }
}

class MemoReturnRoughDetailResponse {
  const MemoReturnRoughDetailResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnRoughDetailItem> rows;

  bool get isDetailSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnRoughDetailResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnRoughDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => MemoReturnRoughDetailItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList()
          : const [],
    );
  }
}