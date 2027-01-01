
double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

int _i(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null'
        ? ''
        : '$v'.trim();

bool _b(dynamic v) =>
    v is bool
        ? v
        : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class InvoiceReturnJewelleryDetailItem {
  const InvoiceReturnJewelleryDetailItem({
    required this.saleReturnInvoiceId,
    required this.saleReturnDetailId,
    required this.saleReturnInvoiceNo,
    required this.saleAmt,
    required this.stockId,
    required this.jewelleryNo,
    required this.stockStatus,
    required this.jewelleryName,
    required this.type,
    required this.subType,
    required this.lab,
    required this.labReportNo,
    required this.vendor,
    required this.location,
    required this.metalWeight,
    required this.totalMetalGrossWeight,
    required this.extraMetalWeight,
    required this.stoneWeight,
    required this.originalAmt,
    required this.finalAmt,
    required this.stonePcs,
    required this.remark,
    required this.mfgCode,
    required this.jewellerySize,
    required this.pairStockNo,
    required this.diamondCertificate,
    required this.diamondLab,
    required this.diamondShape,
    required this.diamondColor,
    required this.diamondClarity,
    required this.diamondType,
    required this.diamondPosition,
    required this.diamondSize,
    required this.diamondGrowthType,
    required this.diamondStoneCost,
    required this.diamondRemark,
    required this.diamondRate,
    required this.stonePointerSize,
    required this.totalStoneWeight,
    required this.metal,
    required this.metalRate,
    required this.metalAmt,
    required this.otherMetal,
    required this.otherMetalRate,
    required this.extraMetalAmt,
    required this.labourType,
    required this.labourCost,
    required this.jewelleryFor,
    required this.appraisal,
    required this.imgVideo1,
    required this.totalColorStonePcs,
    required this.totalColorStoneWeight,
    required this.totalEnomalWeight,
    required this.cardDesignName,
    required this.lockType,
    required this.styleNo,
    required this.costRate,
  });

  final int saleReturnInvoiceId;
  final int saleReturnDetailId;
  final String saleReturnInvoiceNo;
  final double saleAmt;
  final int stockId;
  final String jewelleryNo;
  final String stockStatus;
  final String jewelleryName;
  final String type;
  final String subType;
  final String lab;
  final String labReportNo;
  final String vendor;
  final String location;
  final double metalWeight;
  final double totalMetalGrossWeight;
  final double extraMetalWeight;
  final double stoneWeight;
  final double originalAmt;
  final double finalAmt;
  final int stonePcs;
  final String remark;
  final String mfgCode;
  final String jewellerySize;
  final String pairStockNo;
  final String diamondCertificate;
  final String diamondLab;
  final String diamondShape;
  final String diamondColor;
  final String diamondClarity;
  final String diamondType;
  final String diamondPosition;
  final String diamondSize;
  final String diamondGrowthType;
  final double diamondStoneCost;
  final String diamondRemark;
  final double diamondRate;
  final double stonePointerSize;
  final double totalStoneWeight;
  final String metal;
  final double metalRate;
  final double metalAmt;
  final String otherMetal;
  final double otherMetalRate;
  final double extraMetalAmt;
  final String labourType;
  final double labourCost;
  final String jewelleryFor;
  final String appraisal;
  final String imgVideo1;
  final int totalColorStonePcs;
  final double totalColorStoneWeight;
  final double totalEnomalWeight;
  final String cardDesignName;
  final String lockType;
  final String styleNo;
  final double costRate;

  factory InvoiceReturnJewelleryDetailItem.fromJson(Map<String, dynamic> j) {
    return InvoiceReturnJewelleryDetailItem(
      saleReturnInvoiceId: _i(j['Sale_Return_Invoice_ID']),
      saleReturnDetailId: _i(j['Sale_Return_Detail_ID']),
      saleReturnInvoiceNo: _s(j['Sale_Return_Invoice_No']),
      saleAmt: _d(j['Sale_Amt']),
      stockId: _i(j['Stock_ID']),
      jewelleryNo: _s(j['Jewellery_No']),
      stockStatus: _s(j['StockStatus']),
      jewelleryName: _s(j['Jewellery_Name']),
      type: _s(j['Type']),
      subType: _s(j['Sub_Type']),
      lab: _s(j['Lab']),
      labReportNo: _s(j['Lab_Report_No']),
      vendor: _s(j['Vendor']),
      location: _s(j['Location']),
      metalWeight: _d(j['Metal_Weight']),
      totalMetalGrossWeight: _d(j['Total_Metal_Gross_Weight']),
      extraMetalWeight: _d(j['Extra_Metal_Weight']),
      stoneWeight: _d(j['Stone_Weight']),
      originalAmt: _d(j['Original_Amt']),
      finalAmt: _d(j['Final_Amt']),
      stonePcs: _i(j['Stone_Pcs']),
      remark: _s(j['Remark']),
      mfgCode: _s(j['Mfg_Code']),
      jewellerySize: _s(j['Jewellery_Size']),
      pairStockNo: _s(j['PairStock_No']),
      diamondCertificate: _s(j['Diamond_Certificate']),
      diamondLab: _s(j['Diamond_Lab']),
      diamondShape: _s(j['Diamond_Shape']),
      diamondColor: _s(j['Diamond_Color']),
      diamondClarity: _s(j['Diamond_Clarity']),
      diamondType: _s(j['Diamond_Type']),
      diamondPosition: _s(j['Diamond_Position']),
      diamondSize: _s(j['Diamond_Size']),
      diamondGrowthType: _s(j['Diamond_GrowthType']),
      diamondStoneCost: _d(j['Diamond_Stone_Cost']),
      diamondRemark: _s(j['Diamond_Remark']),
      diamondRate: _d(j['Diamond_Rate']),
      stonePointerSize: _d(j['StonePointer_Size']),
      totalStoneWeight: _d(j['Total_Stone_Weight']),
      metal: _s(j['Metal']),
      metalRate: _d(j['Metal_Rate']),
      metalAmt: _d(j['MetalAmt']),
      otherMetal: _s(j['OtherMetal']),
      otherMetalRate: _d(j['OtherMetal_Rate']),
      extraMetalAmt: _d(j['ExtraMetalAmt']),
      labourType: _s(j['Labour_Type']),
      labourCost: _d(j['Labour_Cost']),
      jewelleryFor: _s(j['Jewellery_For']),
      appraisal: _s(j['Appraisal']),
      imgVideo1: _s(j['Img_Video_1']),
      totalColorStonePcs: _i(j['Total_Color_Stone_Pcs']),
      totalColorStoneWeight: _d(j['Total_Color_Stone_Weight']),
      totalEnomalWeight: _d(j['Total_Enomal_Weight']),
      cardDesignName: _s(j['Card_Design_Name']),
      lockType: _s(j['Lock_Type']),
      styleNo: _s(j['Style_No']),
      costRate: _d(j['Cost_Rate']),
    );
  }
}

class InvoiceReturnJewelleryDetailResponse {
  const InvoiceReturnJewelleryDetailResponse({
    required this.message,
    required this.error,
    required this.rows,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  final String message;
  final String error;
  final List<InvoiceReturnJewelleryDetailItem> rows;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  bool get isListSuccess =>
      isSuccess && error.trim().isEmpty && !isSessionExpire;

  factory InvoiceReturnJewelleryDetailResponse.fromJson(
      Map<String, dynamic> json) {
    final result = json['Result'];

    return InvoiceReturnJewelleryDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map(
            (e) => InvoiceReturnJewelleryDetailItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
          : const [],
      isSessionExpire: _b(json['IsSessionExpire']),
      isSuccess: _b(json['IsSuccess']),
      statusCode: _s(json['StatusCode']),
    );
  }
}
