
double _d(dynamic v) =>
    v is num ? v.toDouble() : double.tryParse('${v ?? ''}') ?? 0;

int _i(dynamic v) =>
    v is num ? v.toInt() : int.tryParse('${v ?? ''}') ?? 0;

String _s(dynamic v) =>
    v == null || '$v'.trim().toLowerCase() == 'null'
        ? ''
        : '$v'.trim();

String _phone(dynamic v) => _s(v) == '0' ? '' : _s(v);

bool _b(dynamic v) =>
    v is bool
        ? v
        : const ['true', '1', 'yes'].contains(_s(v).toLowerCase());

class InvoiceReturnJewelleryItem {
  const InvoiceReturnJewelleryItem({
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

  factory InvoiceReturnJewelleryItem.fromJson(Map<String, dynamic> j) {
    return InvoiceReturnJewelleryItem(
      saleReturnInvoiceId: _i(j['Sale_Return_Invoice_ID']),
      saleReturnInvoiceNo: _s(j['Sale_Return_Invoice_No']),
      saleReturnDate: _s(j['Sale_Returndate']),
      returnPcs: _i(j['ReturnPcs']),
      returnCts: _d(j['ReturnCts']),
      returnRate: _d(j['ReturnRate']),
      returnAmt: _d(j['Return_Amt']),
      diamondCts: _d(j['Diamond_Cts']),
      diamondRate: _d(j['Diamond_Rate']),
      diamondAmt: _d(j['Diamond_Amt']),
      returnMetalAmt: _d(j['Return_Metal_Amt']),
      returnOtherMetalAmt: _d(j['Return_OtherMetal_Amt']),
      returnDiamondPcs: _i(j['Return_Diamond_Pcs']),
      deliveryType: _s(j['Delivery_Type']),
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
      receivePartyMobileNo: _phone(j['Receive_Party_MobileNo']),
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

class InvoiceReturnJewelleryResponse {
  const InvoiceReturnJewelleryResponse({
    required this.message,
    required this.error,
    required this.rows,
  });

  final String message;
  final String error;
  final List<InvoiceReturnJewelleryItem> rows;

  bool get isListSuccess => error.trim().isEmpty;

  factory InvoiceReturnJewelleryResponse.fromJson(
      Map<String, dynamic> json) {
    final result = json['Result'];

    return InvoiceReturnJewelleryResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map(
            (e) => InvoiceReturnJewelleryItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
          : const [],
    );
  }
}
