double _d(dynamic v) => v == null ? 0.0 : (double.tryParse(v.toString()) ?? 0.0);
int _i(dynamic v) => v == null ? 0 : (int.tryParse(v.toString()) ?? 0);
String _s(dynamic v) => v?.toString() ?? '';

class AdminMixSaleSummary {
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

  const AdminMixSaleSummary({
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

  factory AdminMixSaleSummary.fromJson(Map<String, dynamic> j) =>
      AdminMixSaleSummary(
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

class AdminMixSaleSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminMixSaleSummary> rows;

  const AdminMixSaleSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminMixSaleSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminMixSaleSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          AdminMixSaleSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

//mix-sale-invoice-details

class AdminMixSaleDetailItem {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final String packetName;
  final int packetId;
  final int pcs;
  final double cts;
  final double rate;
  final double amount;
  final double finalAmt;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String shade;
  final String cut;
  final String category;
  final String diamondType;
  final String location;
  final String growthType;
  final String image;
  final String video;
  final String status;
  final String partyName;

  const AdminMixSaleDetailItem({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.packetName,
    required this.packetId,
    required this.pcs,
    required this.cts,
    required this.rate,
    required this.amount,
    required this.finalAmt,
    required this.shape,
    required this.size,
    required this.color,
    required this.clarity,
    required this.shade,
    required this.cut,
    required this.category,
    required this.diamondType,
    required this.location,
    required this.growthType,
    required this.image,
    required this.video,
    required this.status,
    required this.partyName,
  });

  factory AdminMixSaleDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminMixSaleDetailItem(
        saleInvoiceId: _i(j['Sale_Invoice_ID']),
        saleInvoiceNo: _s(j['Sale_Invoice_No']),
        saleInvoiceDate: _s(j['Sale_Invoicedate']),
        packetName: _s(j['Packet_Name']),
        packetId: _i(j['Packet_Id']),
        pcs: _i(j['Pcs']),
        cts: _d(j['Cts']),
        rate: _d(j['Rate']),
        amount: _d(j['Amount']),
        finalAmt: _d(j['Final_Amt']),
        shape: _s(j['Shape']),
        size: _s(j['Size']),
        color: _s(j['Color']),
        clarity: _s(j['Clarity']),
        shade: _s(j['Shade']),
        cut: _s(j['Cut']),
        category: _s(j['Category']),
        diamondType: _s(j['Diamond_Type']),
        location: _s(j['Location']),
        growthType: _s(j['Growth_Type']),
        image: _s(j['Image']),
        video: _s(j['Video']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminMixSaleDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminMixSaleDetailItem> rows;

  const AdminMixSaleDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminMixSaleDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminMixSaleDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminMixSaleDetailItem.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}