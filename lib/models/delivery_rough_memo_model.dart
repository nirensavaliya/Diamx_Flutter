double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) => v == null ? '' : '$v'.trim();

class RoughMemoDeliveryItem {
  final int memoId;
  final int memoDetailId;
  final String memoNo;
  final String memoDate;
  final String rejectionOrLot;
  final String lotName;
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
  final String sellerName;
  final String deliveredStatus;
  final int totalPcs;
  final double totalCts;
  final double totalRate;
  final double pricePerCts;
  final double totalAmt;
  final int pendingPcs;
  final double pendingCts;
  final double pendingPricePerCts;
  final double pendingAmt;
  final int returnPcs;
  final double returnCts;
  final double returnPricePerCts;
  final double returnAmt;
  final double totalPrice;

  const RoughMemoDeliveryItem({
    required this.memoId,
    required this.memoDetailId,
    required this.memoNo,
    required this.memoDate,
    required this.rejectionOrLot,
    required this.lotName,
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
    required this.sellerName,
    this.deliveredStatus = '',
    required this.totalPcs,
    required this.totalCts,
    required this.totalRate,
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
    required this.totalPrice,
  });

  factory RoughMemoDeliveryItem.fromJson(Map<String, dynamic> j) {
    return RoughMemoDeliveryItem(
      memoId: _i(j['Memo_ID']),
      memoDetailId: _i(j['Memo_Detail_ID']),
      memoNo: _s(j['Memo_No']),
      memoDate: _s(j['Memo_Date']),
      rejectionOrLot: _s(j['RejectionOrLot']),
      lotName: _s(j['LotName']),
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
      sellerName: _s(j['Seller_Name']).isNotEmpty
          ? _s(j['Seller_Name'])
          : _s(j['Party_Name']),
      deliveredStatus: _s(j['Delivered_Status']).isNotEmpty
          ? _s(j['Delivered_Status'])
          : _s(j['DeliveredStatus']),
      totalPcs: _i(j['Total_Pcs']),
      totalCts: _d(j['Total_Cts']),
      totalRate: _d(j['Total_Rate']),
      pricePerCts: _d(j['Price_Per_Cts']),
      totalAmt: _d(j['Total_Amt']),
      pendingPcs: _i(j['Pending_Pcs']),
      pendingCts: _d(j['Pending_Cts']),
      pendingPricePerCts: _d(j['Pending_Price_Per_Cts']),
      pendingAmt: _d(j['Pending_Amt']),
      returnPcs: _i(j['Return_Pcs']),
      returnCts: _d(j['Return_Cts']),
      returnPricePerCts: _d(j['Return_Price_Per_Cts']),
      returnAmt: _d(j['Return_Amt']),
      totalPrice: _d(j['Total_Price']),
    );
  }

  double get displayRate =>
      pendingPricePerCts != 0 ? pendingPricePerCts : totalPrice;
  double get displayAmt => pendingAmt != 0 ? pendingAmt : totalAmt;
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
