double _d(dynamic v) => v == null ? 0.0 : (double.tryParse(v.toString()) ?? 0.0);
int _i(dynamic v) => v == null ? 0 : (int.tryParse(v.toString()) ?? 0);
String _s(dynamic v) => v?.toString() ?? '';

class AdminJewellerySaleDetailItem {
  final int saleInvoiceId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final int stockId;
  final String jewelleryNo;
  final String jewelleryName;
  final String type;
  final String subType;
  final String lab;
  final String labReportNo;
  final double metalWeight;
  final double totalMetalGrossWeight;
  final double extraMetalWeight;
  final int stonePcs;
  final double stoneWeight;
  final double saleAmt;
  final double finalAmt;
  final String jewellerySize;
  final String location;
  final String diamondLab;
  final String shape;
  final String color;
  final String clarity;
  final String diamondType;
  final String diamondPosition;
  final String diamondSize;
  final String growthType;
  final double stoneCost;
  final double diamondRate;
  final double totalStoneWeight;
  final String metal;
  final double metalRate;
  final double metalAmt;
  final String otherMetal;
  final double otherMetalRate;
  final double extraMetalAmt;
  final double finalCost;
  final String status;
  final String partyName;

  const AdminJewellerySaleDetailItem({
    required this.saleInvoiceId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.stockId,
    required this.jewelleryNo,
    required this.jewelleryName,
    required this.type,
    required this.subType,
    required this.lab,
    required this.labReportNo,
    required this.metalWeight,
    required this.totalMetalGrossWeight,
    required this.extraMetalWeight,
    required this.stonePcs,
    required this.stoneWeight,
    required this.saleAmt,
    required this.finalAmt,
    required this.jewellerySize,
    required this.location,
    required this.diamondLab,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.diamondType,
    required this.diamondPosition,
    required this.diamondSize,
    required this.growthType,
    required this.stoneCost,
    required this.diamondRate,
    required this.totalStoneWeight,
    required this.metal,
    required this.metalRate,
    required this.metalAmt,
    required this.otherMetal,
    required this.otherMetalRate,
    required this.extraMetalAmt,
    required this.finalCost,
    required this.status,
    required this.partyName,
  });

  factory AdminJewellerySaleDetailItem.fromJson(Map<String, dynamic> j) =>
      AdminJewellerySaleDetailItem(
        saleInvoiceId: _i(j['Sale_Invoice_ID']),
        saleInvoiceNo: _s(j['Sale_Invoice_No']),
        saleInvoiceDate: _s(j['Sale_Invoicedate']),
        stockId: _i(j['Stock_ID']),
        jewelleryNo: _s(j['Jewellery_No']),
        jewelleryName: _s(j['Jewellery_Name']),
        type: _s(j['Type']),
        subType: _s(j['Sub_Type']),
        lab: _s(j['Lab']),
        labReportNo: _s(j['Lab_Report_No']),
        metalWeight: _d(j['Metal_Weight']),
        totalMetalGrossWeight: _d(j['Total_Metal_Gross_Weight']),
        extraMetalWeight: _d(j['Extra_Metal_Weight']),
        stonePcs: _i(j['Stone_Pcs']),
        stoneWeight: _d(j['Stone_Weight']),
        saleAmt: _d(j['Sale_Amt']),
        finalAmt: _d(j['Final_Amt']),
        jewellerySize: _s(j['Jewellery_Size']),
        location: _s(j['Location']),
        diamondLab: _s(j['Diamond_Lab']),
        shape: _s(j['Shape']),
        color: _s(j['Color']),
        clarity: _s(j['Clarity']),
        diamondType: _s(j['Diamond_Type']),
        diamondPosition: _s(j['Diamond_Position']),
        diamondSize: _s(j['Diamond_Size']),
        growthType: _s(j['GrowthType']),
        stoneCost: _d(j['Stone_Cost']),
        diamondRate: _d(j['Diamond_Rate']),
        totalStoneWeight: _d(j['Total_Stone_Weight']),
        metal: _s(j['Metal']),
        metalRate: _d(j['Metal_Rate']),
        metalAmt: _d(j['MetalAmt']),
        otherMetal: _s(j['OtherMetal']),
        otherMetalRate: _d(j['OtherMetal_Rate']),
        extraMetalAmt: _d(j['ExtraMetalAmt']),
        finalCost: _d(j['Final_Cost']),
        status: _s(j['Status']),
        partyName: _s(j['Party_Name']),
      );
}

class AdminJewellerySaleDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;
  final List<AdminJewellerySaleDetailItem> rows;

  const AdminJewellerySaleDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
    required this.rows,
  });

  bool get isValidSuccess => isSuccess && statusCode == '200';

  factory AdminJewellerySaleDetailResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    return AdminJewellerySaleDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      statusCode: _s(j['StatusCode']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => AdminJewellerySaleDetailItem.fromJson(
          Map<String, dynamic>.from(e)))
          .toList()
          : [],
    );
  }
}