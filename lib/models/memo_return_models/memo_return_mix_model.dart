double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;
int _i(dynamic v) => v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;
String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null' ? '' : '$v'.trim();
String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);
bool _b(dynamic v) =>
    v is bool ? v : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class MemoReturnMixItem {
  const MemoReturnMixItem({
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
    required this.isDeliveredFlag,
    required this.deliveredDate,
    required this.deliveredStatus,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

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
  final bool isDeliveredFlag;
  final String deliveredDate;
  final String deliveredStatus;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  factory MemoReturnMixItem.fromJson(Map<String, dynamic> j) {
    return MemoReturnMixItem(
      memoId: _i(j['Memo_ID']),
      memoNo: _s(j['Memo_No']),
      memoDate: _s(j['Memo_Date']),
      searchMemoDate: _s(j['SearchMemoDate']),
      branchName: _s(j['Branch_Name']),
      partyName: _s(j['Party_Name']),
      partyId: _i(j['Party_ID']),
      currencyName: _s(j['Currency_Name']),
      convertBy: _d(j['Convert_By']),
      totalPcs: _i(j['Total_Pcs']),
      totalCarat: _d(j['Total_Carat']),
      totalAmt: _d(j['Total_Amt']),
      pricePerCts: _d(j['Price_Per_Cts']),
      averagePrice: _d(j['Average_Price']),
      afterCurrencyValue: _d(j['AfterCurrencyValue']),
      voucherName: _s(j['Voucher_Name']),
      avgDiscount: _d(j['Avg_Discount']),
      partyEmailId: _s(j['PartyEmailID']),
      memoUsdRate: _d(j['Memo_USD_Rate']),
      entryBy: _s(j['Entry_By']),
      updateBy: _s(j['Update_By']),
      returnStatus: _s(j['Return_Status']),
      partyKyc: _s(j['Party_KYC']),
      entryDate: _s(j['Entry_Date']),
      updateDate: _s(j['Update_Date']),
      remark: _s(j['Remark']),
      minRate: _d(j['Min_Rate']),
      maxRate: _d(j['Max_Rate']),
      minAmt: _d(j['Min_Amt']),
      maxAmt: _d(j['Max_Amt']),
      minPer: _d(j['Min_Per']),
      maxPer: _d(j['Max_Per']),
      billType: _s(j['BillType']),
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
      shipingName: _s(j['ShipingName']),
      shippingAddress: _s(j['ShippingAddress']),
      shippingAddress2: _s(j['ShippingAddress2']),
      shippingCountry: _s(j['ShippingCountry']),
      shippingCity: _s(j['ShippingCity']),
      shippingState: _s(j['ShippingState']),
      shippingPincode: _s(j['ShippingPincode']),
      shippingTelephoneNo: _phone(j['ShippingTelephone_No']),
      shippingEmailId: _s(j['ShippingEmail_ID']),
      preCarriage: _s(j['Pre_Carriage']),
      placeOfReceipt: _s(j['Place_Of_Receipt']),
      payBankLedger: _s(j['PayBank_Ledger']),
      vesselType: _s(j['Vessel_type']),
      vesselNo: _s(j['Vessel_No']),
      portOfLoading: _s(j['Port_Of_Loading']),
      portDischarge: _s(j['Port_Discharge']),
      finalDestination: _s(j['Final_Destination']),
      entryTime: _s(j['Entry_Time']),
      updateTime: _s(j['Update_Time']),
      partyCountry: _s(j['Party_Country']),
      isAttachment: _b(j['Is_Attachment']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverBy: _s(j['Deliver_By']),
      deliverDate: _s(j['Deliver_Date']),
      deliverIp: _s(j['Deliver_IP']),
      isDeliveredFlag: _b(j['Is_Delivered']),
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

  String get money {
    final code = currencyName.trim().isEmpty ? 'USD' : currencyName.trim();
    final symbol = code.toUpperCase() == 'USD' ? '\$' : '$code ';
    return '$symbol${totalAmt.toStringAsFixed(2)}';
  }
}

class MemoReturnMixResponse {
  const MemoReturnMixResponse({
    required this.message,
    required this.error,
    required this.isSuccess,
    required this.rows,
  });

  final String message;
  final String error;
  final bool isSuccess;
  final List<MemoReturnMixItem> rows;

  bool get isListSuccess => isSuccess && error.trim().isEmpty;

  factory MemoReturnMixResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];
    return MemoReturnMixResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      isSuccess: _b(json['IsSuccess']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map((e) =>
          MemoReturnMixItem.fromJson(Map<String, dynamic>.from(e)))
          .toList()
          : const [],
    );
  }
}