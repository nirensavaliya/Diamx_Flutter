double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();

class MixMemoDeliveryItem {
  final int memoId;
  final int id;
  final String memoNo;
  final int partyId;
  final String partyName;
  final String packetName;
  final double pcs;
  final double cts;
  final double pendingPcs;
  final double pendingCts;
  final double rate;
  final double pricePerCts;
  final double amt;
  final double pendingRate;
  final double pendingAmt;
  final double finalAmt;
  final String status;
  final String memoDate;
  final String dueDate;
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
  final String salesPerson;
  final String image;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;

  const MixMemoDeliveryItem({
    required this.memoId,
    required this.id,
    required this.memoNo,
    required this.partyId,
    required this.partyName,
    required this.packetName,
    required this.pcs,
    required this.cts,
    required this.pendingPcs,
    required this.pendingCts,
    required this.rate,
    this.pricePerCts = 0,
    required this.amt,
    required this.pendingRate,
    required this.pendingAmt,
    required this.finalAmt,
    required this.status,
    required this.memoDate,
    required this.dueDate,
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
    required this.salesPerson,
    required this.image,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
  });

  factory MixMemoDeliveryItem.fromJson(Map<String, dynamic> j) {
    final status = _s(j['Satus']).isNotEmpty ? _s(j['Satus']) : _s(j['Status']);
    return MixMemoDeliveryItem(
      memoId: _i(j['Memo_ID']),
      id: _i(j['ID']),
      memoNo: _s(j['Memo_No']),
      partyId: _i(j['Party_ID']),
      partyName: _s(j['Party_Name']),
      packetName: _s(j['Packet_Name']),
      pcs: _d(j['Pcs']),
      cts: _d(j['Cts']),
      pendingPcs: _d(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      rate: _d(j['Rate']),
      pricePerCts: _d(j['Price_Per_Cts']) != 0
          ? _d(j['Price_Per_Cts'])
          : (_d(j['PendingRate']) != 0 ? _d(j['PendingRate']) : _d(j['Rate'])),
      amt: _d(j['Amt']),
      pendingRate: _d(j['PendingRate']),
      pendingAmt: _d(j['PendingAmt']),
      finalAmt: _d(j['Final_Amt']) != 0 ? _d(j['Final_Amt']) : _d(j['PendingAmt']),
      status: status,
      memoDate: _s(j['Memo_Date']),
      dueDate: _s(j['DueDate']),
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
      salesPerson: _s(j['Sales_Person']),
      image: _s(j['Image']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingAddress: _s(j['ShippingAddress']),
    );
  }

  bool get isPending => status.toUpperCase().contains('PENDING');
}
