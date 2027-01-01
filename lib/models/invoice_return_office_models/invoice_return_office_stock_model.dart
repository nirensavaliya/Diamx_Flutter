
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

class InvoiceReturnOfficeStockResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeStockItem> result;

  const InvoiceReturnOfficeStockResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory InvoiceReturnOfficeStockResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeStockResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => InvoiceReturnOfficeStockItem.fromJson(e))
          .toList(),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeStockItem {
  final int saleReturnInvoiceId;
  final String saleReturnInvoiceNo;
  final String saleReturnDate;
  final String branchName;
  final String partyName;
  final int totalStone;
  final int totalPacketPcs;
  final double totalCarat;
  final double totalAmt;
  final double pricePerCts;
  final double grossAmt;
  final double netAmt;
  final String entryBy;
  final String remark;
  final String updateBy;
  final String mailName;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String cityName;
  final String stateName;
  final String billCountryName;
  final String mailPinCode;
  final String mailTelephoneNo;
  final String mailEmailId;
  final String shippingCompanyName;
  final String shipingName;
  final String shippingAddress;
  final String shipPartyCountry;
  final String shipCityName;
  final String shipStateName;
  final String shipPincode;
  final String shipTelephoneNo;
  final String shipEmailId;
  final String saleType;
  final String deliveryType;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  const InvoiceReturnOfficeStockItem({
    required this.saleReturnInvoiceId,
    required this.saleReturnInvoiceNo,
    required this.saleReturnDate,
    required this.branchName,
    required this.partyName,
    required this.totalStone,
    required this.totalPacketPcs,
    required this.totalCarat,
    required this.totalAmt,
    required this.pricePerCts,
    required this.grossAmt,
    required this.netAmt,
    required this.entryBy,
    required this.remark,
    required this.updateBy,
    required this.mailName,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.cityName,
    required this.stateName,
    required this.billCountryName,
    required this.mailPinCode,
    required this.mailTelephoneNo,
    required this.mailEmailId,
    required this.shippingCompanyName,
    required this.shipingName,
    required this.shippingAddress,
    required this.shipPartyCountry,
    required this.shipCityName,
    required this.shipStateName,
    required this.shipPincode,
    required this.shipTelephoneNo,
    required this.shipEmailId,
    required this.saleType,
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

  factory InvoiceReturnOfficeStockItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeStockItem(
      saleReturnInvoiceId: _i(json['Sale_Return_Invoice_ID']),
      saleReturnInvoiceNo: _s(json['Sale_Return_Invoice_No']),
      saleReturnDate: _s(json['Sale_Returndate']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      totalStone: _i(json['Total_Stone']),
      totalPacketPcs: _i(json['Total_PacketPcs']),
      totalCarat: _d(json['Total_Carat']),
      totalAmt: _d(json['Total_Amt']),
      pricePerCts: _d(json['Price_Per_Cts']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      entryBy: _s(json['Entry_By']),
      remark: _s(json['Remark']),
      updateBy: _s(json['Update_By']),
      mailName: _s(json['Mail_Name']),
      billingCompanyName: _s(json['BillingCompanyName']),
      billingName: _s(json['BillingName']),
      billingAddress: _s(json['BillingAddress']),
      cityName: _s(json['City_Name']),
      stateName: _s(json['State_Name']),
      billCountryName: _s(json['BillCountry_Name']),
      mailPinCode: _s(json['Mail_PinCode']),
      mailTelephoneNo: _s(json['Mail_Telephone_No']),
      mailEmailId: _s(json['Mail_Email_Id']),
      shippingCompanyName: _s(json['ShippingCompanyName']),
      shipingName: _s(json['ShipingName']),
      shippingAddress: _s(json['ShippingAddress']),
      shipPartyCountry: _s(json['Ship_Party_Country']),
      shipCityName: _s(json['Ship_City_Name']),
      shipStateName: _s(json['Ship_State_Name']),
      shipPincode: _s(json['ShipPincode']),
      shipTelephoneNo: _s(json['ShipTelephoneNo']),
      shipEmailId: _s(json['ShipEmail_Id']),
      saleType: _s(json['SaleType']),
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
      deliveredStatus.trim().toUpperCase() == 'DELIVERED';

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
