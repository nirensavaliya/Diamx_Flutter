
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

class MemoReturnOfficeRoughDetailResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeRoughDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const MemoReturnOfficeRoughDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory MemoReturnOfficeRoughDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeRoughDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => MemoReturnOfficeRoughDetailItem.fromJson(e))
          .toList(),
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty && isSuccess;
}

class MemoReturnOfficeRoughDetailItem {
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

  const MemoReturnOfficeRoughDetailItem({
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

  factory MemoReturnOfficeRoughDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeRoughDetailItem(
      memoReturnId: _i(json['Memo_Return_ID']),
      memoReturnDetailId: _i(json['Memo_Return_Detail_ID']),
      memoReturnNo: _s(json['Memo_Return_No']),
      memoReturnDate: _s(json['Memo_Return_Date']),
      memoIssueNo: _s(json['Memo_Issue_No']),
      rejectionOrLot: _s(json['RejectionOrLot']),
      lotName: _s(json['LotName']),
      rejeCateName: _s(json['Reje_Cate_Name']),
      packetNo: _s(json['PacketNo']),
      categoryName: _s(json['Category_Name']),
      mainLotNo: _s(json['Main_LotNo']),
      sievesName: _s(json['Sieves_Name']),
      itemName: _s(json['ItemName']),
      sellerName: _s(json['Seller_Name']),
      totalPcs: _i(json['Total_Pcs']),
      returnPcs: _i(json['Return_Pcs']),
      pendingPcs: _i(json['Pending_Pcs']),
      totalCts: _d(json['Total_Cts']),
      perCtsPrice: _d(json['PerCts_Price']),
      totalAmt: _d(json['Total_Amt']),
      returnCts: _d(json['Return_Cts']),
      returnPricePerCts: _d(json['Return_Price_Per_Cts']),
      returnAmt: _d(json['Return_Amt']),
      totalPrice: _d(json['Total_Price']),
      pendingCts: _d(json['Pending_Cts']),
      pendingPricePerCts: _d(json['Pending_Price_Per_Cts']),
      pendingAmt: _d(json['Pending_Amt']),
    );
  }
}
