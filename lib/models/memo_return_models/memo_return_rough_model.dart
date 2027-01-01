double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnRoughItem {
  const MemoReturnRoughItem({
    required this.memoReturnId,
    required this.memoReturnNo,
    required this.memoReturnDate,
    required this.branchName,
    required this.partyName,
    required this.totalStone,
    required this.returnPcs,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.returnCts,
    required this.returnPricePerCts,
    required this.returnAmt,
    required this.grossAmt,
    required this.netAmt,
    required this.entryBy,
    required this.updateBy,
    required this.remark,
    required this.mailName,
    required this.shipingName,
    required this.countryName,
    required this.cityName,
    required this.stateName,
    required this.shipPartyCountry,
    required this.shipCityName,
    required this.shipStateName,
    required this.mailPinCode,
    required this.shipPincode,
    required this.mailTelephoneNo,
    required this.shipTelephoneNo,
    required this.mailEmailId,
    required this.shipEmailId,
    required this.trackingNo,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
    required this.payBankLedger,
    required this.preCarriage,
    required this.placeOfReceipt,
    required this.preInsuredBy,
    required this.saleType,
    required this.vesselType,
    required this.vesselNo,
    required this.portOfLoading,
    required this.portDischarge,
    required this.finalDestination,
    required this.shippingBillno,
    required this.boxWeight,
    required this.netWeight,
    required this.deliverAssignBy,
    required this.deliverBy,
    required this.deliverDate,
    required this.deliveredDate,
    required this.deliveredStatus,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

  final int memoReturnId;
  final String memoReturnNo;
  final String memoReturnDate;
  final String branchName;
  final String partyName;
  final int totalStone;
  final int returnPcs;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double grossAmt;
  final double netAmt;
  final String entryBy;
  final String updateBy;
  final String remark;
  final String mailName;
  final String shipingName;
  final String countryName;
  final String cityName;
  final String stateName;
  final String shipPartyCountry;
  final String shipCityName;
  final String shipStateName;
  final String mailPinCode;
  final String shipPincode;
  final String mailTelephoneNo;
  final String shipTelephoneNo;
  final String mailEmailId;
  final String shipEmailId;
  final String trackingNo;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;
  final String payBankLedger;
  final String preCarriage;
  final String placeOfReceipt;
  final String preInsuredBy;
  final String saleType;
  final String vesselType;
  final String vesselNo;
  final String portOfLoading;
  final String portDischarge;
  final String finalDestination;
  final String shippingBillno;
  final double boxWeight;
  final double netWeight;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  factory MemoReturnRoughItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnRoughItem(
      memoReturnId: _i(j['Memo_Return_ID']),
      memoReturnNo: _s(j['Memo_Return_No']),
      memoReturnDate: _s(j['Memo_Return_Date']),
      branchName: _s(j['Branch_Name']),
      partyName: _s(j['Party_Name']),
      totalStone: _i(j['Total_Stone']),
      returnPcs: _i(j['Return_Pcs']),
      totalCarat: _d(j['Total_Carat']),
      pricePerCts: _d(j['Price_Per_Cts']),
      totalAmt: _d(j['Total_Amt']),
      returnCts: _d(j['Return_Cts']),
      returnPricePerCts: _d(j['Return_Price_Per_Cts']),
      returnAmt: _d(j['Return_Amt']),
      grossAmt: _d(j['Gross_Amt']),
      netAmt: _d(j['Net_Amt']),
      entryBy: _s(j['Entry_By']),
      updateBy: _s(j['Update_By']),
      remark: _s(j['Remark']),
      mailName: _s(j['Mail_Name']),
      shipingName: _s(j['ShipingName']),
      countryName: _s(j['Country_Name']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      shipPartyCountry: _s(j['Ship_Party_Country']),
      shipCityName: _s(j['Ship_City_Name']),
      shipStateName: _s(j['Ship_State_Name']),
      mailPinCode: _s(j['Mail_PinCode']),
      shipPincode: _s(j['ShipPincode']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),
      mailEmailId: _s(j['Mail_Email_Id']),
      shipEmailId: _s(j['ShipEmail_Id']),
      trackingNo: _s(j['TrackingNo']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingAddress: _s(j['ShippingAddress']),
      payBankLedger: _s(j['PayBank_Ledger']),
      preCarriage: _s(j['Pre_Carriage']),
      placeOfReceipt: _s(j['Place_Of_Receipt']),
      preInsuredBy: _s(j['PreInsuredBy']),
      saleType: _s(j['SaleType']),
      vesselType: _s(j['Vessel_type']),
      vesselNo: _s(j['Vessel_No']),
      portOfLoading: _s(j['Port_Of_Loading']),
      portDischarge: _s(j['Port_Discharge']),
      finalDestination: _s(j['Final_Destination']),
      shippingBillno: _s(j['Shipping_Billno']),
      boxWeight: _d(j['BoxWeight']),
      netWeight: _d(j['NetWeight']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverBy: _s(j['Deliver_By']),
      deliverDate: _s(j['Deliver_Date']),
      deliveredDate: _s(j['Delivered_Date']),
      deliveredStatus: _s(j['Delivered_Status']),
      receivePartyName: _s(j['Receive_Party_Name']),
      receivePartyMobileNo: _s(j['Receive_Party_MobileNo']),
      receiveDate: _s(j['Receive_Date']),
    );
  }

  bool get isDelivered =>
      deliveredStatus.trim().toUpperCase().contains('DELIVERED');

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}

class MemoReturnRoughResponse {
  const MemoReturnRoughResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnRoughItem> rows;

  bool get isListSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnRoughResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnRoughResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          MemoReturnRoughItem.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : const [],
    );
  }
}