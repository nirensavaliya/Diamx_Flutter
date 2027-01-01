double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnJewelleryItem {
  const MemoReturnJewelleryItem({
    required this.memoReturnId,
    required this.memoReturnNo,
    required this.memoReturnDate,
    required this.stonePcs,
    required this.mailTelephoneNo,
    required this.mailEmailId,
    required this.shippingBy,
    required this.trackingNo,
    required this.billingCompanyName,
    required this.billingName,
    required this.billingAddress,
    required this.billingAddress2,
    required this.billingCity,
    required this.billingState,
    required this.billingCountry,
    required this.billingPincode,
    required this.billingTelephoneNo,
    required this.billingEmailId,
    required this.shippingCompanyName,
    required this.shippingName,
    required this.shippingAddress,
    required this.shippingAddress2,
    required this.shippingCountry,
    required this.shippingCity,
    required this.shippingState,
    required this.shippingPincode,
    required this.shippingTelephoneNo,
    required this.shippingEmailId,
    required this.totalDiamondCts,
    required this.totalDiamondRate,
    required this.totalDiamondAmt,
    required this.branchName,
    required this.partyName,
    required this.totalQty,
    required this.totalMetalWeight,
    required this.totalMetalGrossWeight,
    required this.totalExtraMetalWeight,
    required this.totalStoneWeight,
    required this.totalAmt,
    required this.grossAmt,
    required this.netAmt,
    required this.remark,
    required this.entryBy,
    required this.updateBy,
    required this.totalMetalAmt,
    required this.totalOtherMetalAmt,
    required this.returnMetalWeight,
    required this.returnMetalGrossWeight,
    required this.returnOtherMetalWeight,
    required this.returnDiamondCts,
    required this.returnDiamondRate,
    required this.returnDiamondAmt,
    required this.deliverAssignBy,
    required this.deliverBy,
    required this.deliverDate,
    required this.deliveredDate,
    required this.deliveredStatus,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

  final int memoReturnId;
  final String memoReturnNo;
  final String memoReturnDate;
  final int stonePcs;
  final String mailTelephoneNo;
  final String mailEmailId;
  final String shippingBy;
  final String trackingNo;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String billingAddress2;
  final String billingCity;
  final String billingState;
  final String billingCountry;
  final String billingPincode;
  final String billingTelephoneNo;
  final String billingEmailId;
  final String shippingCompanyName;
  final String shippingName;
  final String shippingAddress;
  final String shippingAddress2;
  final String shippingCountry;
  final String shippingCity;
  final String shippingState;
  final String shippingPincode;
  final String shippingTelephoneNo;
  final String shippingEmailId;
  final double totalDiamondCts;
  final double totalDiamondRate;
  final double totalDiamondAmt;
  final String branchName;
  final String partyName;
  final int totalQty;
  final double totalMetalWeight;
  final double totalMetalGrossWeight;
  final double totalExtraMetalWeight;
  final double totalStoneWeight;
  final double totalAmt;
  final double grossAmt;
  final double netAmt;
  final String remark;
  final String entryBy;
  final String updateBy;
  final double totalMetalAmt;
  final double totalOtherMetalAmt;
  final double returnMetalWeight;
  final double returnMetalGrossWeight;
  final double returnOtherMetalWeight;
  final double returnDiamondCts;
  final double returnDiamondRate;
  final double returnDiamondAmt;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  factory MemoReturnJewelleryItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnJewelleryItem(
      memoReturnId: _i(j['Memo_Return_ID']),
      memoReturnNo: _s(j['Memo_Return_No']),
      memoReturnDate: _s(j['Memo_Return_Date']),
      stonePcs: _i(j['Stone_Pcs']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      mailEmailId: _s(j['Mail_Email_Id']),
      shippingBy: _s(j['ShippingBy']),
      trackingNo: _s(j['TrackingNo']),
      billingCompanyName: _s(j['BillingCompanyName']),
      billingName: _s(j['BillingName']),
      billingAddress: _s(j['BillingAddress']),
      billingAddress2: _s(j['BillingAddress2']),
      billingCity: _s(j['BillingCity']),
      billingState: _s(j['BillingState']),
      billingCountry: _s(j['BillingCountry']),
      billingPincode: _s(j['BillingPincode']),
      billingTelephoneNo: _phone(j['BillingTelephone_No']),
      billingEmailId: _s(j['BillingEmail_ID']),
      shippingCompanyName: _s(j['ShippingCompanyName']),
      shippingName: _s(j['ShippingName']),
      shippingAddress: _s(j['ShippingAddress']),
      shippingAddress2: _s(j['ShippingAddress2']),
      shippingCountry: _s(j['ShippingCountry']),
      shippingCity: _s(j['ShippingCity']),
      shippingState: _s(j['ShippingState']),
      shippingPincode: _s(j['ShippingPincode']),
      shippingTelephoneNo: _phone(j['ShippingTelephone_No']),
      shippingEmailId: _s(j['ShippingEmail_ID']),
      totalDiamondCts: _d(j['Total_Diamond_Cts']),
      totalDiamondRate: _d(j['Total_Diamond_Rate']),
      totalDiamondAmt: _d(j['Total_Diamond_Amt']),
      branchName: _s(j['Branch_Name']),
      partyName: _s(j['Party_Name']),
      totalQty: _i(j['Total_Qty']),
      totalMetalWeight: _d(j['Total_Metal_Weight']),
      totalMetalGrossWeight: _d(j['Total_Metal_Gross_Weight']),
      totalExtraMetalWeight: _d(j['Total_Extra_Metal_Weight']),
      totalStoneWeight: _d(j['Total_Stone_Weight']),
      totalAmt: _d(j['Total_Amt']),
      grossAmt: _d(j['Gross_Amt']),
      netAmt: _d(j['Net_Amt']),
      remark: _s(j['Remark']),
      entryBy: _s(j['Entry_By']),
      updateBy: _s(j['Update_By']),
      totalMetalAmt: _d(j['Total_Metal_Amt']),
      totalOtherMetalAmt: _d(j['Total_OtherMetal_Amt']),
      returnMetalWeight: _d(j['Return_Metal_Weight']),
      returnMetalGrossWeight: _d(j['Return_Metal_Gross_Weight']),
      returnOtherMetalWeight: _d(j['Return_Other_Metal_Weight']),
      returnDiamondCts: _d(j['Return_Diamond_Cts']),
      returnDiamondRate: _d(j['Return_Diamond_Rate']),
      returnDiamondAmt: _d(j['Return_Diamond_Amt']),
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

class MemoReturnJewelleryResponse {
  const MemoReturnJewelleryResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnJewelleryItem> rows;

  bool get isListSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnJewelleryResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnJewelleryResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) => MemoReturnJewelleryItem.fromJson(
        Map<String, dynamic>.from(e),
      ))
          .toList()
          : const [],
    );
  }
}