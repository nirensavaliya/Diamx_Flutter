
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

class MemoReturnOfficeStockDetailItem {
  final int memoReturnId;
  final int memoReturnDetailId;
  final String memoReturnNo;
  final String memoDate;
  final int stockId;
  final String stoneNo;
  final String stockStatus;
  final String labName;
  final String labReportNo;
  final String shapeName;
  final int packetPcs;
  final double weight;
  final String colorName;
  final String clarityName;
  final String cutName;
  final String polishName;
  final String symmName;
  final String flrIntensName;
  final String flrColorName;
  final String measurement;
  final double liveRap;
  final double liveRapAmount;
  final double originalDiscount;
  final double originalRate;
  final double originalAmt;
  final double memoReturnDiscount;
  final double memoReturnRate;
  final double memoReturnAmt;
  final double finalAmt;
  final String remark;

  const MemoReturnOfficeStockDetailItem({
    required this.memoReturnId,
    required this.memoReturnDetailId,
    required this.memoReturnNo,
    required this.memoDate,
    required this.stockId,
    required this.stoneNo,
    required this.stockStatus,
    required this.labName,
    required this.labReportNo,
    required this.shapeName,
    required this.packetPcs,
    required this.weight,
    required this.colorName,
    required this.clarityName,
    required this.cutName,
    required this.polishName,
    required this.symmName,
    required this.flrIntensName,
    required this.flrColorName,
    required this.measurement,
    required this.liveRap,
    required this.liveRapAmount,
    required this.originalDiscount,
    required this.originalRate,
    required this.originalAmt,
    required this.memoReturnDiscount,
    required this.memoReturnRate,
    required this.memoReturnAmt,
    required this.finalAmt,
    required this.remark,
  });

  factory MemoReturnOfficeStockDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeStockDetailItem(
      memoReturnId: _i(json['Memo_Return_ID']),
      memoReturnDetailId: _i(json['Memo_Return_Detail_ID']),
      memoReturnNo: _s(json['Memo_Return_No']),
      memoDate: _s(json['Memo_Date']),
      stockId: _i(json['Stock_ID']),
      stoneNo: _s(json['Stone_NO']),
      stockStatus: _s(json['StockStatus']),
      labName: _s(json['Lab_Name']),
      labReportNo: _s(json['Lab_Report_No']),
      shapeName: _s(json['Shape_Name']),
      packetPcs: _i(json['PacketPcs']),
      weight: _d(json['Weight']),
      colorName: _s(json['Color_Name']),
      clarityName: _s(json['Clarity_Name']),
      cutName: _s(json['Cut_Name']),
      polishName: _s(json['Polish_Name']),
      symmName: _s(json['Symm_Name']),
      flrIntensName: _s(json['FlrIntens_Name']),
      flrColorName: _s(json['FlrColor_Name']),
      measurement: _s(json['Measurement']),
      liveRap: _d(json['Live_Rap']),
      liveRapAmount: _d(json['Live_Rap_Amount']),
      originalDiscount: _d(json['Original_Discount']),
      originalRate: _d(json['Original_Rate']),
      originalAmt: _d(json['Original_Amt']),
      memoReturnDiscount: _d(json['Memo_Return_Discount']),
      memoReturnRate: _d(json['Memo_Return_Rate']),
      memoReturnAmt: _d(json['Memo_Return_Amt']),
      finalAmt: _d(json['Final_Amt']),
      remark: _s(json['Remark']),
    );
  }
}

class MemoReturnOfficeStockDetailResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeStockDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const MemoReturnOfficeStockDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory MemoReturnOfficeStockDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeStockDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>?)
          ?.map(
            (e) => MemoReturnOfficeStockDetailItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty && isSuccess;
}
