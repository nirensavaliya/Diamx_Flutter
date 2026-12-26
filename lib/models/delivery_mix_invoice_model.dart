double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();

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
  final String category;
  final String billType;
  final String currencyName;
  final String image;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;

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
    this.category = '',
    required this.billType,
    required this.currencyName,
    required this.image,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
  });

  factory MixInvoiceDeliveryItem.fromJson(Map<String, dynamic> j) {
    final finalAmt = _d(j['Final_Amt']);
    final pendingAmt = _d(j['Pending_Amount']);
    return MixInvoiceDeliveryItem(
      mixSalesId: _i(j['Mix_Sales_ID']),
      mixSalesDetailId: _i(j['Mix_Sales_Detail_ID']),
      saleInvoiceNo: _s(j['Sale_Invoice_No']),
      saleInvoiceDate: _s(j['Sale_Invoicedate']),
      partyId: _i(j['Party_ID']),
      partyName: _s(j['Party_Name']),
      packetName: _s(j['Packet_Name']),
      itemDescription: _s(j['Item_Description']),
      pcs: _d(j['Pcs']),
      cts: _d(j['Cts']),
      pendingPcs: _d(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      pricePerCts: _d(j['Price_Per_Cts']),
      totalAmount: _d(j['Total_Amount']),
      pendingAmount: pendingAmt,
      pendingPricePerCts: _d(j['Pending_Price_Per_Cts']),
      finalAmt: finalAmt != 0 ? finalAmt : pendingAmt,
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
    );
  }

  double get displayRate =>
      pendingPricePerCts != 0 ? pendingPricePerCts : pricePerCts;

  bool get isPending => pendingPcs > 0 || pendingCts > 0;

  String get status => isPending ? 'PENDING' : 'DELIVERED';
}
