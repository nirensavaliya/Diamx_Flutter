double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => (v ?? '').toString();

class StockDetail {
  final int stockId;
  final String stoneNo;
  final String shape;
  final String color;
  final String clarity;
  final String cut;
  final String polish;
  final String symm;
  final String flrIntens;
  final String lab;
  final String labReportNo;
  final double webRate;
  final double webAmt;
  final String measurement;
  final String totalDepth;
  final String tableDiameterPer;
  final double crownHeight;
  final double crownAngle;
  final double pavilionHeight;
  final double pavilionAngle;
  final String girdleName;
  final String girdlePer;
  final String culetSize;
  final String shade;
  final String cvdHpht;
  final String stoneImgUrl;
  final String videoUrl;
  final String certificateFileUrl;

  const StockDetail({
    required this.stockId,
    required this.stoneNo,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.cut,
    required this.polish,
    required this.symm,
    required this.flrIntens,
    required this.lab,
    required this.labReportNo,
    required this.webRate,
    required this.webAmt,
    required this.measurement,
    required this.totalDepth,
    required this.tableDiameterPer,
    required this.crownHeight,
    required this.crownAngle,
    required this.pavilionHeight,
    required this.pavilionAngle,
    required this.girdleName,
    required this.girdlePer,
    required this.culetSize,
    required this.shade,
    required this.cvdHpht,
    required this.stoneImgUrl,
    required this.videoUrl,
    required this.certificateFileUrl,
  });

  factory StockDetail.fromJson(Map<String, dynamic> j) => StockDetail(
    stockId: _toInt(j['Stock_ID']),
    stoneNo: _s(j['Stone_NO']),
    shape: _s(j['Shape']),
    color: _s(j['Color']),
    clarity: _s(j['Clarity']),
    cut: _s(j['Cut']),
    polish: _s(j['Polish']),
    symm: _s(j['Symm']),
    flrIntens: _s(j['FLR_Intens']),
    lab: _s(j['Lab']),
    labReportNo: _s(j['Lab_Report_No']),
    webRate: _toDouble(j['Web_Rate']),
    webAmt: _toDouble(j['Web_Amt']),
    measurement: _s(j['Measurement']),
    totalDepth: _s(j['Total_Depth']),
    tableDiameterPer: _s(j['Table_Diameter_Per']),
    crownHeight: _toDouble(j['CrownHeight']),
    crownAngle: _toDouble(j['CrownAngle']),
    pavilionHeight: _toDouble(j['PavillionHeight']), // API me spelling "Pavillion"
    pavilionAngle: _toDouble(j['PavillionAngle']),
    girdleName: _s(j['GirdleName']),
    girdlePer: _s(j['Girdle_Per']),
    culetSize: _s(j['CuletSize']),
    shade: _s(j['Shade']),
    cvdHpht: _s(j['CVD_HPHT']),
    stoneImgUrl: _s(j['Stone_Img_url']),
    videoUrl: _s(j['Video_url']),
    certificateFileUrl: _s(j['Certificate_file_url']),
  );
}

class StockDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResultList;
  final StockDetail? detail;

  const StockDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResultList,
    required this.detail,
  });

  bool get isValidSuccess =>
      error.isEmpty && hasResultList && !isSessionExpire && detail != null;

  factory StockDetailResponse.fromJson(Map<String, dynamic> j) {
    // Yahan "Result" List hai (1 item)
    final result = j['Result'];
    final first = result is List && result.isNotEmpty && result.first is Map
        ? Map<String, dynamic>.from(result.first as Map)
        : null;
    return StockDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResultList: result is List,
      detail: first == null ? null : StockDetail.fromJson(first),
    );
  }
}