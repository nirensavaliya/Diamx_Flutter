double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();

double _firstAmount(List<dynamic> values) {
  for (final value in values) {
    final amount = _d(value);
    if (amount != 0) return amount;
  }
  return 0;
}

// Uses [other] only when [key] is not in the response at all.
double _keyOr(Map<String, dynamic> j, String key, String other) =>
    _d(j.containsKey(key) ? j[key] : j[other]);

class JewelleryInvoiceItem {
  final int saleInvoiceId;
  final int saleInvoiceDetailId;
  final int stockId;
  final String saleInvoiceNo;
  final String jewelleryNo;
  final String name;
  final String type;
  final String subType;
  final String styleNo;
  final String metal;
  final double metalWeight;
  final double extraMetalWeight;
  final String extraMetalName;
  final double totalMetalGrossWeight;
  final double totalMetalWeight;
  final double weight;
  final int stonePcs;
  final double stoneWeight;
  final double totalStoneWeight;
  final double originalAmt;
  final double saleAmt;
  final double totalAmt;
  final double netAmt;
  final double price;
  final double finalAmt;
  final String status;
  final String stockStatus;
  final String location;
  final String lab;
  final String labReportNo;
  final String vendor;
  final String imageUrl;
  final String jewellerySize;
  final String diamondLab;
  final String diamondShape;
  final String diamondColor;
  final String diamondClarity;
  final String diamondType;
  final String growthType;
  final String diamondSize;
  final double diamondRate;
  final double stoneCost;
  final String metalAmt;
  final String extraMetalAmt;
  final double metalRate;
  final double metalAmtValue;
  final double extraMetalAmtValue;
  final double labourCost;
  final double costRate;
  final double detailMetalWeight;
  final double detailStoneWeight;
  final double detailGrossWeight;
  final double displayAmt;

  const JewelleryInvoiceItem({
    required this.saleInvoiceId,
    required this.saleInvoiceDetailId,
    required this.stockId,
    required this.saleInvoiceNo,
    required this.jewelleryNo,
    required this.name,
    required this.type,
    required this.subType,
    required this.styleNo,
    required this.metal,
    required this.metalWeight,
    required this.extraMetalWeight,
    this.extraMetalName = '',
    required this.totalMetalGrossWeight,
    this.totalMetalWeight = 0,
    this.weight = 0,
    required this.stonePcs,
    required this.stoneWeight,
    this.totalStoneWeight = 0,
    required this.originalAmt,
    required this.saleAmt,
    this.totalAmt = 0,
    this.netAmt = 0,
    this.price = 0,
    required this.finalAmt,
    required this.status,
    required this.stockStatus,
    required this.location,
    required this.lab,
    required this.labReportNo,
    required this.vendor,
    required this.imageUrl,
    required this.jewellerySize,
    required this.diamondLab,
    required this.diamondShape,
    required this.diamondColor,
    required this.diamondClarity,
    required this.diamondType,
    this.growthType = '',
    this.diamondSize = '',
    required this.diamondRate,
    this.stoneCost = 0,
    required this.metalAmt,
    required this.extraMetalAmt,
    this.metalRate = 0,
    this.metalAmtValue = 0,
    this.extraMetalAmtValue = 0,
    required this.labourCost,
    required this.costRate,
    this.detailMetalWeight = 0,
    this.detailStoneWeight = 0,
    this.detailGrossWeight = 0,
    this.displayAmt = 0,
  });

  factory JewelleryInvoiceItem.fromJson(Map<String, dynamic> j) {
    final metalAmtRaw = _s(j['MetalAmt']);
    final extraMetalAmtRaw = _s(j['ExtraMetalAmt']);
    return JewelleryInvoiceItem(
      saleInvoiceId: _i(j['Sale_Invoice_ID']),
      saleInvoiceDetailId: _i(j['Sale_Invoice_Detail_ID']),
      stockId: _i(j['Stock_ID']),
      saleInvoiceNo: _s(j['Sale_Invoice_No']),
      jewelleryNo: _s(j['Jewellery_No']),
      name: _s(j['Jewellery_Name']),
      type: _s(j['Type']),
      subType: _s(j['Sub_Type']),
      styleNo: _s(j['Style_No']),
      metal: _s(j['Metal']),
      metalWeight: _d(j['Metal_Weight']),
      extraMetalWeight: _d(j['Extra_Metal_Weight']),
      extraMetalName: _s(j['OtherMetal']).isNotEmpty
          ? _s(j['OtherMetal'])
          : _s(j['Extra_Metal_Name']),
      totalMetalGrossWeight: _d(j['Total_Metal_Gross_Weight']),
      totalMetalWeight: _d(j['Total_Metal_Weight']),
      weight: _d(j['Weight']),
      stonePcs: _i(j['Stone_Pcs']),
      stoneWeight: _d(j['Stone_Weight']),
      totalStoneWeight: _d(j['Total_Stone_Weight']),
      originalAmt: _d(j['Original_Amt']),
      saleAmt: _d(j['Sale_Amt']),
      totalAmt: _firstAmount([j['Total_Amt'], j['Total_Amt']]),
      netAmt: _d(j['Net_Amt']),
      price: _d(j['Price']),
      finalAmt: _d(j['Final_Amt']),
      status: _s(j['Jewellery_Status']),
      stockStatus: _s(j['StockStatus']),
      location: _s(j['Location']),
      lab: _s(j['Lab']),
      labReportNo: _s(j['Lab_Report_No']),
      vendor: _s(j['Vendor']),
      imageUrl: _s(j['Img_Video_1']),
      jewellerySize: _s(j['Jewellery_Size']),
      diamondLab: _s(j['Diamond_Lab']),
      diamondShape: _s(j['Diamond_Shape']),
      diamondColor: _s(j['Diamond_Color']),
      diamondClarity: _s(j['Diamond_Clarity']),
      diamondType: _s(j['Diamond_Type']),
      growthType: _s(j['GrowthType']).isNotEmpty
          ? _s(j['GrowthType'])
          : _s(j['Growth_Type']),
      diamondSize: _s(j['Diamond_Size']),
      diamondRate: _d(j['Diamond_Rate']),
      stoneCost: _d(j['Stone_Cost']),
      metalAmt: metalAmtRaw,
      extraMetalAmt: extraMetalAmtRaw,
      metalRate: _d(j['Metal_Rate']),
      metalAmtValue: _firstAmount([j['MetalAmt'], j['Metal_Amt']]),
      extraMetalAmtValue: _firstAmount([j['ExtraMetalAmt'], j['Extra_Metal_Amt']]),
      labourCost: _d(j['Labour_Cost']),
      costRate: _d(j['Cost_Rate']),
      detailMetalWeight: _keyOr(j, 'Metal_Weight', 'Total_Metal_Weight'),
      detailStoneWeight: _keyOr(j, 'Stone_Weight', 'Total_Stone_Weight'),
      detailGrossWeight:
          _keyOr(j, 'Total_Metal_Weight', 'Total_Metal_Gross_Weight'),
      displayAmt: _keyOr(j, 'Total_Amt', 'Final_Amt'),
    );
  }

  bool get isPending => status.toUpperCase().contains('PENDING');
}
