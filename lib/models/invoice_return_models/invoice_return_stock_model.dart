double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class SaleReturnStockItem {
  const SaleReturnStockItem({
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

  factory SaleReturnStockItem.fromJson(Map<String, dynamic> j) {
    return SaleReturnStockItem(
      saleReturnInvoiceId: _i(j['Sale_Return_Invoice_ID']),
      saleReturnInvoiceNo: _s(j['Sale_Return_Invoice_No']),
      saleReturnDate: _s(j['Sale_Returndate']),
      branchName: _s(j['Branch_Name']),
      partyName: _s(j['Party_Name']),
      totalStone: _i(j['Total_Stone']),
      totalPacketPcs: _i(j['Total_PacketPcs']),
      totalCarat: _d(j['Total_Carat']),
      totalAmt: _d(j['Total_Amt']),
      pricePerCts: _d(j['Price_Per_Cts']),
      grossAmt: _d(j['Gross_Amt']),
      netAmt: _d(j['Net_Amt']),
      entryBy: _s(j['Entry_By']),
      remark: _s(j['Remark']),
      updateBy: _s(j['Update_By']),
      mailName: _s(j['Mail_Name']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      billCountryName: _s(j['BillCountry_Name']),
      mailPinCode: _s(j['Mail_PinCode']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      mailEmailId: _s(j['Mail_Email_Id']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shipingName: _s(j['ShipingName']),
      shippingAddress: _s(j['ShippingAddress']),
      shipPartyCountry: _s(j['Ship_Party_Country']),
      shipCityName: _s(j['Ship_City_Name']),
      shipStateName: _s(j['Ship_State_Name']),
      shipPincode: _s(j['ShipPincode']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),
      shipEmailId: _s(j['ShipEmail_Id']),
      saleType: _s(j['SaleType']),
      deliveryType: _s(j['Delivery_Type']),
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

class SaleReturnStockResponse {
  const SaleReturnStockResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<SaleReturnStockItem> rows;

  bool get isListSuccess => isSuccess && error.trim().isEmpty;

  factory SaleReturnStockResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return SaleReturnStockResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          SaleReturnStockItem.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : const [],
    );
  }
}