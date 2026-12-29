double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);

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
  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;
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
  final double totalCarat;
  final double totalPcs;
  final double totalAmt;
  final double detailPcs;
  final double detailCts;
  final String cityName;
  final String stateName;
  final String deliverBy;
  final String deliverAssignBy;
  final String deliverDate;
  final String mailTelephoneNo;
  final String shipTelephoneNo;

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
    this.deliveredDate = '',
    this.receivePartyName = '',
    this.receivePartyMobileNo = '',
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
    this.totalCarat = 0,
    this.totalPcs = 0,
    required this.totalAmt,
    this.detailPcs = 0,
    this.detailCts = 0,
    this.cityName = '',
    this.stateName = '',
    this.deliverBy = '',
    this.deliverAssignBy = '',
    this.deliverDate = '',
    this.mailTelephoneNo = '',
    this.shipTelephoneNo = '',
  });

  factory MixMemoDeliveryItem.fromJson(Map<String, dynamic> j) {
    final status = [
      j['Delivered_Status'],
      j['Satus'],
      j['Status'],
      j['Memo_Status'],
    ].map(_s).firstWhere((v) => v.isNotEmpty, orElse: () => '');
    return MixMemoDeliveryItem(
      memoId: _i(j['Memo_ID']),
      id: _i(j['ID']),
      memoNo: _s(j['Memo_No']),
      partyId: _i(j['Party_ID']),
      partyName: _s(j['Party_Name']),
      packetName: _s(j['Packet_Name']),
      pcs: _d(j['Total_Pcs']),
      cts: _d(j['Total_Carat']),
      pendingPcs: _d(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      rate: _d(j['Rate']),
      pricePerCts: _d(j['Price_Per_Cts']),
      amt: _d(j['Amt']),
      pendingRate: _d(j['PendingRate']),
      pendingAmt: _d(j['PendingAmt']),
      finalAmt: _d(j['Total_Amt']),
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
      salesPerson: _s(j['Sales_Person']),
      image: _s(j['Image']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingAddress: _s(j['ShippingAddress']),
      totalAmt: _d(j['Total_Amt']),
      detailPcs: _d(j['Pcs']),
      detailCts: _d(j['Cts']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      deliverBy: _s(j['Deliver_By']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverDate: _s(j['Deliver_Date']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),
    );
  }

  bool get isPending => status.isEmpty
      ? pendingPcs > 0 || pendingCts > 0
      : status.toUpperCase().contains('PENDING');
}
