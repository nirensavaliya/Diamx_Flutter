double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);

class MixInvoiceDeliveryItem {
  final int mixSalesId;
  final int mixSalesDetailId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final int partyId;
  final String partyName;
  final String packetName;
  final String itemDescription;
  final double pcs;
  final double cts;
  final double pendingPcs;
  final double pendingCts;
  final double pricePerCts;
  final double totalAmount;
  final double pendingAmount;
  final double pendingPricePerCts;
  final double finalAmt;
  final String entryBy;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String shade;
  final String diamondType;
  final String growthType;
  final String deliveredStatus;
  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String category;
  final String billType;
  final String currencyName;
  final String image;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;
  final double detailPcs;
  final double detailCts;
  final String deliverBy;
  final String deliverAssignBy;
  final String deliverDate;
  final String cityName;
  final String stateName;
  final String mailTelephoneNo;
  final String shipTelephoneNo;

  const MixInvoiceDeliveryItem({
    required this.mixSalesId,
    required this.mixSalesDetailId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.partyId,
    required this.partyName,
    required this.packetName,
    required this.itemDescription,
    required this.pcs,
    required this.cts,
    required this.pendingPcs,
    required this.pendingCts,
    required this.pricePerCts,
    required this.totalAmount,
    required this.pendingAmount,
    required this.pendingPricePerCts,
    required this.finalAmt,
    required this.entryBy,
    required this.shape,
    required this.size,
    required this.color,
    required this.clarity,
    required this.shade,
    this.diamondType = '',
    this.growthType = '',
    this.deliveredStatus = '',
    this.deliveredDate = '',
    this.receivePartyName = '',
    this.receivePartyMobileNo = '',
    this.category = '',
    required this.billType,
    required this.currencyName,
    required this.image,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
    this.detailPcs = 0,
    this.detailCts = 0,
    this.deliverBy = '',
    this.deliverAssignBy = '',
    this.deliverDate = '',
    this.cityName = '',
    this.stateName = '',
    this.mailTelephoneNo = '',
    this.shipTelephoneNo = '',
  });

  factory MixInvoiceDeliveryItem.fromJson(Map<String, dynamic> j) {
    final pendingAmt = _d(j['Pending_Amount']);
    var deliveredStatus = _s(j['Delivered_Status']).isNotEmpty
        ? _s(j['Delivered_Status'])
        : _s(j['DeliveredStatus']);
    if (deliveredStatus.isEmpty && j.containsKey('Is_Delivered')) {
      final raw = _s(j['Is_Delivered']).toLowerCase();
      deliveredStatus =
          (raw == 'true' || raw == '1') ? 'DELIVERED' : 'PENDING';
    }
    return MixInvoiceDeliveryItem(
      mixSalesId: _i(j['Mix_Sales_ID']),
      mixSalesDetailId: _i(j['Mix_Sales_Detail_ID']),
      saleInvoiceNo: _s(j['Sale_Invoice_No']),
      saleInvoiceDate: _s(j['Sale_Invoicedate']),
      partyId: _i(j['Party_ID']),
      partyName: _s(j['Party_Name']),
      packetName: _s(j['Packet_Name']),
      itemDescription: _s(j['Item_Description']),
      pcs: _d(j['Total_Pcs']),
      cts: _d(j['Total_Cts']),
      pendingPcs: _d(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      pricePerCts: _d(j['Price_Per_Cts']),
      totalAmount: _d(j['Total_Amount']),
      pendingAmount: pendingAmt,
      pendingPricePerCts: _d(j['Pending_Price_Per_Cts']),
      finalAmt: _d(j['Total_Amt']),
      entryBy: _s(j['Entry_By']),
      shape: _s(j['Shape']),
      size: _s(j['Size']),
      color: _s(j['Color']),
      clarity: _s(j['Clarity']),
      shade: _s(j['Shade']),
      diamondType: _s(j['Diamond_Type']).isNotEmpty
          ? _s(j['Diamond_Type'])
          : _s(j['DiamondType']),
      growthType: _s(j['Growth_Type']).isNotEmpty
          ? _s(j['Growth_Type'])
          : _s(j['GrowthType']),
      deliveredStatus: deliveredStatus,
      deliveredDate: _s(j['Delivered_Date']).isNotEmpty
          ? _s(j['Delivered_Date'])
          : _s(j['Receive_Date']),
      receivePartyName: _s(j['Receive_Party_Name']),
      receivePartyMobileNo: _s(j['Receive_Party_MobileNo']),
      category: _s(j['Category_Name']).isNotEmpty
          ? _s(j['Category_Name'])
          : _s(j['Category']),
      billType: _s(j['BillType']),
      currencyName: _s(j['Currency_Name']),
      image: _s(j['Image']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingAddress: _s(j['ShippingAddress']),
      detailPcs: _d(j['Pcs']),
      detailCts: _d(j['Cts']),
      deliverBy: _s(j['Deliver_By']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverDate: _s(j['Deliver_Date']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),
    );
  }


  double get displayRate =>
      pendingPricePerCts != 0 ? pendingPricePerCts : pricePerCts;

  bool get isPending {
    final raw = deliveredStatus.trim().toUpperCase();
    if (raw.isNotEmpty) return !raw.contains('DELIVERED');
    return pendingPcs > 0 || pendingCts > 0;
  }

  String get status {
    final raw = deliveredStatus.trim().toUpperCase();
    if (raw.isNotEmpty) return raw;
    return isPending ? 'PENDING' : 'DELIVERED';
  }
}
