
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

class MemoReturnOfficeMixDetailResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeMixDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const MemoReturnOfficeMixDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory MemoReturnOfficeMixDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeMixDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => MemoReturnOfficeMixDetailItem.fromJson(e))
          .toList(),
      isSessionExpire: json['IsSessionExpire'] == true,
      isSuccess: json['IsSuccess'] == true,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty && isSuccess;
}

class MemoReturnOfficeMixDetailItem {
  final int memoId;
  final int id;
  final String memoNo;
  final int partyId;
  final String partyName;
  final double convrate;
  final String packetName;
  final int packetId;
  final int pcs;
  final double cts;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String shade;
  final int shapeId;
  final int sizeId;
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
  final int? mCutId;
  final String cut;
  final int? mCategoryId;
  final String category;
  final int? mDiamondTypeId;
  final String diamondType;
  final int? mLocationId;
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

  const MemoReturnOfficeMixDetailItem({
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

  factory MemoReturnOfficeMixDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeMixDetailItem(
      memoId: _i(json['Memo_ID']),
      id: _i(json['ID']),
      memoNo: _s(json['Memo_No']),
      partyId: _i(json['Party_ID']),
      partyName: _s(json['Party_Name']),
      convrate: _d(json['Convrate']),
      packetName: _s(json['Packet_Name']),
      packetId: _i(json['Packet_Id']),
      pcs: _i(json['Pcs']),
      cts: _d(json['Cts']),
      shape: _s(json['Shape']),
      size: _s(json['Size']),
      color: _s(json['Color']),
      clarity: _s(json['Clarity']),
      shade: _s(json['Shade']),
      shapeId: _i(json['ShapeId']),
      sizeId: _i(json['SizeId']),
      colorId: _i(json['ColorId']),
      clarityId: _i(json['ClarityId']),
      shadeId: _i(json['ShadeId']),
      saleAmt: _d(json['SaleAmt']),
      saleRate: _d(json['SaleRate']),
      rate: _d(json['Rate']),
      amt: _d(json['Amt']),
      finalAmtInr: _d(json['Final_Amt_Inr']),
      finalAmt: _d(json['Final_Amt']),
      memoDate: _s(json['Memo_Date']),
      searchMemoDate: _s(json['Searchmemodate']),
      billTypeId: _i(json['BillType_Id']),
      itemDescription: _s(json['Item_Description']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      mCutId: json['M_Cut_ID'] == null ? null : _i(json['M_Cut_ID']),
      cut: _s(json['Cut']),
      mCategoryId: json['M_Category_ID'] == null
          ? null
          : _i(json['M_Category_ID']),
      category: _s(json['Category']),
      mDiamondTypeId: json['M_Diamond_Type_ID'] == null
          ? null
          : _i(json['M_Diamond_Type_ID']),
      diamondType: _s(json['Diamond_Type']),
      mLocationId: json['M_Location_ID'] == null
          ? null
          : _i(json['M_Location_ID']),
      location: _s(json['Location']),
      image: _s(json['Image']),
      video: _s(json['Video']),
      growthType: _s(json['Growth_Type']),
      entryDate: _s(json['Entry_Date']),
      updateDate: _s(json['Update_Date']),
      stockType: _s(json['StockType']),
      minRate: _d(json['Min_Rate']),
      maxRate: _d(json['Max_Rate']),
      minAmt: _d(json['Min_Amt']),
      maxAmt: _d(json['Max_Amt']),
      minPer: _d(json['Min_Per']),
      maxPer: _d(json['Max_Per']),
      voucherName: _s(json['Voucher_Name']),
      billType: _s(json['BillType']),
      currencyName: _s(json['Currency_Name']),
      convertBy: _d(json['Convert_By']),
      memoUsdRate: _d(json['Memo_USD_Rate']),
      billingCompanyName: _s(json['BillingCompanyName']),
      billingName: _s(json['BillingName']),
      billingAddress: _s(json['BillingAddress']),
      billingAddress2: _s(json['BillingAddress2']),
      billingCity: _s(json['BillingCity']),
      billingState: _s(json['BillingState']),
      billingCountry: _s(json['BillingCountry']),
      billingPincode: _s(json['BillingPincode']),
      billingTelephoneNo: _s(json['BillingTelephone_No']),
      billingEmailId: _s(json['BillingEmail_ID']),
      shippingCompanyName: _s(json['ShippingCompanyName']),
      shipingName: _s(json['ShipingName']),
      shippingAddress: _s(json['ShippingAddress']),
      shippingAddress2: _s(json['ShippingAddress2']),
      shippingCountry: _s(json['ShippingCountry']),
      shippingCity: _s(json['ShippingCity']),
      shippingState: _s(json['ShippingState']),
      shippingPincode: _s(json['ShippingPincode']),
      shippingTelephoneNo: _s(json['ShippingTelephone_No']),
      shippingEmailId: _s(json['ShippingEmail_ID']),
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      payBankLedger: _s(json['PayBank_Ledger']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      remark: _s(json['Remark']),
      packetCostAmt: _d(json['PacketCostAmt']),
      packetCostRate: _d(json['PacketCostRate']),
      entryTime: _s(json['Entry_Time']),
      updateTime: _s(json['Update_Time']),
      partyCountry: _s(json['Party_Country']),
      memoIssueNo: _s(json['Memo_Issue_No']),
      memoIssueDate: _s(json['Memo_Issue_Date']),
      returnStatus: _s(json['Return_Status']),
    );
  }
}
