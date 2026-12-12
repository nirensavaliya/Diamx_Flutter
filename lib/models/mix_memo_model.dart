double _d(dynamic v) => v == null ? 0.0 : (double.tryParse(v.toString()) ?? 0.0);
int _i(dynamic v) => v == null ? 0 : (int.tryParse(v.toString()) ?? 0);
String _s(dynamic v) => v?.toString() ?? '';

class AdminMixMemoSummary {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final int totalStone;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final double netAmt;
  final double grossAmt;
  final String status;
  final String partyName;

  const AdminMixMemoSummary({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.totalStone,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.netAmt,
    required this.grossAmt,
    required this.status,
    required this.partyName,
  });

  factory AdminMixMemoSummary.fromJson(Map<String, dynamic> j) =>
      AdminMixMemoSummary(
        memoId: _i(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
        totalStone: _i(j['Total_Stone']),
        totalCarat: _d(j['Total_Carat']),
        pricePerCts: _d(j['Price_Per_Cts']),
        totalAmt: _d(j['Total_Amt']),
        netAmt: _d(j['Net_Amt']),
        grossAmt: _d(j['Gross_Amt']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminMixMemoSummaryResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminMixMemoSummary> rows;

  const AdminMixMemoSummaryResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminMixMemoSummaryResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminMixMemoSummaryResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          AdminMixMemoSummary.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}

//mix-memo-detail

class AdminMixMemoDetailItem {
  final int memoId;
  final String memoNo;
  final String memoDate;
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

  const AdminMixMemoDetailItem({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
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

  bool get hasImage => image.trim().isNotEmpty;
  bool get hasVideo => video.trim().isNotEmpty;

  factory AdminMixMemoDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminMixMemoDetailItem(
        memoId: _i(j['Memo_ID']),
        memoNo: _s(j['Memo_No']),
        memoDate: _s(j['Memo_Date']),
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

class AdminMixMemoDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminMixMemoDetailItem> rows;

  const AdminMixMemoDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminMixMemoDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminMixMemoDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminMixMemoDetailItem.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}