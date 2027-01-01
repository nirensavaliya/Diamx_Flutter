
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

class InvoiceReturnMixItem {
  const InvoiceReturnMixItem({
    required this.returnId,
    required this.invoiceNo,
    required this.returnDate,
    required this.salesReturnDate,
    required this.branchName,
    required this.partyName,
    required this.partyId,
    required this.currencyName,
    required this.convertBy,
    required this.totalPcs,
    required this.totalCts,
    required this.totalAmt,
    required this.pricePerCts,
    required this.grossAmt,
    required this.netAmt,
    required this.afterCurrencyValue,
    required this.voucherName,
    required this.usdRate,
    required this.inNo,
    required this.billType,
    required this.billTypeId,
    required this.remark,
    required this.paymentDueDays,
    required this.paymentDueDate,
    required this.taxAmt,
    required this.entryBy,
    required this.updateBy,
    required this.partyEmailId,
    required this.mailTelephoneNo,
    required this.mailEmailId,
    required this.partyKyc,
    required this.entryDate,
    required this.updateDate,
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
    required this.preCarriage,
    required this.placeOfReceipt,
    required this.payBankLedger,
    required this.vesselType,
    required this.vesselNo,
    required this.portOfLoading,
    required this.portDischarge,
    required this.finalDestination,
    required this.preInsuredBy,
    required this.eInvoiceAckNo,
    required this.eInvoiceAckDate,
    required this.eInvoiceIrnNo,
    required this.eInvoiceQrCode,
    required this.eInvoiceDate,
    required this.eInvoiceStatus,
    required this.eInvoiceBy,
    required this.eInvoiceCancelDate,
    required this.eInvoiceCancelBy,
    required this.invRemark,
    required this.minRate,
    required this.minAmt,
    required this.minPer,
    required this.maxRate,
    required this.maxAmt,
    required this.maxPer,
    required this.isAmtRoundng,
    required this.isTaxRounding,
    required this.entryTime,
    required this.updateTime,
    required this.partyCountry,
    required this.deliverAssignBy,
    required this.deliverBy,
    required this.deliverDate,
    required this.deliverIp,
    required this.isDelivered,
    required this.deliveredDate,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    required this.receiveDate,
  });

  final int returnId;
  final String invoiceNo;
  final String returnDate;
  final String salesReturnDate;
  final String branchName;
  final String partyName;
  final int partyId;
  final String currencyName;
  final double convertBy;
  final int totalPcs;
  final double totalCts;
  final double totalAmt;
  final double pricePerCts;
  final double grossAmt;
  final double netAmt;
  final double afterCurrencyValue;
  final String voucherName;
  final double usdRate;
  final String inNo;
  final String billType;
  final int billTypeId;
  final String remark;
  final int paymentDueDays;
  final String paymentDueDate;
  final double taxAmt;
  final String entryBy;
  final String updateBy;
  final String partyEmailId;
  final String mailTelephoneNo;
  final String mailEmailId;
  final String partyKyc;
  final String entryDate;
  final String updateDate;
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
  final String preCarriage;
  final String placeOfReceipt;
  final String payBankLedger;
  final String vesselType;
  final String vesselNo;
  final String portOfLoading;
  final String portDischarge;
  final String finalDestination;
  final String preInsuredBy;
  final String eInvoiceAckNo;
  final String eInvoiceAckDate;
  final String eInvoiceIrnNo;
  final String eInvoiceQrCode;
  final String eInvoiceDate;
  final String eInvoiceStatus;
  final String eInvoiceBy;
  final String eInvoiceCancelDate;
  final String eInvoiceCancelBy;
  final String invRemark;
  final double minRate;
  final double minAmt;
  final double minPer;
  final double maxRate;
  final double maxAmt;
  final double maxPer;
  final String isAmtRoundng;
  final String isTaxRounding;
  final String entryTime;
  final String updateTime;
  final String partyCountry;
  final String deliverAssignBy;
  final String deliverBy;
  final String deliverDate;
  final String deliverIp;
  final bool isDelivered;
  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  factory InvoiceReturnMixItem.fromJson(Map<String, dynamic> j) {
    return InvoiceReturnMixItem(
      returnId: _i(j['Return_ID']),
      invoiceNo: _s(j['InvoiceNo']),
      returnDate: _s(j['Returndate']),
      salesReturnDate: _s(j['SalesReturnDate']),
      branchName: _s(j['Branch_Name']),
      partyName: _s(j['Party_Name']),
      partyId: _i(j['Party_ID']),
      currencyName: _s(j['Currency_Name']),
      convertBy: _d(j['Convert_By']),
      totalPcs: _i(j['Total_Pcs']),
      totalCts: _d(j['Total_Cts']),
      totalAmt: _d(j['Total_Amt']),
      pricePerCts: _d(j['Price_Per_Cts']),
      grossAmt: _d(j['Gross_Amt']),
      netAmt: _d(j['Net_Amt']),
      afterCurrencyValue: _d(j['AfterCurrencyValue']),
      voucherName: _s(j['Voucher_Name']),
      usdRate: _d(j['Usd_Rate']),
      inNo: _s(j['InNo']),
      billType: _s(j['BillType']),
      billTypeId: _i(j['BillType_Id']),
      remark: _s(j['Remark']),
      paymentDueDays: _i(j['Payment_Due_Days']),
      paymentDueDate: _s(j['Payment_Due_Date']),
      taxAmt: _d(j['Tax_Amt']),
      entryBy: _s(j['Entry_By']),
      updateBy: _s(j['Update_By']),
      partyEmailId: _s(j['PartyEmailID']),
      mailTelephoneNo: _phone(j['Mail_Telephone_No']),
      mailEmailId: _s(j['Mail_Email_Id']),
      partyKyc: _s(j['Party_KYC']),
      entryDate: _s(j['Entry_Date']),
      updateDate: _s(j['Update_Date']),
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
      preCarriage: _s(j['Pre_Carriage']),
      placeOfReceipt: _s(j['Place_Of_Receipt']),
      payBankLedger: _s(j['PayBank_Ledger']),
      vesselType: _s(j['Vessel_type']),
      vesselNo: _s(j['Vessel_No']),
      portOfLoading: _s(j['Port_Of_Loading']),
      portDischarge: _s(j['Port_Discharge']),
      finalDestination: _s(j['Final_Destination']),
      preInsuredBy: _s(j['PreInsuredBy']),
      eInvoiceAckNo: _s(j['E_Invoice_Ack_No']),
      eInvoiceAckDate: _s(j['E_Invoice_Ack_Date']),
      eInvoiceIrnNo: _s(j['E_Invoice_IRN_No']),
      eInvoiceQrCode: _s(j['E_Invoice_QR_Code']),
      eInvoiceDate: _s(j['E_Invoice_Date']),
      eInvoiceStatus: _s(j['E_Invoice_Status']),
      eInvoiceBy: _s(j['E_Invoice_By']),
      eInvoiceCancelDate: _s(j['E_Invoice_Cancel_Date']),
      eInvoiceCancelBy: _s(j['E_Invoice_Cancel_By']),
      invRemark: _s(j['Inv_Remark']),
      minRate: _d(j['Min_Rate']),
      minAmt: _d(j['Min_Amt']),
      minPer: _d(j['Min_Per']),
      maxRate: _d(j['Max_Rate']),
      maxAmt: _d(j['Max_Amt']),
      maxPer: _d(j['Max_Per']),
      isAmtRoundng: _s(j['IsAmtRoundng']),
      isTaxRounding: _s(j['IsTaxRounding']),
      entryTime: _s(j['Entry_Time']),
      updateTime: _s(j['Update_Time']),
      partyCountry: _s(j['Party_Country']),
      deliverAssignBy: _s(j['Deliver_Assign_By']),
      deliverBy: _s(j['Deliver_By']),
      deliverDate: _s(j['Deliver_Date']),
      deliverIp: _s(j['Deliver_IP']),
      isDelivered: _b(j['Is_Delivered']),
      deliveredDate: _s(j['Delivered_Date']),
      receivePartyName: _s(j['Receive_Party_Name']),
      receivePartyMobileNo: _phone(j['Receive_Party_MobileNo']),
      receiveDate: _s(j['Receive_Date']),
    );
  }

  String get statusLabel => isDelivered ? 'Delivered' : 'Pending';
}

class InvoiceReturnMixResponse {
  const InvoiceReturnMixResponse({
    required this.message,
    required this.error,
    required this.rows,
  });

  final String message;
  final String error;
  final List<InvoiceReturnMixItem> rows;

  bool get isListSuccess => error.trim().isEmpty;

  factory InvoiceReturnMixResponse.fromJson(Map<String, dynamic> json) {
    final result = json['Result'];

    return InvoiceReturnMixResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      rows: result is List
          ? result
          .whereType<Map>()
          .map(
            (e) => InvoiceReturnMixItem.fromJson(
          Map<String, dynamic>.from(e),
        ),
      )
          .toList()
          : const [],
    );
  }
}
