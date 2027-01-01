double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);

class RoughInvoiceDeliveryItem {
  final int roughSalesId;
  final int roughSaleDetailId;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final String rejectionOrLot;
  final String lotName;
  final String rejeCateName;
  final String packetNo;
  final String categoryName;
  final String mainLotNo;
  final String sievesName;
  final String itemName;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String diamondType;
  final String growthType;
  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String sellerName;
  final String deliveredStatus;
  final int pcs;
  final double cts;
  final double perCtsPrice;
  final double pricePerCts;
  final double totalAmt;
  final double totalPrice;
  final int pendingPcs;
  final double pendingCts;
  final double pendingPricePerCts;
  final double pendingAmt;
  final int returnPcs;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double totalPerCtsPrice;
  final int detailPcs;
  final double detailCts;
  final String billingAddress;
  final String shippingAddress;
  final String cityName;
  final String stateName;
  final String deliverBy;
  final String deliverAssignBy;
  final String deliverDate;
  final String billingCompanyName;
  final String billingName;
  final String mailTelephoneNo;
  final String shippingCompanyName;
  final String shipTelephoneNo;


  const RoughInvoiceDeliveryItem({
    required this.roughSalesId,
    required this.roughSaleDetailId,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.rejectionOrLot,
    required this.lotName,
    required this.rejeCateName,
    required this.packetNo,
    required this.categoryName,
    required this.mainLotNo,
    required this.sievesName,
    required this.itemName,
    this.shape = '',
    this.size = '',
    this.color = '',
    this.clarity = '',
    this.diamondType = '',
    this.growthType = '',
    this.deliveredDate = '',
    this.receivePartyName = '',
    this.receivePartyMobileNo = '',
    required this.sellerName,
    this.deliveredStatus = '',
    required this.pcs,
    required this.cts,
    required this.perCtsPrice,
    this.pricePerCts = 0,
    required this.totalAmt,
    required this.pendingPcs,
    required this.pendingCts,
    required this.pendingPricePerCts,
    required this.pendingAmt,
    required this.returnPcs,
    required this.returnCts,
    required this.returnPricePerCts,
    required this.returnAmt,
    required this.totalPerCtsPrice,
    required this.totalPrice,
    this.detailPcs = 0,
    this.detailCts = 0,
    this.billingAddress = '',
    this.shippingAddress = '',
    this.cityName = '',
    this.stateName = '',
    this.deliverBy = '',
    this.deliverAssignBy = '',
    this.deliverDate = '',
    this.billingCompanyName = '',
    this.billingName = '',
    this.mailTelephoneNo = '',
    this.shippingCompanyName = '',
    this.shipTelephoneNo = '',

  });

  factory RoughInvoiceDeliveryItem.fromJson(Map<String, dynamic> j) {
    return RoughInvoiceDeliveryItem(
      roughSalesId: _i(j['Rough_Sales_Id']),
      roughSaleDetailId: _i(j['Rough_Sale_Detail_Id']),
      saleInvoiceNo: _s(j['Sale_Invoice_No']),
      saleInvoiceDate: _s(j['Sale_Invoicedate']),
      rejectionOrLot: _s(j['RejectionOrLot']),
      lotName: _s(j['LotName']),
      rejeCateName: _s(j['Reje_Cate_Name']),
      packetNo: _s(j['PacketNo']),
      categoryName: _s(j['Category_Name']),
      mainLotNo: _s(j['Main_LotNo']),
      sievesName: _s(j['Sieves_Name']),
      itemName: _s(j['ItemName']),
      shape: _s(j['Shape']),
      size: _s(j['Size']),
      color: _s(j['Color']),
      clarity: _s(j['Clarity']),
      diamondType: _s(j['Diamond_Type']).isNotEmpty
          ? _s(j['Diamond_Type'])
          : _s(j['DiamondType']),
      growthType: _s(j['Growth_Type']).isNotEmpty
          ? _s(j['Growth_Type'])
          : _s(j['GrowthType']),
      deliveredDate: _s(j['Delivered_Date']).isNotEmpty
          ? _s(j['Delivered_Date'])
          : _s(j['Receive_Date']),
      receivePartyName: _s(j['Receive_Party_Name']),
      receivePartyMobileNo: _s(j['Receive_Party_MobileNo']),
      sellerName: _s(j['Seller_Name']).isNotEmpty
          ? _s(j['Seller_Name'])
          : _s(j['Party_Name']),
      deliveredStatus: _s(j['Delivered_Status']).isNotEmpty
          ? _s(j['Delivered_Status'])
          : _s(j['DeliveredStatus']),
      pcs: _i(j['Total_Pcs']),
      cts: _d(j['Total_Cts']),
      perCtsPrice: _d(j['PerCts_Price']),
      pricePerCts: _d(j['Price_Per_Cts']) != 0
          ? _d(j['Price_Per_Cts'])
          : _d(j['Price_Per_Cts']),
      totalAmt: _d(j['Total_Amt']),
      pendingPcs: _i(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      pendingPricePerCts: _d(j['Pending_Price_Per_Cts']),
      pendingAmt: _d(j['Pending_Amt']),
      returnPcs: _i(j['Return_Pcs']),
      returnCts: _d(j['Return_Cts']),
      returnPricePerCts: _d(j['Return_Price_Per_Cts']),
      returnAmt: _d(j['Return_Amt']),
      totalPerCtsPrice: _d(j['TotalPerCts_Price']),
      totalPrice: _d(j['Total_Price']),
      detailPcs: _i(j['Pcs']),
      detailCts: _d(j['Cts']),
      billingAddress: _s(j['BillingAddress']),
      shippingAddress: _s(j['ShippingAddress']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      deliverBy: _s(j['Deliver_By']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverDate: _s(j['Deliver_Date']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),

    );
  }

  double get displayRate => pendingPricePerCts != 0
      ? pendingPricePerCts
      : (totalPerCtsPrice != 0 ? totalPerCtsPrice : perCtsPrice);
  double get displayAmt => totalAmt;
  String get displayLot =>
      lotName.isNotEmpty ? lotName : (mainLotNo.isNotEmpty ? mainLotNo : rejeCateName);
  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  bool get isPending {
    final raw = deliveredStatus.trim().toUpperCase();
    if (raw.contains('DELIVERED')) return false;
    return true;
  }
}
