double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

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
      invoiceNo: (j['Sale_Invoice_No'] ?? '').toString(),
      invoiceDate: (j['Sale_Invoicedate'] ?? '').toString(),
      totalStone: _toInt(j['Total_Stone']),
      totalPacketPcs: _toInt(j['Total_PacketPcs']),
      totalCarat: _toDouble(j['Total_Carat']),
      pricePerCts: _toDouble(j['Price_Per_Cts']),
      totalAmt: _toDouble(j['Total_Amt']),
      netAmt: _toDouble(j['Net_Amt']),
      grossAmt: _toDouble(j['Gross_Amt']),
      paymentAmount: _toDouble(j['Payment_Amount']),
      outstandingAmount: _toDouble(j['Outstanding_Amount']),
      status: (j['Status'] ?? '').toString(),
      partyName: (j['Party_Name'] ?? '').toString(),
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
      message: (j['Message'] ?? '').toString(),
      error: (j['Error'] ?? '').toString(),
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