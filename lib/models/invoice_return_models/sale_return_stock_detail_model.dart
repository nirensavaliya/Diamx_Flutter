double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class SaleReturnStockDetailItem {
  const SaleReturnStockDetailItem({
    required this.saleReturnInvoiceId,
    required this.saleReturnDetailId,
    required this.saleReturnInvoiceNo,
    required this.saleReturnDate,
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
    required this.orderDiscount,
    required this.orderRate,
    required this.orderAmt,
    required this.finalAmt,
    required this.amountDiscount,
    required this.finalDiscount,
    required this.finalPricePerCrt,
    required this.remark,
  });

  final int saleReturnInvoiceId;
  final int saleReturnDetailId;
  final String saleReturnInvoiceNo;
  final String saleReturnDate;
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
  final double orderDiscount;
  final double orderRate;
  final double orderAmt;
  final double finalAmt;
  final double amountDiscount;
  final double finalDiscount;
  final double finalPricePerCrt;
  final String remark;

  factory SaleReturnStockDetailItem.fromJson(Map<String, dynamic> j) {
    return SaleReturnStockDetailItem(
      saleReturnInvoiceId: _i(j['Sale_Return_Invoice_ID']),
      saleReturnDetailId: _i(j['Sale_Return_Detail_ID']),
      saleReturnInvoiceNo: _s(j['Sale_Return_Invoice_No']),
      saleReturnDate: _s(j['Sale_Returndate']),
      stockId: _i(j['Stock_ID']),
      stoneNo: _s(j['Stone_NO']),
      stockStatus: _s(j['StockStatus']),
      labName: _s(j['Lab_Name']),
      labReportNo: _s(j['Lab_Report_No']),
      shapeName: _s(j['Shape_Name']),
      packetPcs: _i(j['PacketPcs']),
      weight: _d(j['Weight']),
      colorName: _s(j['Color_Name']),
      clarityName: _s(j['Clarity_Name']),
      cutName: _s(j['Cut_Name']),
      polishName: _s(j['Polish_Name']),
      symmName: _s(j['Symm_Name']),
      flrIntensName: _s(j['FlrIntens_Name']),
      flrColorName: _s(j['FlrColor_Name']),
      measurement: _s(j['Measurement']),
      liveRap: _d(j['Live_Rap']),
      liveRapAmount: _d(j['Live_Rap_Amount']),
      originalDiscount: _d(j['Original_Discount']),
      originalRate: _d(j['Original_Rate']),
      originalAmt: _d(j['Original_Amt']),
      orderDiscount: _d(j['Order_Discount']),
      orderRate: _d(j['Order_Rate']),
      orderAmt: _d(j['Order_Amt']),
      finalAmt: _d(j['Final_Amt']),
      amountDiscount: _d(j['Amount_Discount']),
      finalDiscount: _d(j['Final_Discount']),
      finalPricePerCrt: _d(j['FinalPricePerCrt']),
      remark: _s(j['Remark']),
    );
  }
}

class SaleReturnStockDetailResponse {
  const SaleReturnStockDetailResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<SaleReturnStockDetailItem> rows;

  bool get isDetailSuccess => isSuccess && error.trim().isEmpty;

  factory SaleReturnStockDetailResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return SaleReturnStockDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => SaleReturnStockDetailItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList()
          : const [],
    );
  }
}