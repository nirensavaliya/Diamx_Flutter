double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _toStr(dynamic v) => v == null ? '' : v.toString();


class AdminSaleInvoiceSummary {
  final int invoiceId;
  final String invoiceNo;
  final String invoiceDate;
  final int totalStone;
  final int totalPacketPcs;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final double paymentAmount;
  final double outstandingAmount;
  final String status;
  final String partyName;

  const AdminSaleInvoiceSummary({
    required this.invoiceId,
    required this.invoiceNo,
    required this.invoiceDate,
    required this.totalStone,
    required this.totalPacketPcs,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.paymentAmount,
    required this.outstandingAmount,
    required this.status,
    required this.partyName,
  });

  factory AdminSaleInvoiceSummary.fromJson(Map<String, dynamic> j) {
    return AdminSaleInvoiceSummary(
      invoiceId: _toInt(j['Sale_Invoice_ID']),
      invoiceNo: _toStr(j['Sale_Invoice_No']),
      invoiceDate: _toStr(j['Sale_Invoicedate']),
      totalStone: _toInt(j['Total_Stone']),
      totalPacketPcs: _toInt(j['Total_PacketPcs']),
      totalCarat: _toDouble(j['Total_Carat']),
      pricePerCts: _toDouble(j['Price_Per_Cts']),
      totalAmt: _toDouble(j['Total_Amt']),
      netAmt: _toDouble(j['Net_Amt']),
      grossAmt: _toDouble(j['Gross_Amt']),
      paymentAmount: _toDouble(j['Payment_Amount']),
      outstandingAmount: _toDouble(j['Outstanding_Amount']),
      status: _toStr(j['Status']),
      partyName: _toStr(j['Party_Name']),
    );
  }
}

class AdminSaleInvoiceSummaryResponse {
  final String message;
  final String error;
  final List<AdminSaleInvoiceSummary> rows;
  final bool hasResultList;

  const AdminSaleInvoiceSummaryResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.hasResultList,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList;

  factory AdminSaleInvoiceSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminSaleInvoiceSummaryResponse(
      message: _toStr(j['Message']),
      error: _toStr(j['Error']),
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminSaleInvoiceSummary.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

// ---------------------------------------------------------------------------
// Sale invoice DETAIL (get-sales-invoice-detail) - one row per stone
// ---------------------------------------------------------------------------

class AdminSaleDetailStone {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final int stockId;
  final String stoneNo;
  final String locationId;
  final String labReportNo;
  final String labName;
  final String shapeName;
  final int pcs;
  final double cts;
  final double liveRap;
  final double saleDiscount;
  final double saleRate;
  final double saleAmt;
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

  const AdminSaleDetailStone({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.stockId,
    required this.stoneNo,
    required this.locationId,
    required this.labReportNo,
    required this.labName,
    required this.shapeName,
    required this.pcs,
    required this.cts,
    required this.liveRap,
    required this.saleDiscount,
    required this.saleRate,
    required this.saleAmt,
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

  factory AdminSaleDetailStone.fromJson(Map<String, dynamic> j) {
    return AdminSaleDetailStone(
      saleInvoiceId: _toInt(j['Sale_Invoice_ID']),
      saleInvoiceNo: _toStr(j['Sale_Invoice_No']),
      saleInvoiceDate: _toStr(j['Sale_Invoicedate']),
      stockId: _toInt(j['Stock_ID']),
      stoneNo: _toStr(j['Stone_NO']),
      locationId: _toStr(j['Location_ID']),
      labReportNo: _toStr(j['Lab_Report_No']),
      labName: _toStr(j['Lab_Name']),
      shapeName: _toStr(j['Shape_Name']),
      pcs: _toInt(j['Pcs']),
      cts: _toDouble(j['Cts']),
      liveRap: _toDouble(j['Live_Rap']),
      saleDiscount: _toDouble(j['Sale_Discount']),
      saleRate: _toDouble(j['Sale_Rate']),
      saleAmt: _toDouble(j['Sale_Amt']),
      finalAmt: _toDouble(j['Final_Amt']),
      liveRapAmount: _toDouble(j['Live_Rap_Amount']),
      colorName: _toStr(j['Color_Name']),
      clarityName: _toStr(j['Clarity_Name']),
      cutName: _toStr(j['Cut_Name']),
      polishName: _toStr(j['Polish_Name']),
      symmName: _toStr(j['Symm_Name']),
      flrIntensName: _toStr(j['FlrIntens_Name']),
      flrColorName: _toStr(j['FlrColor_Name']),
      measurement: _toStr(j['Measurement']),
      labLink: _toStr(j['LabLink']),
      stoneImgUrl: _toStr(j['Stone_Img_url']),
      videoUrl: _toStr(j['Video_url']),
      cvdHpht: _toStr(j['CVD_HPHT']),
      status: _toStr(j['Status']),
      partyName: _toStr(j['Party_Name']),
    );
  }
}

class AdminSaleDetailResponse {
  final String message;
  final String error;
  final List<AdminSaleDetailStone> rows;
  final bool hasResultList;

  const AdminSaleDetailResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.hasResultList,
  });

  bool get isValidSuccess => error.isEmpty && hasResultList;

  factory AdminSaleDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminSaleDetailResponse(
      message: _toStr(j['Message']),
      error: _toStr(j['Error']),
      hasResultList: result is List,
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminSaleDetailStone.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}