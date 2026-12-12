double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => (v ?? '').toString();

class StockSearchRow {
  final int rowNo;
  final int stockId;
  final String stoneNo;
  final String stockStatus;
  final String branch;
  final String location;
  final String department;
  final double weight;
  final String shape;
  final String color;
  final String clarity;
  final String cut;
  final String polish;
  final String symm;
  final String flrIntens;
  final String measurement;
  final String lab;
  final String labReportNo;
  final double webRate;
  final double webAmt;
  final String labLink;
  final double ratio;
  final String imageUrl;
  final String videoUrl;

  const StockSearchRow({
    required this.rowNo,
    required this.stockId,
    required this.stoneNo,
    required this.stockStatus,
    required this.branch,
    required this.location,
    required this.department,
    required this.weight,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.cut,
    required this.polish,
    required this.symm,
    required this.flrIntens,
    required this.measurement,
    required this.lab,
    required this.labReportNo,
    required this.webRate,
    required this.webAmt,
    required this.labLink,
    required this.ratio,
    required this.imageUrl,
    required this.videoUrl,
  });

  factory StockSearchRow.fromJson(Map<String, dynamic> j) => StockSearchRow(
    rowNo: _toInt(j['ROWNO']),
    stockId: _toInt(j['Stock_ID']),
    stoneNo: _s(j['Stone_NO']),
    stockStatus: _s(j['StockStatus']),
    branch: _s(j['Branch']),
    location: _s(j['Location']),
    department: _s(j['Department']),
    weight: _toDouble(j['Weight']), // API me string "10.000" aata hai
    shape: _s(j['Shape']),
    color: _s(j['Color']),
    clarity: _s(j['Clarity']),
    cut: _s(j['Cut']),
    polish: _s(j['Polish']),
    symm: _s(j['Symm']),
    flrIntens: _s(j['FlrIntens']),
    measurement: _s(j['Measurement']),
    lab: _s(j['Lab']),
    labReportNo: _s(j['Lab_Report_No']),
    webRate: _toDouble(j['Web_Rate']),
    webAmt: _toDouble(j['Web_Amt']),
    labLink: _s(j['LabLink']),
    ratio: _toDouble(j['Ratio']), // null -> 0
    imageUrl: _s(j['Stone_Img_url']),
    videoUrl: _s(j['Video_url']),
  );
}

class StockSearchSummary {
  final int totalRows;
  final double weight;
  final double liveRap;
  final double saleAmt;
  final double saleRate;
  final double saleDisc;
  final double costLiveRap;
  final double costAmt;
  final double costRate;
  final double costDisc;

  const StockSearchSummary({
    required this.totalRows,
    required this.weight,
    required this.liveRap,
    required this.saleAmt,
    required this.saleRate,
    required this.saleDisc,
    required this.costLiveRap,
    required this.costAmt,
    required this.costRate,
    required this.costDisc,
  });

  factory StockSearchSummary.fromJson(Map<String, dynamic> j) =>
      StockSearchSummary(
        totalRows: _toInt(j['TotalRows']),
        weight: _toDouble(j['Weight']),
        liveRap: _toDouble(j['LiveRap']),
        saleAmt: _toDouble(j['SaleAmt']),
        saleRate: _toDouble(j['SaleRate']),
        saleDisc: _toDouble(j['saleDisc']), // API me chhota 's' hai
        costLiveRap: _toDouble(j['CostLiveRAP']),
        costAmt: _toDouble(j['CostAmt']),
        costRate: _toDouble(j['CostRate']),
        costDisc: _toDouble(j['CostDisc']),
      );
}


class StockSearchResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final List<StockSearchRow> rows;
  final StockSearchSummary? summary;
  final bool hasResult;

  const StockSearchResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.rows,
    required this.summary,
    required this.hasResult,
  });

  bool get isValidSuccess => error.isEmpty && hasResult && !isSessionExpire;

  factory StockSearchResponse.fromJson(Map<String, dynamic> j) {
    // Yahan "Result" List nahi, Map hai: {rows: [...], summary: {...}}
    final result = j['Result'];
    final map = result is Map ? Map<String, dynamic>.from(result) : null;
    final rawRows = map?['rows'];
    final rawSummary = map?['summary'];
    return StockSearchResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResult: map != null,
      rows: rawRows is List
          ? rawRows
          .whereType<Map>()
          .map((e) =>
          StockSearchRow.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : [],
      summary: rawSummary is Map
          ? StockSearchSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : null,
    );
  }
}