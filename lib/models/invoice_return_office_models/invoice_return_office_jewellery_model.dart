
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => (value as num?)?.toInt() ?? 0;

double _d(dynamic value) => (value as num?)?.toDouble() ?? 0.0;

class InvoiceReturnOfficeJewelleryResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeJewelleryItem> result;

  const InvoiceReturnOfficeJewelleryResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory InvoiceReturnOfficeJewelleryResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeJewelleryResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List? ?? [])
          .map((e) => InvoiceReturnOfficeJewelleryItem.fromJson(e))
          .toList(),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeJewelleryItem {
  final int saleReturnInvoiceId;
  final String saleReturnInvoiceNo;
  final String saleReturnDate;
  final int returnPcs;
  final double returnCts;
  final double returnRate;
  final double returnAmt;
  final double diamondCts;
  final double diamondRate;
  final double diamondAmt;
  final double returnMetalAmt;
  final double returnOtherMetalAmt;
  final int returnDiamondPcs;
  final String deliveryType;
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

  const InvoiceReturnOfficeJewelleryItem({
    required this.saleReturnInvoiceId,
    required this.saleReturnInvoiceNo,
    required this.saleReturnDate,
    required this.returnPcs,
    required this.returnCts,
    required this.returnRate,
    required this.returnAmt,
    required this.diamondCts,
    required this.diamondRate,
    required this.diamondAmt,
    required this.returnMetalAmt,
    required this.returnOtherMetalAmt,
    required this.returnDiamondPcs,
    required this.deliveryType,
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

  factory InvoiceReturnOfficeJewelleryItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeJewelleryItem(
      saleReturnInvoiceId: _i(json['Sale_Return_Invoice_ID']),
      saleReturnInvoiceNo: _s(json['Sale_Return_Invoice_No']),
      saleReturnDate: _s(json['Sale_Returndate']),
      returnPcs: _i(json['ReturnPcs']),
      returnCts: _d(json['ReturnCts']),
      returnRate: _d(json['ReturnRate']),
      returnAmt: _d(json['Return_Amt']),
      diamondCts: _d(json['Diamond_Cts']),
      diamondRate: _d(json['Diamond_Rate']),
      diamondAmt: _d(json['Diamond_Amt']),
      returnMetalAmt: _d(json['Return_Metal_Amt']),
      returnOtherMetalAmt: _d(json['Return_OtherMetal_Amt']),
      returnDiamondPcs: _i(json['Return_Diamond_Pcs']),
      deliveryType: _s(json['Delivery_Type']),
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
      deliveredStatus.trim().toUpperCase() == 'DELIVERED';

  String get statusLabel {
    final raw = deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }
}
