double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnMixDetailItem {
  const MemoReturnMixDetailItem({
    required this.memoId,
    required this.id,
    required this.memoNo,
    required this.partyId,
    required this.partyName,
    required this.convrate,
    required this.packetName,
    required this.packetId,
    required this.pcs,
    required this.cts,
    required this.shape,
    required this.size,
    required this.color,
    required this.clarity,
    required this.shade,
    required this.shapeId,
    required this.sizeId,
    required this.colorId,
    required this.clarityId,
    required this.shadeId,
    required this.saleAmt,
    required this.saleRate,
    required this.rate,
    required this.amt,
    required this.finalAmtInr,
    required this.finalAmt,
    required this.memoDate,
    required this.searchMemoDate,
    required this.billTypeId,
    required this.itemDescription,
    required this.entryBy,
    required this.updateBy,
    required this.mCutId,
    required this.cut,
    required this.mCategoryId,
    required this.category,
    required this.mDiamondTypeId,
    required this.diamondType,
    required this.mLocationId,
    required this.location,
    required this.image,
    required this.video,
    required this.growthType,
    required this.entryDate,
    required this.updateDate,
    required this.stockType,
    required this.minRate,
    required this.maxRate,
    required this.minAmt,
    required this.maxAmt,
    required this.minPer,
    required this.maxPer,
    required this.voucherName,
    required this.billType,
    required this.currencyName,
    required this.convertBy,
    required this.memoUsdRate,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.billingAddress2,
    required this.billingCity,
    required this.billingState,
    required this.billingCountry,
    required this.billingPincode,
    required this.billingTelephoneNo,
    required this.billingEmailId,
    required this.shippingCompanyName,
    required this.shipingName,
    required this.shippingAddress,
    required this.shippingAddress2,
    required this.shippingCountry,
    required this.shippingCity,
    required this.shippingState,
    required this.shippingPincode,
    required this.shippingTelephoneNo,
    required this.shippingEmailId,
    required this.preCarriage,
    required this.placeOfReceipt,
    required this.payBankLedger,
    required this.vesselType,
    required this.vesselNo,
    required this.portOfLoading,
    required this.portDischarge,
    required this.finalDestination,
    required this.remark,
    required this.packetCostAmt,
    required this.packetCostRate,
    required this.entryTime,
    required this.updateTime,
    required this.partyCountry,
    required this.memoIssueNo,
    required this.memoIssueDate,
    required this.returnStatus,
  });

  final int memoId;
  final int id;
  final String memoNo;
  final int partyId;
  final String partyName;
  final double convrate;
  final String packetName;
  final int packetId;
  final double pcs;
  final double cts;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String shade;
  final int shapeId;
  final String sizeId;
  final int colorId;
  final int clarityId;
  final int shadeId;
  final double saleAmt;
  final double saleRate;
  final double rate;
  final double amt;
  final double finalAmtInr;
  final double finalAmt;
  final String memoDate;
  final String searchMemoDate;
  final int billTypeId;
  final String itemDescription;
  final String entryBy;
  final String updateBy;
  final String mCutId;
  final String cut;
  final String mCategoryId;
  final String category;
  final String mDiamondTypeId;
  final String diamondType;
  final String mLocationId;
  final String location;
  final String image;
  final String video;
  final String growthType;
  final String entryDate;
  final String updateDate;
  final String stockType;
  final double minRate;
  final double maxRate;
  final double minAmt;
  final double maxAmt;
  final double minPer;
  final double maxPer;
  final String voucherName;
  final String billType;
  final String currencyName;
  final double convertBy;
  final double memoUsdRate;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String billingAddress2;
  final String billingCity;
  final String billingState;
  final String billingCountry;
  final String billingPincode;
  final String billingTelephoneNo;
  final String billingEmailId;
  final String shippingCompanyName;
  final String shipingName;
  final String shippingAddress;
  final String shippingAddress2;
  final String shippingCountry;
  final String shippingCity;
  final String shippingState;
  final String shippingPincode;
  final String shippingTelephoneNo;
  final String shippingEmailId;
  final String preCarriage;
  final String placeOfReceipt;
  final String payBankLedger;
  final String vesselType;
  final String vesselNo;
  final String portOfLoading;
  final String portDischarge;
  final String finalDestination;
  final String remark;
  final double packetCostAmt;
  final double packetCostRate;
  final String entryTime;
  final String updateTime;
  final String partyCountry;
  final String memoIssueNo;
  final String memoIssueDate;
  final String returnStatus;

  factory MemoReturnMixDetailItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnMixDetailItem(
      memoId: _i(j['Memo_ID']),
      id: _i(j['ID']),
      memoNo: _s(j['Memo_No']),
      partyId: _i(j['Party_ID']),
      partyName: _s(j['Party_Name']),
      convrate: _d(j['Convrate']),
      packetName: _s(j['Packet_Name']),
      packetId: _i(j['Packet_Id']),
      pcs: _d(j['Pcs']),
      cts: _d(j['Cts']),
      shape: _s(j['Shape']),
      size: _s(j['Size']),
      color: _s(j['Color']),
      clarity: _s(j['Clarity']),
      shade: _s(j['Shade']),
      shapeId: _i(j['ShapeId']),
      sizeId: _s(j['SizeId']),
      colorId: _i(j['ColorId']),
      clarityId: _i(j['ClarityId']),
      shadeId: _i(j['ShadeId']),
      saleAmt: _d(j['SaleAmt']),
      saleRate: _d(j['SaleRate']),
      rate: _d(j['Rate']),
      amt: _d(j['Amt']),
      finalAmtInr: _d(j['Final_Amt_Inr']),
      finalAmt: _d(j['Final_Amt']),
      memoDate: _s(j['Memo_Date']),
      searchMemoDate: _s(j['Searchmemodate']),
      billTypeId: _i(j['BillType_Id']),
      itemDescription: _s(j['Item_Description']),
      entryBy: _s(j['Entry_By']),
      updateBy: _s(j['Update_By']),
      mCutId: _s(j['M_Cut_ID']),
      cut: _s(j['Cut']),
      mCategoryId: _s(j['M_Category_ID']),
      category: _s(j['Category']),
      mDiamondTypeId: _s(j['M_Diamond_Type_ID']),
      diamondType: _s(j['Diamond_Type']),
      mLocationId: _s(j['M_Location_ID']),
      location: _s(j['Location']),
      image: _s(j['Image']),
      video: _s(j['Video']),
      growthType: _s(j['Growth_Type']),
      entryDate: _s(j['Entry_Date']),
      updateDate: _s(j['Update_Date']),
      stockType: _s(j['StockType']),
      minRate: _d(j['Min_Rate']),
      maxRate: _d(j['Max_Rate']),
      minAmt: _d(j['Min_Amt']),
      maxAmt: _d(j['Max_Amt']),
      minPer: _d(j['Min_Per']),
      maxPer: _d(j['Max_Per']),
      voucherName: _s(j['Voucher_Name']),
      billType: _s(j['BillType']),
      currencyName: _s(j['Currency_Name']),
      convertBy: _d(j['Convert_By']),
      memoUsdRate: _d(j['Memo_USD_Rate']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      billingAddress2: _s(j['BillingAddress2']),
      billingCity: _s(j['BillingCity']),
      billingState: _s(j['BillingState']),
      billingCountry: _s(j['BillingCountry']),
      billingPincode: _s(j['BillingPincode']),
      billingTelephoneNo: _s(j['BillingTelephone_No']),
      billingEmailId: _s(j['BillingEmail_ID']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shipingName: _s(j['ShipingName']),
      shippingAddress: _s(j['ShippingAddress']),
      shippingAddress2: _s(j['ShippingAddress2']),
      shippingCountry: _s(j['ShippingCountry']),
      shippingCity: _s(j['ShippingCity']),
      shippingState: _s(j['ShippingState']),
      shippingPincode: _s(j['ShippingPincode']),
      shippingTelephoneNo: _s(j['ShippingTelephone_No']),
      shippingEmailId: _s(j['ShippingEmail_ID']),
      preCarriage: _s(j['Pre_Carriage']),
      placeOfReceipt: _s(j['Place_Of_Receipt']),
      payBankLedger: _s(j['PayBank_Ledger']),
      vesselType: _s(j['Vessel_type']),
      vesselNo: _s(j['Vessel_No']),
      portOfLoading: _s(j['Port_Of_Loading']),
      portDischarge: _s(j['Port_Discharge']),
      finalDestination: _s(j['Final_Destination']),
      remark: _s(j['Remark']),
      packetCostAmt: _d(j['PacketCostAmt']),
      packetCostRate: _d(j['PacketCostRate']),
      entryTime: _s(j['Entry_Time']),
      updateTime: _s(j['Update_Time']),
      partyCountry: _s(j['Party_Country']),
      memoIssueNo: _s(j['Memo_Issue_No']),
      memoIssueDate: _s(j['Memo_Issue_Date']),
      returnStatus: _s(j['Return_Status']),
    );
  }
}

class MemoReturnMixDetailResponse {
  const MemoReturnMixDetailResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnMixDetailItem> rows;

  bool get isDetailSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnMixDetailResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnMixDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => MemoReturnMixDetailItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList()
          : const [],
    );
  }
}