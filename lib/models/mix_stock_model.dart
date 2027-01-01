double _toDouble(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _toInt(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();

class MixStockItem {
  final int packetId;
  final int packetSettingId;
  final String packetName;
  final int mShapeId;
  final int mColorId;
  final int mSizeId;
  final int mShadeId;
  final int mQualityId;
  final String shape;
  final String color;
  final String size;
  final String shade;
  final String quality;
  final double pcs;
  final double cts;
  final double originalPrice;
  final double originalAmount;
  final double runningPrice;
  final double runningAmount;
  final double salesAmount;
  final double salesPrice;
  final double closingAmount;
  final String createDate;
  final String createBy;
  final int status;
  final int sequenceNo;
  final String branch;
  final String modifyDate;
  final String modifyBy;
  final String remarks;
  final double memoPcs;
  final double memoCts;
  final double invoicePcs;
  final double invoiceCts;
  final double transferPcs;
  final double transferCts;
  final double transferToSinglePcs;
  final double transferToSingleCts;
  final String newArrivalDate;
  final double totalPcs;
  final double totalCts;
  final double totalAmt;
  final double totalPrice;
  final double packetCostRate;
  final double packetCostAmt;
  final int mixPacketConId;
  final String mixConName;
  final int mCutId;
  final String cut;
  final int mDiamondTypeId;
  final String diamondType;
  final int mLocationId;
  final int mCategoryId;
  final String location;
  final String category;
  final String image;
  final String video;
  final int mCvdhphtId;
  final String cvdhpht;
  final double minPrice;
  final double maxPrice;
  final double pendingCts;
  final double pendingPcs;
  final double pendingAmount;
  final double consignRate;
  final String stockType;
  final int categoryOrder;
  final double avgCts;
  final int departmentId;
  final String departmentName;
  final String barcode;
  final double totalAvgCts;
  final double saleOrderPcs;
  final double saleOrderCts;
  final double consignPcs;
  final double consignCts;

  const MixStockItem({
    required this.packetId,
    required this.packetSettingId,
    required this.packetName,
    required this.mShapeId,
    required this.mColorId,
    required this.mSizeId,
    required this.mShadeId,
    required this.mQualityId,
    required this.shape,
    required this.color,
    required this.size,
    required this.shade,
    required this.quality,
    required this.pcs,
    required this.cts,
    required this.originalPrice,
    required this.originalAmount,
    required this.runningPrice,
    required this.runningAmount,
    required this.salesAmount,
    required this.salesPrice,
    required this.closingAmount,
    required this.createDate,
    required this.createBy,
    required this.status,
    required this.sequenceNo,
    required this.branch,
    required this.modifyDate,
    required this.modifyBy,
    required this.remarks,
    required this.memoPcs,
    required this.memoCts,
    required this.invoicePcs,
    required this.invoiceCts,
    required this.transferPcs,
    required this.transferCts,
    required this.transferToSinglePcs,
    required this.transferToSingleCts,
    required this.newArrivalDate,
    required this.totalPcs,
    required this.totalCts,
    required this.totalAmt,
    required this.totalPrice,
    required this.packetCostRate,
    required this.packetCostAmt,
    required this.mixPacketConId,
    required this.mixConName,
    required this.mCutId,
    required this.cut,
    required this.mDiamondTypeId,
    required this.diamondType,
    required this.mLocationId,
    required this.mCategoryId,
    required this.location,
    required this.category,
    required this.image,
    required this.video,
    required this.mCvdhphtId,
    required this.cvdhpht,
    required this.minPrice,
    required this.maxPrice,
    required this.pendingCts,
    required this.pendingPcs,
    required this.pendingAmount,
    required this.consignRate,
    required this.stockType,
    required this.categoryOrder,
    required this.avgCts,
    required this.departmentId,
    required this.departmentName,
    required this.barcode,
    required this.totalAvgCts,
    required this.saleOrderPcs,
    required this.saleOrderCts,
    required this.consignPcs,
    required this.consignCts,
  });

  factory MixStockItem.fromJson(Map<String, dynamic> j) => MixStockItem(
        packetId: _toInt(j['Packet_Id']),
        packetSettingId: _toInt(j['Packet_Setting_Id']),
        packetName: _s(j['Packet_Name']),
        mShapeId: _toInt(j['M_Shape_ID']),
        mColorId: _toInt(j['M_Color_ID']),
        mSizeId: _toInt(j['M_Size_ID']),
        mShadeId: _toInt(j['M_Shade_ID']),
        mQualityId: _toInt(j['M_Quality_ID']),
        shape: _s(j['Shape']),
        color: _s(j['Color']),
        size: _s(j['Size']),
        shade: _s(j['Shade']),
        quality: _s(j['Quality']),
        pcs: _toDouble(j['Pcs']),
        cts: _toDouble(j['Cts']),
        originalPrice: _toDouble(j['Original_Price']),
        originalAmount: _toDouble(j['Original_Amount']),
        runningPrice: _toDouble(j['Running_Price']),
        runningAmount: _toDouble(j['Running_Amount']),
        salesAmount: _toDouble(j['Sales_Amount']),
        salesPrice: _toDouble(j['Sales_Price']),
        closingAmount: _toDouble(j['Closing_Amount']),
        createDate: _s(j['Create_Date']),
        createBy: _s(j['Create_By']),
        status: _toInt(j['Status']),
        sequenceNo: _toInt(j['Sequence_No']),
        branch: _s(j['Branch']),
        modifyDate: _s(j['Modify_Date']),
        modifyBy: _s(j['Modify_By']),
        remarks: _s(j['Remarks']),
        memoPcs: _toDouble(j['Memo_Pcs']),
        memoCts: _toDouble(j['Memo_Cts']),
        invoicePcs: _toDouble(j['Invoice_Pcs']),
        invoiceCts: _toDouble(j['Invoice_Cts']),
        transferPcs: _toDouble(j['Transfer_Pcs']),
        transferCts: _toDouble(j['Transfer_Cts']),
        transferToSinglePcs: _toDouble(j['TransferToSingle_Pcs']),
        transferToSingleCts: _toDouble(j['TransferToSingle_Cts']),
        newArrivalDate: _s(j['New_Arrival_Date']),
        totalPcs: _toDouble(j['Total_Pcs']),
        totalCts: _toDouble(j['Total_Cts']),
        totalAmt: _toDouble(j['Total_Amt']),
        totalPrice: _toDouble(j['Total_Price']),
        packetCostRate: _toDouble(j['PacketCostRate']),
        packetCostAmt: _toDouble(j['PacketCostAmt']),
        mixPacketConId: _toInt(j['Mix_Packet_Con_ID']),
        mixConName: _s(j['Mix_Con_Name']),
        mCutId: _toInt(j['M_Cut_ID']),
        cut: _s(j['Cut']),
        mDiamondTypeId: _toInt(j['M_Diamond_Type_ID']),
        diamondType: _s(j['Diamond_Type']),
        mLocationId: _toInt(j['M_Location_ID']),
        mCategoryId: _toInt(j['M_Category_ID']),
        location: _s(j['Location']),
        category: _s(j['Category']),
        image: _s(j['Image']),
        video: _s(j['Video']),
        mCvdhphtId: _toInt(j['M_CVDHPHT_ID']),
        cvdhpht: _s(j['CVDHPHT']),
        minPrice: _toDouble(j['Min_Price']),
        maxPrice: _toDouble(j['Max_Price']),
        pendingCts: _toDouble(j['Pending_Cts']),
        pendingPcs: _toDouble(j['Pending_Pcs']),
        pendingAmount: _toDouble(j['Pending_Amount']),
        consignRate: _toDouble(j['Consign_Rate']),
        stockType: _s(j['StockType']),
        categoryOrder: _toInt(j['Category_Order']),
        avgCts: _toDouble(j['AvgCts']),
        departmentId: _toInt(j['Department_ID']),
        departmentName: _s(j['Department_Name']),
        barcode: _s(j['Barcode']),
        totalAvgCts: _toDouble(j['TotalAvgCts']),
        saleOrderPcs: _toDouble(j['SaleOrder_Pcs']),
        saleOrderCts: _toDouble(j['SaleOrder_Cts']),
        consignPcs: _toDouble(j['Consign_Pcs']),
        consignCts: _toDouble(j['Consign_Cts']),
      );
}

class MixStockSummary {
  final int totalRows;

  const MixStockSummary({required this.totalRows});

  factory MixStockSummary.fromJson(Map<String, dynamic> j) =>
      MixStockSummary(totalRows: _toInt(j['TotalRows']));
}

class MixStockSearchResponse {
  final String message;
  final String error;
  final bool isSessionExpire;
  final bool hasResult;
  final List<MixStockItem> rows;
  final MixStockSummary? summary;

  const MixStockSearchResponse({
    required this.message,
    required this.error,
    required this.isSessionExpire,
    required this.hasResult,
    required this.rows,
    required this.summary,
  });

  bool get isValidSuccess => error.isEmpty && hasResult && !isSessionExpire;

  factory MixStockSearchResponse.fromJson(Map<String, dynamic> j) {
    final result = j['Result'];
    final map = result is Map ? Map<String, dynamic>.from(result) : null;
    final rawRows = map?['rows'];
    final rawSummary = map?['summary'];
    return MixStockSearchResponse(
      message: _s(j['Message']),
      error: _s(j['Error']),
      isSessionExpire: j['IsSessionExpire'] == true,
      hasResult: map != null,
      rows: rawRows is List
          ? rawRows
              .whereType<Map>()
              .map((e) => MixStockItem.fromJson(Map<String, dynamic>.from(e)))
              .toList()
          : [],
      summary: rawSummary is Map
          ? MixStockSummary.fromJson(Map<String, dynamic>.from(rawSummary))
          : null,
    );
  }
}
