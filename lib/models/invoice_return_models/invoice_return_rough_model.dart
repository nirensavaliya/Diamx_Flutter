
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

class InvoiceReturnRoughItem {
  final int salesReturnId;
  final String salesReturnNo;
  final String salesReturnDate;
  final String branchName;
  final String partyName;
  final int totalPcs;
  final int returnPcs;
  final double totalCts;
  final double pricePerCts;
  final double totalPrice;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double grossAmt;
  final double netAmt;
  final String entryBy;
  final String updateBy;
  final String remark;
  final String trackingNo;
  final String billingAddress;
  final String cityName;
  final String stateName;
  final String billCountryName;
  final String mailPinCode;
  final String shippingAddress;
  final String shipPartyCountry;
  final String shipCityName;
  final String shipStateName;
  final String shipPincode;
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

  const InvoiceReturnRoughItem({
    required this.salesReturnId,
    required this.salesReturnNo,
    required this.salesReturnDate,
    required this.branchName,
    required this.partyName,
    required this.totalPcs,
    required this.returnPcs,
    required this.totalCts,
    required this.pricePerCts,
    required this.totalPrice,
    required this.returnCts,
    required this.returnPricePerCts,
    required this.returnAmt,
    required this.grossAmt,
    required this.netAmt,
    required this.entryBy,
    required this.updateBy,
    required this.remark,
    required this.trackingNo,
    required this.billingAddress,
    required this.cityName,
    required this.stateName,
    required this.billCountryName,
    required this.mailPinCode,
    required this.shippingAddress,
    required this.shipPartyCountry,
    required this.shipCityName,
    required this.shipStateName,
    required this.shipPincode,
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

  factory InvoiceReturnRoughItem.fromJson(Map<String, dynamic> json) {
    return InvoiceReturnRoughItem(
      salesReturnId: _i(json['Sales_Return_id']),
      salesReturnNo: _s(json['Sales_Return_No']),
      salesReturnDate: _s(json['Sales_Return_Date']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      totalPcs: _i(json['Total_Pcs']),
      returnPcs: _i(json['Return_Pcs']),
      totalCts: _d(json['Total_Cts']),
      pricePerCts: _d(json['Price_Per_Cts']),
      totalPrice: _d(json['Total_Price']),
      returnCts: _d(json['Return_Cts']),
      returnPricePerCts: _d(json['Return_Price_Per_Cts']),
      returnAmt: _d(json['Return_Amt']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      remark: _s(json['Remark']),
      trackingNo: _s(json['TrackingNo']),
      billingAddress: _s(json['BillingAddress']),
      cityName: _s(json['City_Name']),
      stateName: _s(json['State_Name']),
      billCountryName: _s(json['BillCountry_Name']),
      mailPinCode: _s(json['Mail_PinCode']),
      shippingAddress: _s(json['ShippingAddress']),
      shipPartyCountry: _s(json['Ship_Party_Country']),
      shipCityName: _s(json['Ship_City_Name']),
      shipStateName: _s(json['Ship_State_Name']),
      shipPincode: _s(json['ShipPincode']),
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      preInsuredBy: _s(json['PreInsuredBy']),
      saleType: _s(json['SaleType']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      shippingBillno: _s(json['Shipping_Billno']),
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
}

class InvoiceReturnRoughResponse {
  final String message;
  final String error;
  final List<InvoiceReturnRoughItem> result;

  const InvoiceReturnRoughResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory InvoiceReturnRoughResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnRoughResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>?)
          ?.map(
            (e) => InvoiceReturnRoughItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}
