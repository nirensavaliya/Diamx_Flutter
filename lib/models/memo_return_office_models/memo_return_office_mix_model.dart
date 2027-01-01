
double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

String _s(dynamic value) => value?.toString() ?? '';

bool _b(dynamic value) => value == true;

class MemoReturnOfficeMixResponse {
  final String message;
  final String error;
  final List<MemoReturnOfficeMixItem> result;

  MemoReturnOfficeMixResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory MemoReturnOfficeMixResponse.fromJson(Map<String, dynamic> json) {
    return MemoReturnOfficeMixResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => MemoReturnOfficeMixItem.fromJson(e))
          .toList(),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class MemoReturnOfficeMixItem {
  final int memoId;
  final String memoNo;
  final String memoDate;
  final String searchMemoDate;
  final String branchName;
  final String partyName;
  final int partyId;
  final String currencyName;
  final double convertBy;
  final int totalPcs;
  final double totalCarat;
  final double totalAmt;
  final double pricePerCts;
  final double averagePrice;
  final double afterCurrencyValue;
  final String voucherName;
  final double avgDiscount;
  final String partyEmailId;
  final double memoUsdRate;
  final String entryBy;
  final String updateBy;
  final String returnStatus;
  final String partyKyc;
  final String entryDate;
  final String updateDate;
  final String remark;
  final double minRate;
  final double maxRate;
  final double minAmt;
  final double maxAmt;
  final double minPer;
  final double maxPer;
  final String billType;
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
  final String shipingName;
  final String shippingAddress;
  final String shippingAddress2;
  final String shippingCountry;
  final String shippingCity;
  final String shippingState;
  final String shippingPincode;
  final String shippingTelephoneNo;
  final String shippingEmailId;
  final String preCarriage;
  final String placeOfReceipt;
  final String payBankLedger;
  final String vesselType;
  final String vesselNo;
  final String portOfLoading;
  final String portDischarge;
  final String finalDestination;
  final String entryTime;
  final String updateTime;
  final String partyCountry;
  final bool isAttachment;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliverIp;
  final bool isDelivered;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  const MemoReturnOfficeMixItem({
    required this.memoId,
    required this.memoNo,
    required this.memoDate,
    required this.searchMemoDate,
    required this.branchName,
    required this.partyName,
    required this.partyId,
    required this.currencyName,
    required this.convertBy,
    required this.totalPcs,
    required this.totalCarat,
    required this.totalAmt,
    required this.pricePerCts,
    required this.averagePrice,
    required this.afterCurrencyValue,
    required this.voucherName,
    required this.avgDiscount,
    required this.partyEmailId,
    required this.memoUsdRate,
    required this.entryBy,
    required this.updateBy,
    required this.returnStatus,
    required this.partyKyc,
    required this.entryDate,
    required this.updateDate,
    required this.remark,
    required this.minRate,
    required this.maxRate,
    required this.minAmt,
    required this.maxAmt,
    required this.minPer,
    required this.maxPer,
    required this.billType,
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
    required this.shipingName,
    required this.shippingAddress,
    required this.shippingAddress2,
    required this.shippingCountry,
    required this.shippingCity,
    required this.shippingState,
    required this.shippingPincode,
    required this.shippingTelephoneNo,
    required this.shippingEmailId,
    required this.preCarriage,
    required this.placeOfReceipt,
    required this.payBankLedger,
    required this.vesselType,
    required this.vesselNo,
    required this.portOfLoading,
    required this.portDischarge,
    required this.finalDestination,
    required this.entryTime,
    required this.updateTime,
    required this.partyCountry,
    required this.isAttachment,
    required this.deliverAssignBy,
    required this.deliverBy,
    required this.deliverDate,
    required this.deliverIp,
    required this.isDelivered,
    required this.deliveredDate,
    required this.deliveredStatus,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

  factory MemoReturnOfficeMixItem.fromJson(Map<String, dynamic> json) {
    return MemoReturnOfficeMixItem(
      memoId: _i(json['Memo_ID']),
      memoNo: _s(json['Memo_No']),
      memoDate: _s(json['Memo_Date']),
      searchMemoDate: _s(json['SearchMemoDate']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      partyId: _i(json['Party_ID']),
      currencyName: _s(json['Currency_Name']),
      convertBy: _d(json['Convert_By']),
      totalPcs: _i(json['Total_Pcs']),
      totalCarat: _d(json['Total_Carat']),
      totalAmt: _d(json['Total_Amt']),
      pricePerCts: _d(json['Price_Per_Cts']),
      averagePrice: _d(json['Average_Price']),
      afterCurrencyValue: _d(json['AfterCurrencyValue']),
      voucherName: _s(json['Voucher_Name']),
      avgDiscount: _d(json['Avg_Discount']),
      partyEmailId: _s(json['PartyEmailID']),
      memoUsdRate: _d(json['Memo_USD_Rate']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      returnStatus: _s(json['Return_Status']),
      partyKyc: _s(json['Party_KYC']),
      entryDate: _s(json['Entry_Date']),
      updateDate: _s(json['Update_Date']),
      remark: _s(json['Remark']),
      minRate: _d(json['Min_Rate']),
      maxRate: _d(json['Max_Rate']),
      minAmt: _d(json['Min_Amt']),
      maxAmt: _d(json['Max_Amt']),
      minPer: _d(json['Min_Per']),
      maxPer: _d(json['Max_Per']),
      billType: _s(json['BillType']),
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
      shipingName: _s(json['ShipingName']),
      shippingAddress: _s(json['ShippingAddress']),
      shippingAddress2: _s(json['ShippingAddress2']),
      shippingCountry: _s(json['ShippingCountry']),
      shippingCity: _s(json['ShippingCity']),
      shippingState: _s(json['ShippingState']),
      shippingPincode: _s(json['ShippingPincode']),
      shippingTelephoneNo: _s(json['ShippingTelephone_No']),
      shippingEmailId: _s(json['ShippingEmail_ID']),
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      payBankLedger: _s(json['PayBank_Ledger']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      entryTime: _s(json['Entry_Time']),
      updateTime: _s(json['Update_Time']),
      partyCountry: _s(json['Party_Country']),
      isAttachment: _b(json['Is_Attachment']),
      deliverAssignBy: _s(json['Deliver_Assign_By']),
      deliverBy: _s(json['Deliver_By']),
      deliverDate: _s(json['Deliver_Date']),
      deliverIp: _s(json['Deliver_IP']),
      isDelivered: _b(json['Is_Delivered']),
      deliveredDate: _s(json['Delivered_Date']),
      deliveredStatus: _s(json['Delivered_Status']),
      receivePartyName: _s(json['Receive_Party_Name']),
      receivePartyMobileNo: _s(json['Receive_Party_MobileNo']),
      receiveDate: _s(json['Receive_Date']),
    );
  }

  bool get isDeliveryCompleted =>
      deliveredStatus.trim().toUpperCase() == 'DELIVERED';

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
