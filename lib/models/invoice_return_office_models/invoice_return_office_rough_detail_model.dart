
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _d(dynamic value) =>
    double.tryParse(value?.toString() ?? '') ?? 0.0;

class InvoiceReturnOfficeRoughDetailResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeRoughDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const InvoiceReturnOfficeRoughDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory InvoiceReturnOfficeRoughDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeRoughDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>? ?? [])
          .map(
            (e) => InvoiceReturnOfficeRoughDetailItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList(),
      isSessionExpire: json['IsSessionExpire'] ?? false,
      isSuccess: json['IsSuccess'] ?? false,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeRoughDetailItem {
  final int salesReturnId;
  final int salesReturnDetailId;
  final String salesReturnNo;
  final String salesReturnDate;
  final String rejectionOrLot;
  final String lotName;
  final String rejeCateName;
  final String packetNo;
  final String categoryName;
  final String mainLotNo;
  final String sievesName;
  final String itemName;
  final int pcs;
  final int returnPcs;
  final double cts;
  final double perCtsPrice;
  final double totalAmt;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double premium;
  final double totalPerCtsPrice;
  final double stockCts;
  final double stockAvgPrice;
  final double premiumAmt;

  const InvoiceReturnOfficeRoughDetailItem({
    required this.salesReturnId,
    required this.salesReturnDetailId,
    required this.salesReturnNo,
    required this.salesReturnDate,
    required this.rejectionOrLot,
    required this.lotName,
    required this.rejeCateName,
    required this.packetNo,
    required this.categoryName,
    required this.mainLotNo,
    required this.sievesName,
    required this.itemName,
    required this.pcs,
    required this.returnPcs,
    required this.cts,
    required this.perCtsPrice,
    required this.totalAmt,
    required this.returnCts,
    required this.returnPricePerCts,
    required this.returnAmt,
    required this.premium,
    required this.totalPerCtsPrice,
    required this.stockCts,
    required this.stockAvgPrice,
    required this.premiumAmt,
  });

  factory InvoiceReturnOfficeRoughDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeRoughDetailItem(
      salesReturnId: _i(json['Sales_Return_id']),
      salesReturnDetailId: _i(json['Sales_Return_Detail_Id']),
      salesReturnNo: _s(json['Sales_Return_No']),
      salesReturnDate: _s(json['Sales_Return_Date']),
      rejectionOrLot: _s(json['RejectionOrLot']),
      lotName: _s(json['LotName']),
      rejeCateName: _s(json['Reje_Cate_Name']),
      packetNo: _s(json['PacketNo']),
      categoryName: _s(json['Category_Name']),
      mainLotNo: _s(json['Main_LotNo']),
      sievesName: _s(json['Sieves_Name']),
      itemName: _s(json['ItemName']),
      pcs: _i(json['Pcs']),
      returnPcs: _i(json['Return_Pcs']),
      cts: _d(json['Cts']),
      perCtsPrice: _d(json['PerCts_Price']),
      totalAmt: _d(json['Total_Amt']),
      returnCts: _d(json['Return_Cts']),
      returnPricePerCts: _d(json['Return_Price_Per_Cts']),
      returnAmt: _d(json['Return_Amt']),
      premium: _d(json['Premium']),
      totalPerCtsPrice: _d(json['TotalPerCts_Price']),
      stockCts: _d(json['Stock_Cts']),
      stockAvgPrice: _d(json['Stock_AvgPrice']),
      premiumAmt: _d(json['Premium_Amt']),
    );
  }
}
