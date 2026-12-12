class DashboardStockResponse {
  const DashboardStockResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.stockSummary,
    required this.saleMemo,
    required this.transactions,
  });

  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<DashboardStockSummary> stockSummary;
  final List<DashboardSaleMemo> saleMemo;
  final List<DashboardTransaction> transactions;

  bool get hasError => error.trim().isNotEmpty;
  bool get isValidSuccess => isSuccess && !hasError && !isSessionExpire;

  factory DashboardStockResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'] is Map
        ? Map<String, dynamic>.from(j['Result'] as Map)
        : <String, dynamic>{};

    List<T> parseList<T>(dynamic raw, T Function(Map<String, dynamic>) from) {
      if (raw is! List) return const [];
      return raw
          .whereType<Map>()
          .map((e) => from(Map<String, dynamic>.from(e)))
          .toList();
    }

    return DashboardStockResponse(
      message: j['Message']?.toString() ?? '',
      error: j['Error']?.toString() ?? '',
      isSessionExpire: _toBool(j['IsSessionExpire']),
      isSuccess: _toBool(j['IsSuccess']),
      statusCode: j['StatusCode']?.toString() ?? '',
      stockSummary: parseList(
        result['StockSummary'],
        DashboardStockSummary.fromJson,
      ),
      saleMemo: parseList(result['SaleMemo'], DashboardSaleMemo.fromJson),
      transactions: parseList(
        result['Transactions'],
        DashboardTransaction.fromJson,
      ),
    );
  }
}

class DashboardStockSummary {
  const DashboardStockSummary({
    required this.name,
    required this.total,
    required this.pcs,
    required this.cts,
    required this.amount,
  });

  final String name;
  final int total;
  final int pcs;
  final double cts;
  final double amount;

  factory DashboardStockSummary.fromJson(Map<String, dynamic> j) =>
      DashboardStockSummary(
        name: j['Name']?.toString() ?? '',
        total: _toInt(j['Total']),
        pcs: _toInt(j['Pcs']),
        cts: _toDouble(j['Cts']),
        amount: _toDouble(j['Amount']),
      );
}

class DashboardSaleMemo {
  const DashboardSaleMemo({
    required this.date,
    required this.totalSale,
    required this.salePcs,
    required this.saleCts,
    required this.saleAmount,
    required this.totalMemo,
    required this.memoPcs,
    required this.memoCts,
    required this.memoAmount,
  });

  final DateTime? date;
  final int totalSale;
  final int salePcs;
  final double saleCts;
  final double saleAmount;
  final int totalMemo;
  final int memoPcs;
  final double memoCts;
  final double memoAmount;

  factory DashboardSaleMemo.fromJson(Map<String, dynamic> j) =>
      DashboardSaleMemo(
        date: DateTime.tryParse(j['Date']?.toString() ?? ''),
        totalSale: _toInt(j['Total_Sale']),
        salePcs: _toInt(j['Sale_Pcs']),
        saleCts: _toDouble(j['Sale_Cts']),
        saleAmount: _toDouble(j['Sale_Amount']),
        totalMemo: _toInt(j['Total_Memo']),
        memoPcs: _toInt(j['Memo_Pcs']),
        memoCts: _toDouble(j['Memo_Cts']),
        memoAmount: _toDouble(j['Memo_Amount']),
      );
}

class DashboardTransaction {
  const DashboardTransaction({
    required this.type,
    required this.date,
    required this.invoiceNo,
    required this.pcs,
    required this.cts,
    required this.rate,
    required this.amount,
  });

  final String type;
  final DateTime? date;
  final String invoiceNo;
  final int pcs;
  final double cts;
  final double rate;
  final double amount;

  factory DashboardTransaction.fromJson(Map<String, dynamic> j) =>
      DashboardTransaction(
        type: j['Type']?.toString() ?? '',
        date: DateTime.tryParse(j['Date']?.toString() ?? ''),
        invoiceNo: j['Invoice_No']?.toString() ?? '',
        pcs: _toInt(j['Pcs']),
        cts: _toDouble(j['Cts']),
        rate: _toDouble(j['Rate']),
        amount: _toDouble(j['Amount']),
      );
}

int _toInt(dynamic v) =>
    v is int ? v : (v is num ? v.toInt() : int.tryParse('$v') ?? 0);

double _toDouble(dynamic v) =>
    v is double ? v : (v is num ? v.toDouble() : double.tryParse('$v') ?? 0.0);

bool _toBool(dynamic v) {
  if (v is bool) return v;
  if (v is num) return v != 0;
  final s = v?.toString().trim().toLowerCase() ?? '';
  return s == 'true' || s == '1';
}