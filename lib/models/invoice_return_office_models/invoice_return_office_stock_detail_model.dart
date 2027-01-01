
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

class InvoiceReturnOfficeStockDetailResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeStockDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const InvoiceReturnOfficeStockDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory InvoiceReturnOfficeStockDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeStockDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => InvoiceReturnOfficeStockDetailItem.fromJson(e))
          .toList(),
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty && isSuccess;
}

class InvoiceReturnOfficeStockDetailItem {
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

  const InvoiceReturnOfficeStockDetailItem({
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

  factory InvoiceReturnOfficeStockDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeStockDetailItem(
      saleReturnInvoiceId: _i(json['Sale_Return_Invoice_ID']),
      saleReturnDetailId: _i(json['Sale_Return_Detail_ID']),
      saleReturnInvoiceNo: _s(json['Sale_Return_Invoice_No']),
      saleReturnDate: _s(json['Sale_Returndate']),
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
      orderDiscount: _d(json['Order_Discount']),
      orderRate: _d(json['Order_Rate']),
      orderAmt: _d(json['Order_Amt']),
      finalAmt: _d(json['Final_Amt']),
      amountDiscount: _d(json['Amount_Discount']),
      finalDiscount: _d(json['Final_Discount']),
      finalPricePerCrt: _d(json['FinalPricePerCrt']),
      remark: _s(json['Remark']),
    );
  }
}
