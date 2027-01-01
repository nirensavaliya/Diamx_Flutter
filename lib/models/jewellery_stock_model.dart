import 'package:flutter/material.dart';

double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();

class JewelleryStockItem {
  final int stockId;
  final String jewelleryNo;
  final String jewelleryName;
  final String stockStatus;
  final String jewellerySize;
  final int pcs;
  final String styleNo;
  final String productType;
  final String category;
  final String type;
  final String subType;
  final String lab;
  final String vendor;
  final String brand;
  final String jewelleryFor;
  final String location;
  final String vendorStock;
  final String labReportNo;
  final String labLink;
  final String jewelleryCertificateFileUrl;
  final String shape;
  final String color;
  final String clarity;
  final String growthType;
  final double totalMetalGrossWeight;
  final double totalMetalWeight;
  final double totalExtraMetalWeight;
  final double totalStoneWeight;
  final double costRate;
  final double settingRate;
  final String metal;
  final String otherMetal;
  final int stonePcs;
  final double stoneCost;
  final double metalAmt;
  final double extraMetalAmt;
  final double metalRate;
  final double otherMetalRate;
  final String diamondType;
  final String diamondPosition;
  final String diamondLab;
  final String diamondCertificateUrl;
  final String diamondSize;
  final double diamondAmt;
  final double diamondRate;
  final double metalPrice;
  final double metalCostAmt;
  final double metalCostRate;
  final double otherMetalPrice;
  final double labourCost;
  final double finalCost;
  final String imgVideoUrl;
  final String imgVideoUrl2;

  const JewelleryStockItem({
    required this.stockId,
    required this.jewelleryNo,
    required this.jewelleryName,
    required this.stockStatus,
    required this.jewellerySize,
    required this.pcs,
    required this.styleNo,
    required this.productType,
    required this.category,
    required this.type,
    required this.subType,
    required this.lab,
    required this.vendor,
    required this.brand,
    required this.jewelleryFor,
    required this.location,
    required this.vendorStock,
    required this.labReportNo,
    required this.labLink,
    required this.jewelleryCertificateFileUrl,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.growthType,
    required this.totalMetalGrossWeight,
    required this.totalMetalWeight,
    required this.totalExtraMetalWeight,
    required this.totalStoneWeight,
    required this.costRate,
    required this.settingRate,
    required this.metal,
    required this.otherMetal,
    required this.stonePcs,
    required this.stoneCost,
    required this.metalAmt,
    required this.extraMetalAmt,
    required this.metalRate,
    required this.otherMetalRate,
    required this.diamondType,
    required this.diamondPosition,
    required this.diamondLab,
    required this.diamondCertificateUrl,
    required this.diamondSize,
    required this.diamondAmt,
    required this.diamondRate,
    required this.metalPrice,
    required this.metalCostAmt,
    required this.metalCostRate,
    required this.otherMetalPrice,
    required this.labourCost,
    required this.finalCost,
    required this.imgVideoUrl,
    required this.imgVideoUrl2,
  });

  factory JewelleryStockItem.fromJson(Map<String, dynamic> j) =>
      JewelleryStockItem(
        stockId: _toInt(j['Stock_ID']),
        jewelleryNo: _s(j['Jewellery_No']),
        jewelleryName: _s(j['Jewellery_Name']),
        stockStatus: _s(j['StockStatus']),
        jewellerySize: _s(j['Jewellery_Size']),
        pcs: _toInt(j['Pcs']),
        styleNo: _s(j['Style_No']),
        productType: _s(j['Product_Type']),
        category: _s(j['Category']),
        type: _s(j['Type']),
        subType: _s(j['Sub_Type']),
        lab: _s(j['Lab']),
        vendor: _s(j['Vendor']),
        brand: _s(j['Brand']),
        jewelleryFor: _s(j['Jewellery_For']),
        location: _s(j['Location']),
        vendorStock: _s(j['VendorStock']),
        labReportNo: _s(j['Lab_Report_No']),
        labLink: _s(j['LabLink']),
        jewelleryCertificateFileUrl: _s(j['Jewellery_Certificate_File_Url']),
        shape: _s(j['Shape']),
        color: _s(j['Color']),
        clarity: _s(j['Clarity']),
        growthType: _s(j['GrowthType']),
        totalMetalGrossWeight: _toDouble(j['Total_Metal_Gross_Weight']),
        totalMetalWeight: _toDouble(j['Total_Metal_Weight']),
        totalExtraMetalWeight: _toDouble(j['Total_Extra_Metal_Weight']),
        totalStoneWeight: _toDouble(j['Total_Stone_Weight']),
        costRate: _toDouble(j['Cost_Rate']),
        settingRate: _toDouble(j['Setting_Rate']),
        metal: _s(j['Metal']),
        otherMetal: _s(j['OtherMetal']),
        stonePcs: _toInt(j['Stone_Pcs']),
        stoneCost: _toDouble(j['Stone_Cost']),
        metalAmt: _toDouble(j['MetalAmt']),
        extraMetalAmt: _toDouble(j['ExtraMetalAmt']),
        metalRate: _toDouble(j['Metal_Rate']),
        otherMetalRate: _toDouble(j['OtherMetal_Rate']),
        diamondType: _s(j['Diamond_Type']),
        diamondPosition: _s(j['Diamond_Position']),
        diamondLab: _s(j['Diamond_Lab']),
        diamondCertificateUrl: _s(j['Diamond_Certificate_URL']),
        diamondSize: _s(j['Diamond_Size']),
        diamondAmt: _toDouble(j['Diamond_Amt']),
        diamondRate: _toDouble(j['Diamond_Rate']),
        metalPrice: _toDouble(j['MetalPrice']),
        metalCostAmt: _toDouble(j['MetalCostAmt']),
        metalCostRate: _toDouble(j['MetalCost_Rate']),
        otherMetalPrice: _toDouble(j['OtherMetalPrice']),
        labourCost: _toDouble(j['Labour_Cost']),
        finalCost: _toDouble(j['Final_Cost']),
        imgVideoUrl: _s(j['Img_Video_Url']),
        imgVideoUrl2: _s(j['Img_Video_Url_2']),
      );

  bool get hasImage => imgVideoUrl.isNotEmpty;
  bool get hasVideo => imgVideoUrl2.isNotEmpty;
}

class JewelleryStockSummary {
  final int pieces;
  final double metalWeight;
  final double stoneWeight;
  final double totalPrice;

  const JewelleryStockSummary({
    required this.pieces,
    required this.metalWeight,
    required this.stoneWeight,
    required this.totalPrice,
  });

  factory JewelleryStockSummary.from(List<JewelleryStockItem> items) {
    return JewelleryStockSummary(
      pieces: items.length,
      metalWeight: items.fold(0.0, (s, e) => s + e.totalMetalWeight),
      stoneWeight: items.fold(0.0, (s, e) => s + e.totalStoneWeight),
      totalPrice: items.fold(0.0, (s, e) => s + e.finalCost),
    );
  }
}

class JewelleryStockSearchResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResult;
  final List<JewelleryStockItem> rows;

  const JewelleryStockSearchResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResult,
    required this.rows,
  });

  bool get isValidSuccess => error.isEmpty && hasResult && !isSessionExpire;

  factory JewelleryStockSearchResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    final map = result is Map ? Map<String, dynamic>.from(result) : null;
    final rawRows = map?['rows'];
    return JewelleryStockSearchResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResult: map != null,
      rows: rawRows is List
          ? rawRows
              .whereType<Map>()
              .map((e) => JewelleryStockItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [],
    );
  }
}

class JewelleryStockDetail {
  final int stockId;
  final String jewelleryNo;
  final String jewelleryName;
  final String styleNo;
  final String stockStatus;
  final String jewellerySize;
  final String productType;
  final String category;
  final String type;
  final String subType;
  final String lab;
  final String vendor;
  final String brand;
  final String jewelleryFor;
  final String vendorStock;
  final String labReportNo;
  final String appraisal;
  final String reference;
  final double totalMetalWeight;
  final double totalExtraMetalWeight;
  final double totalStoneWeight;
  final double costRate;
  final double saleRate;
  final double settingRate;
  final double priceRate;
  final double price2Rate;
  final double price3Rate;
  final String remark;
  final int metalId;
  final String metalPurityColor;
  final String metalPurity;
  final String metalColor;
  final String location;
  final double grossWeight;

  const JewelleryStockDetail({
    required this.stockId,
    required this.jewelleryNo,
    required this.jewelleryName,
    required this.styleNo,
    required this.stockStatus,
    required this.jewellerySize,
    required this.productType,
    required this.category,
    required this.type,
    required this.subType,
    required this.lab,
    required this.vendor,
    required this.brand,
    required this.jewelleryFor,
    required this.vendorStock,
    required this.labReportNo,
    required this.appraisal,
    required this.reference,
    required this.totalMetalWeight,
    required this.totalExtraMetalWeight,
    required this.totalStoneWeight,
    required this.costRate,
    required this.saleRate,
    required this.settingRate,
    required this.priceRate,
    required this.price2Rate,
    required this.price3Rate,
    required this.remark,
    required this.metalId,
    required this.metalPurityColor,
    required this.metalPurity,
    required this.metalColor,
    required this.location,
    required this.grossWeight,
  });

  factory JewelleryStockDetail.fromJson(Map<String, dynamic> j) =>
      JewelleryStockDetail(
        stockId: _toInt(j['Stock_ID']),
        jewelleryNo: _s(j['Jewellery_No']),
        jewelleryName: _s(j['Jewellery_Name']),
        styleNo: _s(j['Style_No']),
        stockStatus: _s(j['StockStatus']),
        jewellerySize: _s(j['Jewellery_Size']),
        productType: _s(j['Product_Type']),
        category: _s(j['Category']),
        type: _s(j['Type']),
        subType: _s(j['Sub_Type']),
        lab: _s(j['Lab']),
        vendor: _s(j['Vendor']),
        brand: _s(j['Brand']),
        jewelleryFor: _s(j['Jewellery_For']),
        vendorStock: _s(j['VendorStock']),
        labReportNo: _s(j['Lab_Report_No']),
        appraisal: _s(j['Appraisal']),
        reference: _s(j['Reference']),
        totalMetalWeight: _toDouble(j['Total_Metal_Weight']),
        totalExtraMetalWeight: _toDouble(j['Total_Extra_Metal_Weight']),
        totalStoneWeight: _toDouble(j['Total_Stone_Weight']),
        costRate: _toDouble(j['Cost_Rate']),
        saleRate: _toDouble(j['Sale_Rate']),
        settingRate: _toDouble(j['Setting_Rate']),
        priceRate: _toDouble(j['Price_Rate']),
        price2Rate: _toDouble(j['Price2_Rate']),
        price3Rate: _toDouble(j['Price3_Rate']),
        remark: _s(j['Remark']),
        metalId: _toInt(j['Metal_ID']),
        metalPurityColor: _s(j['Metal_PurityColor']),
        metalPurity: _s(j['Metal_Purity']),
        metalColor: _s(j['Metal_Color']),
        location: _s(j['Location']),
        grossWeight: _toDouble(j['GrossWeight']),
      );
}

class JewelleryDiamondDetail {
  final int diamondStockId;
  final int stockId;
  final String diamondType;
  final String diamondPosition;
  final int shapeId;
  final String shape;
  final int colorId;
  final String color;
  final int clarityId;
  final String clarity;
  final int settingId;
  final int labId;
  final String lab;
  final String labReportNo;
  final double weight;
  final String pcsMeasurement;
  final int pcs;
  final double rate;
  final double amount;
  final String settingCharges;
  final double settingChargesAmt;
  final double costRate;
  final double costAmt;
  final String certificateFileUrl;
  final String remark;

  const JewelleryDiamondDetail({
    required this.diamondStockId,
    required this.stockId,
    required this.diamondType,
    required this.diamondPosition,
    required this.shapeId,
    required this.shape,
    required this.colorId,
    required this.color,
    required this.clarityId,
    required this.clarity,
    required this.settingId,
    required this.labId,
    required this.lab,
    required this.labReportNo,
    required this.weight,
    required this.pcsMeasurement,
    required this.pcs,
    required this.rate,
    required this.amount,
    required this.settingCharges,
    required this.settingChargesAmt,
    required this.costRate,
    required this.costAmt,
    required this.certificateFileUrl,
    required this.remark,
  });

  factory JewelleryDiamondDetail.fromJson(Map<String, dynamic> j) =>
      JewelleryDiamondDetail(
        diamondStockId: _toInt(j['Diamond_Stock_ID']),
        stockId: _toInt(j['Stock_ID']),
        diamondType: _s(j['Diamond_Type']),
        diamondPosition: _s(j['Diamond_Position']),
        shapeId: _toInt(j['Shape_ID']),
        shape: _s(j['Shape']),
        colorId: _toInt(j['Color_ID']),
        color: _s(j['Color']),
        clarityId: _toInt(j['Clarity_ID']),
        clarity: _s(j['Clarity']),
        settingId: _toInt(j['Setting_ID']),
        labId: _toInt(j['Lab_ID']),
        lab: _s(j['Lab']),
        labReportNo: _s(j['Lab_Report_No']),
        weight: _toDouble(j['Weight']),
        pcsMeasurement: _s(j['Pcs_Measurement']),
        pcs: _toInt(j['Pcs']),
        rate: _toDouble(j['Rate']),
        amount: _toDouble(j['Amount']),
        settingCharges: _s(j['Setting_Charges']),
        settingChargesAmt: _toDouble(j['Setting_Charges_Amt']),
        costRate: _toDouble(j['Cost_Rate']),
        costAmt: _toDouble(j['Cost_Amt']),
        certificateFileUrl: _s(j['Certificate_File_Url']),
        remark: _s(j['Remark']),
      );
}

class JewelleryStockDetailResult {
  final JewelleryStockDetail jewelleryDetail;
  final List<JewelleryDiamondDetail> diamondDetail;
  final List<dynamic> imagesAndVideos;
  final List<dynamic> descriptions;

  const JewelleryStockDetailResult({
    required this.jewelleryDetail,
    required this.diamondDetail,
    required this.imagesAndVideos,
    required this.descriptions,
  });
}

class JewelleryStockDetailResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool isSuccess;
  final JewelleryStockDetailResult? result;

  const JewelleryStockDetailResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.result,
  });

  bool get isValidSuccess =>
      error.isEmpty && isSuccess && !isSessionExpire && result != null;

  factory JewelleryStockDetailResponse.fromJson(Map<String, dynamic> j) {
    final raw = j['Result'];
    JewelleryStockDetailResult? parsed;
    if (raw is Map) {
      final map = Map<String, dynamic>.from(raw);
      final jewellery = map['JewelleryDetail'];
      if (jewellery is Map) {
        final diamonds = map['DiamondDetail'];
        parsed = JewelleryStockDetailResult(
          jewelleryDetail: JewelleryStockDetail.fromJson(
            Map<String, dynamic>.from(jewellery),
          ),
          diamondDetail: diamonds is List
              ? diamonds
                  .whereType<Map>()
                  .map(
                    (e) => JewelleryDiamondDetail.fromJson(
                      Map<String, dynamic>.from(e),
                    ),
                  )
                  .toList()
              : const [],
          imagesAndVideos: map['ImagesAndVideos'] is List
              ? List<dynamic>.from(map['ImagesAndVideos'] as List)
              : const [],
          descriptions: map['Descriptions'] is List
              ? List<dynamic>.from(map['Descriptions'] as List)
              : const [],
        );
      }
    }

    return JewelleryStockDetailResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      isSuccess: j['IsSuccess'] == true,
      result: parsed,
    );
  }
}

Color jewelleryStockStatusColor(String raw) {
  final up = raw.toUpperCase();
  if (up.contains('AVAILABLE')) return const Color(0xFF269B5B);
  if (up.contains('MEMO')) return const Color(0xFFEF9B32);
  if (up.contains('HOLD')) return const Color(0xFF9652D4);
  if (up.contains('SOLD')) return const Color(0xFFD64545);
  return const Color(0xFF1F6FEB);
}
