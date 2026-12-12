double _d(dynamic v) => v == null ? 0.0 : (double.tryParse(v.toString()) ?? 0.0);
int _i(dynamic v) => v == null ? 0 : (int.tryParse(v.toString()) ?? 0);
String _s(dynamic v) => v?.toString() ?? '';

class AdminRoughSaleSummary {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final int totalPcs;
  final double totalCts;
  final double pricePerCts;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final double paymentAmount;
  final double outstandingAmount;
  final String status;
  final String partyName;

  const AdminRoughSaleSummary({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.totalPcs,
    required this.totalCts,
    required this.pricePerCts,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.paymentAmount,
    required this.outstandingAmount,
    required this.status,
    required this.partyName,
  });

  factory AdminRoughSaleSummary.fromJson(Map<String, dynamic> j) =>
      AdminRoughSaleSummary(
        saleInvoiceId: _i(j['Sale_Invoice_ID']),
        saleInvoiceNo: _s(j['Sale_Invoice_No']),
        saleInvoiceDate: _s(j['Sale_Invoicedate']),
        totalPcs: _i(j['Total_Pcs']),
        totalCts: _d(j['Total_Cts']),
        pricePerCts: _d(j['Price_Per_Cts']),
        totalAmt: _d(j['Total_Amt']),
        netAmt: _d(j['Net_Amt']),
        grossAmt: _d(j['Gross_Amt']),
        paymentAmount: _d(j['Payment_Amount']),
        outstandingAmount: _d(j['Outstanding_Amount']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminRoughSaleSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminRoughSaleSummary> rows;

  const AdminRoughSaleSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminRoughSaleSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminRoughSaleSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminRoughSaleSummary.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

//rough-sale-invoice-details
class AdminRoughSaleDetailItem {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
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

  const AdminRoughSaleDetailItem({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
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

  factory AdminRoughSaleDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminRoughSaleDetailItem(
        saleInvoiceId: _i(j['Sale_Invoice_ID']),
        saleInvoiceNo: _s(j['Sale_Invoice_No']),
        saleInvoiceDate: _s(j['Sale_Invoicedate']),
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

class AdminRoughSaleDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminRoughSaleDetailItem> rows;

  const AdminRoughSaleDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminRoughSaleDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminRoughSaleDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminRoughSaleDetailItem.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}