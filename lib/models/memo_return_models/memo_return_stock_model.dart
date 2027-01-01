double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnStockItem {
  const MemoReturnStockItem({
    required this.memoReturnId,
    required this.memoReturnNo,
    required this.memoDate,
    required this.partyName,
    required this.entryBy,
    required this.totalStone,
    required this.totalCarat,
    required this.pricePerCts,
    required this.totalAmt,
    required this.deliveredStatus,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.shippingCompanyName,
    required this.shippingAddress,
    required this.cityName,
    required this.stateName,
    required this.deliverBy,
    required this.deliverAssignBy,
    required this.deliverDate,
    required this.deliveredDate,
    required this.mailTelephoneNo,
    required this.shipTelephoneNo,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
    required this.totalPacketPcs,
  });

  final int memoReturnId;
  final String memoReturnNo;
  final String memoDate;
  final String partyName;
  final String entryBy;
  final int totalStone;
  final int totalPacketPcs;
  final double totalCarat;
  final double pricePerCts;
  final double totalAmt;
  final String deliveredStatus;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;
  final String cityName;
  final String stateName;
  final String deliverBy;
  final String deliverAssignBy;
  final String deliverDate;
  final String deliveredDate;
  final String mailTelephoneNo;
  final String shipTelephoneNo;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  factory MemoReturnStockItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnStockItem(
      memoReturnId: _i(j['Memo_Return_ID']),
      memoReturnNo: _s(j['Memo_Return_No']),
      memoDate: _s(j['Memo_Date']),
      partyName: _s(j['Party_Name']),
      entryBy: _s(j['Entry_By']),
      totalStone: _i(j['Total_Stone']),
      totalPacketPcs: _i(j['Total_PacketPcs']),
      totalCarat: _d(j['Total_Carat']),
      pricePerCts: _d(j['Price_Per_Cts']),
      totalAmt: _d(j['Total_Amt']),
      deliveredStatus: _s(j['Delivered_Status']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingAddress: _s(j['ShippingAddress']),
      cityName: _s(j['City_Name']),
      stateName: _s(j['State_Name']),
      deliverBy: _s(j['Deliver_By']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverDate: _s(j['Deliver_Date']),
      deliveredDate: _s(j['Delivered_Date']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      shipTelephoneNo: _phone(j['ShipTelephoneNo']),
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

class MemoReturnStockResponse {
  const MemoReturnStockResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnStockItem> rows;

  bool get isListSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnStockResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnStockResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          MemoReturnStockItem.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : const [],
    );
  }
}