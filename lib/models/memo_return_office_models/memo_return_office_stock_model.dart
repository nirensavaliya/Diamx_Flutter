
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

class MemoReturnOfficeStockItem {
  final int memoReturnId;
  final String memoReturnNo;
  final String memoDate;
  final String branchName;
  final String partyName;
  final int totalStone;
  final int totalPacketPcs;
  final double totalCarat;
  final double totalAmt;
  final double pricePerCts;
  final double grossAmt;
  final double netAmt;
  final String remark;
  final String entryBy;
  final String updateBy;
  final String mailName;
  final String shipingName;
  final String cityName;
  final String stateName;
  final String billCountryName;
  final String shipPartyCountry;
  final String shipCityName;
  final String shipStateName;
  final String mailPinCode;
  final String shipPincode;
  final String mailTelephoneNo;
  final String shipTelephoneNo;
  final String mailEmailId;
  final String shipEmailId;
  final String shippingBy;
  final String trackingNo;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;
  final String preCarriage;
  final String placeOfReceipt;
  final String preInsuredBy;
  final String payBankLedger;
  final String saleType;
  final String vesselType;
  final String vesselNo;
  final String portOfLoading;
  final String portDischarge;
  final String finalDestination;
  final double boxWeight;
  final double netWeight;
  final String shippingBillno;
  final String deliveryType;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  const MemoReturnOfficeStockItem({
    required this.memoReturnId,
    required this.memoReturnNo,
    required this.memoDate,
    required this.branchName,
    required this.partyName,
    required this.totalStone,
    required this.totalPacketPcs,
    required this.totalCarat,
    required this.totalAmt,
    required this.pricePerCts,
    required this.grossAmt,
    required this.netAmt,
    required this.remark,
    required this.entryBy,
    required this.updateBy,
    required this.mailName,
    required this.shipingName,
    required this.cityName,
    required this.stateName,
    required this.billCountryName,
    required this.shipPartyCountry,
    required this.shipCityName,
    required this.shipStateName,
    required this.mailPinCode,
    required this.shipPincode,
    required this.mailTelephoneNo,
    required this.shipTelephoneNo,
    required this.mailEmailId,
    required this.shipEmailId,
    required this.shippingBy,
    required this.trackingNo,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
    required this.preCarriage,
    required this.placeOfReceipt,
    required this.preInsuredBy,
    required this.payBankLedger,
    required this.saleType,
    required this.vesselType,
    required this.vesselNo,
    required this.portOfLoading,
    required this.portDischarge,
    required this.finalDestination,
    required this.boxWeight,
    required this.netWeight,
    required this.shippingBillno,
    required this.deliveryType,
    required this.deliverAssignBy,
    required this.deliverBy,
    required this.deliverDate,
    required this.deliveredDate,
    required this.deliveredStatus,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

  factory MemoReturnOfficeStockItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeStockItem(
      memoReturnId: _i(json['Memo_Return_ID']),
      memoReturnNo: _s(json['Memo_Return_No']),
      memoDate: _s(json['Memo_Date']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      totalStone: _i(json['Total_Stone']),
      totalPacketPcs: _i(json['Total_PacketPcs']),
      totalCarat: _d(json['Total_Carat']),
      totalAmt: _d(json['Total_Amt']),
      pricePerCts: _d(json['Price_Per_Cts']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      remark: _s(json['Remark']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      mailName: _s(json['Mail_Name']),
      shipingName: _s(json['ShipingName']),
      cityName: _s(json['City_Name']),
      stateName: _s(json['State_Name']),
      billCountryName: _s(json['BillCountry_Name']),
      shipPartyCountry: _s(json['Ship_Party_Country']),
      shipCityName: _s(json['Ship_City_Name']),
      shipStateName: _s(json['Ship_State_Name']),
      mailPinCode: _s(json['Mail_PinCode']),
      shipPincode: _s(json['ShipPincode']),
      mailTelephoneNo: _s(json['Mail_Telephone_No']),
      shipTelephoneNo: _s(json['ShipTelephoneNo']),
      mailEmailId: _s(json['Mail_Email_Id']),
      shipEmailId: _s(json['ShipEmail_Id']),
      shippingBy: _s(json['ShippingBy']),
      trackingNo: _s(json['TrackingNo']),
      billingCompanyName: _s(json['BillingCompanyName']),
      billingName: _s(json['BillingName']),
      billingAddress: _s(json['BillingAddress']),
      shippingCompanyName: _s(json['ShippingCompanyName']),
      shippingAddress: _s(json['ShippingAddress']),
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      preInsuredBy: _s(json['PreInsuredBy']),
      payBankLedger: _s(json['PayBank_Ledger']),
      saleType: _s(json['SaleType']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      boxWeight: _d(json['BoxWeight']),
      netWeight: _d(json['NetWeight']),
      shippingBillno: _s(json['Shipping_Billno']),
      deliveryType: _s(json['Delivery_Type']),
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
      deliveredStatus.trim().toUpperCase().contains('DELIVERED');

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}

class MemoReturnOfficeStockResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeStockItem> result;

  const MemoReturnOfficeStockResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory MemoReturnOfficeStockResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeStockResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>?)
          ?.map(
            (e) => MemoReturnOfficeStockItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}
