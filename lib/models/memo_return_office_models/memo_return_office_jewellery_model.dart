
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

class MemoReturnOfficeJewelleryItem {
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

  const MemoReturnOfficeJewelleryItem({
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

  factory MemoReturnOfficeJewelleryItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeJewelleryItem(
      memoReturnId: _i(json['Memo_Return_ID']),
      memoReturnNo: _s(json['Memo_Return_No']),
      memoReturnDate: _s(json['Memo_Return_Date']),
      stonePcs: _i(json['Stone_Pcs']),
      mailTelephoneNo: _s(json['Mail_Telephone_No']),
      mailEmailId: _s(json['Mail_Email_Id']),
      shippingBy: _s(json['ShippingBy']),
      trackingNo: _s(json['TrackingNo']),
      billingCompanyName: _s(json['BillingCompanyName']),
      billingName: _s(json['BillingName']),
      billingAddress: _s(json['BillingAddress']),
      billingAddress2: _s(json['BillingAddress2']),
      billingCity: _s(json['BillingCity']),
      billingState: _s(json['BillingState']),
      billingCountry: _s(json['BillingCountry']),
      billingPincode: _s(json['BillingPincode']),
      billingTelephoneNo: _s(json['BillingTelephone_No']),
      billingEmailId: _s(json['BillingEmail_ID']),
      shippingCompanyName: _s(json['ShippingCompanyName']),
      shippingName: _s(json['ShippingName']),
      shippingAddress: _s(json['ShippingAddress']),
      shippingAddress2: _s(json['ShippingAddress2']),
      shippingCountry: _s(json['ShippingCountry']),
      shippingCity: _s(json['ShippingCity']),
      shippingState: _s(json['ShippingState']),
      shippingPincode: _s(json['ShippingPincode']),
      shippingTelephoneNo: _s(json['ShippingTelephone_No']),
      shippingEmailId: _s(json['ShippingEmail_ID']),
      totalDiamondCts: _d(json['Total_Diamond_Cts']),
      totalDiamondRate: _d(json['Total_Diamond_Rate']),
      totalDiamondAmt: _d(json['Total_Diamond_Amt']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      totalQty: _i(json['Total_Qty']),
      totalMetalWeight: _d(json['Total_Metal_Weight']),
      totalMetalGrossWeight: _d(json['Total_Metal_Gross_Weight']),
      totalExtraMetalWeight: _d(json['Total_Extra_Metal_Weight']),
      totalStoneWeight: _d(json['Total_Stone_Weight']),
      totalAmt: _d(json['Total_Amt']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      remark: _s(json['Remark']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      totalMetalAmt: _d(json['Total_Metal_Amt']),
      totalOtherMetalAmt: _d(json['Total_OtherMetal_Amt']),
      returnMetalWeight: _d(json['Return_Metal_Weight']),
      returnMetalGrossWeight: _d(json['Return_Metal_Gross_Weight']),
      returnOtherMetalWeight: _d(json['Return_Other_Metal_Weight']),
      returnDiamondCts: _d(json['Return_Diamond_Cts']),
      returnDiamondRate: _d(json['Return_Diamond_Rate']),
      returnDiamondAmt: _d(json['Return_Diamond_Amt']),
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
      deliveredStatus.trim().toUpperCase().contains('DELIVERED');

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}

class MemoReturnOfficeJewelleryResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeJewelleryItem> result;

  const MemoReturnOfficeJewelleryResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory MemoReturnOfficeJewelleryResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return MemoReturnOfficeJewelleryResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>?)
          ?.map(
            (e) => MemoReturnOfficeJewelleryItem.fromJson(
          e as Map<String, dynamic>,
        ),
      )
          .toList() ??
          [],
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}
