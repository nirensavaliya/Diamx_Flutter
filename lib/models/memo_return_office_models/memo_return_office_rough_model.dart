
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

class MemoReturnOfficeRoughResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeRoughItem> result;

  const MemoReturnOfficeRoughResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory MemoReturnOfficeRoughResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeRoughResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => MemoReturnOfficeRoughItem.fromJson(e))
          .toList(),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class MemoReturnOfficeRoughItem {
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
  final String shippingBillNo;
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

  const MemoReturnOfficeRoughItem({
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
    required this.shippingBillNo,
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

  factory MemoReturnOfficeRoughItem.fromJson(Map<String, dynamic> json) {
    return MemoReturnOfficeRoughItem(
      memoReturnId: _i(json['Memo_Return_ID']),
      memoReturnNo: _s(json['Memo_Return_No']),
      memoReturnDate: _s(json['Memo_Return_Date']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      totalStone: _i(json['Total_Stone']),
      returnPcs: _i(json['Return_Pcs']),
      totalCarat: _d(json['Total_Carat']),
      pricePerCts: _d(json['Price_Per_Cts']),
      totalAmt: _d(json['Total_Amt']),
      returnCts: _d(json['Return_Cts']),
      returnPricePerCts: _d(json['Return_Price_Per_Cts']),
      returnAmt: _d(json['Return_Amt']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      remark: _s(json['Remark']),
      mailName: _s(json['Mail_Name']),
      shipingName: _s(json['ShipingName']),
      countryName: _s(json['Country_Name']),
      cityName: _s(json['City_Name']),
      stateName: _s(json['State_Name']),
      shipPartyCountry: _s(json['Ship_Party_Country']),
      shipCityName: _s(json['Ship_City_Name']),
      shipStateName: _s(json['Ship_State_Name']),
      mailPinCode: _s(json['Mail_PinCode']),
      shipPincode: _s(json['ShipPincode']),
      mailTelephoneNo: _s(json['Mail_Telephone_No']),
      shipTelephoneNo: _s(json['ShipTelephoneNo']),
      mailEmailId: _s(json['Mail_Email_Id']),
      shipEmailId: _s(json['ShipEmail_Id']),
      trackingNo: _s(json['TrackingNo']),
      billingCompanyName: _s(json['BillingCompanyName']),
      billingName: _s(json['BillingName']),
      billingAddress: _s(json['BillingAddress']),
      shippingCompanyName: _s(json['ShippingCompanyName']),
      shippingAddress: _s(json['ShippingAddress']),
      payBankLedger: _s(json['PayBank_Ledger']),
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      preInsuredBy: _s(json['PreInsuredBy']),
      saleType: _s(json['SaleType']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      shippingBillNo: _s(json['Shipping_Billno']),
      boxWeight: _d(json['BoxWeight']),
      netWeight: _d(json['NetWeight']),
      deliverAssignBy: _s(json['Deliver_Assign_By']),
      deliverBy: _s(json['Deliver_By']),
      deliverDate: _s(json['Deliver_Date']),
      deliveredDate: _s(json['Delivered_Date']),
      deliveredStatus: _s(json['Delivered_Status']),
      receivePartyName: _s(json['Receive_Party_Name']),
      receivePartyMobileNo: _s(json['Receive_Party_MobileNo']),
      receiveDate: _s(json['Receive_Date']),
    );
  }

  bool get isDelivered =>
      deliveredStatus.trim().toUpperCase() == 'DELIVERED';

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
