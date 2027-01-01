
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _d(dynamic value) =>
    double.tryParse(value?.toString() ?? '') ?? 0.0;

class InvoiceReturnOfficeJewelleryDetailResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeJewelleryDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const InvoiceReturnOfficeJewelleryDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory InvoiceReturnOfficeJewelleryDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeJewelleryDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>? ?? [])
          .map((e) => InvoiceReturnOfficeJewelleryDetailItem.fromJson(
        e as Map<String, dynamic>,
      ))
          .toList(),
      isSessionExpire: json['IsSessionExpire'] ?? false,
      isSuccess: json['IsSuccess'] ?? false,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeJewelleryDetailItem {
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

  const InvoiceReturnOfficeJewelleryDetailItem({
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

  factory InvoiceReturnOfficeJewelleryDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeJewelleryDetailItem(
      saleReturnInvoiceId: _i(json['Sale_Return_Invoice_ID']),
      saleReturnDetailId: _i(json['Sale_Return_Detail_ID']),
      saleReturnInvoiceNo: _s(json['Sale_Return_Invoice_No']),
      saleAmt: _d(json['Sale_Amt']),
      stockId: _i(json['Stock_ID']),
      jewelleryNo: _s(json['Jewellery_No']),
      stockStatus: _s(json['StockStatus']),
      jewelleryName: _s(json['Jewellery_Name']),
      type: _s(json['Type']),
      subType: _s(json['Sub_Type']),
      lab: _s(json['Lab']),
      labReportNo: _s(json['Lab_Report_No']),
      vendor: _s(json['Vendor']),
      location: _s(json['Location']),
      metalWeight: _d(json['Metal_Weight']),
      totalMetalGrossWeight: _d(json['Total_Metal_Gross_Weight']),
      extraMetalWeight: _d(json['Extra_Metal_Weight']),
      stoneWeight: _d(json['Stone_Weight']),
      originalAmt: _d(json['Original_Amt']),
      finalAmt: _d(json['Final_Amt']),
      stonePcs: _i(json['Stone_Pcs']),
      remark: _s(json['Remark']),
      mfgCode: _s(json['Mfg_Code']),
      jewellerySize: _s(json['Jewellery_Size']),
      pairStockNo: _s(json['PairStock_No']),
      diamondCertificate: _s(json['Diamond_Certificate']),
      diamondLab: _s(json['Diamond_Lab']),
      diamondShape: _s(json['Diamond_Shape']),
      diamondColor: _s(json['Diamond_Color']),
      diamondClarity: _s(json['Diamond_Clarity']),
      diamondType: _s(json['Diamond_Type']),
      diamondPosition: _s(json['Diamond_Position']),
      diamondSize: _s(json['Diamond_Size']),
      diamondGrowthType: _s(json['Diamond_GrowthType']),
      diamondStoneCost: _d(json['Diamond_Stone_Cost']),
      diamondRemark: _s(json['Diamond_Remark']),
      diamondRate: _d(json['Diamond_Rate']),
      stonePointerSize: _d(json['StonePointer_Size']),
      totalStoneWeight: _d(json['Total_Stone_Weight']),
      metal: _s(json['Metal']),
      metalRate: _d(json['Metal_Rate']),
      metalAmt: _d(json['MetalAmt']),
      otherMetal: _s(json['OtherMetal']),
      otherMetalRate: _d(json['OtherMetal_Rate']),
      extraMetalAmt: _d(json['ExtraMetalAmt']),
      labourType: _s(json['Labour_Type']),
      labourCost: _d(json['Labour_Cost']),
      jewelleryFor: _s(json['Jewellery_For']),
      appraisal: _s(json['Appraisal']),
      imgVideo1: _s(json['Img_Video_1']),
      totalColorStonePcs: _i(json['Total_Color_Stone_Pcs']),
      totalColorStoneWeight: _d(json['Total_Color_Stone_Weight']),
      totalEnomalWeight: _d(json['Total_Enomal_Weight']),
      cardDesignName: _s(json['Card_Design_Name']),
      lockType: _s(json['Lock_Type']),
      styleNo: _s(json['Style_No']),
      costRate: _d(json['Cost_Rate']),
    );
  }
}
