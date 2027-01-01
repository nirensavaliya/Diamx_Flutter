
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _d(dynamic value) =>
    double.tryParse(value?.toString() ?? '') ?? 0.0;

bool _b(dynamic value) {
  if (value is bool) return value;
  return value?.toString().toLowerCase() == 'true';
}

class InvoiceReturnOfficeMixResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeMixItem> result;

  const InvoiceReturnOfficeMixResponse({
    required this.message,
    required this.error,
    required this.result,
  });

  factory InvoiceReturnOfficeMixResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeMixResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>? ?? [])
          .map((e) => InvoiceReturnOfficeMixItem.fromJson(
        e as Map<String, dynamic>,
      ))
          .toList(),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeMixItem {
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
  final String isAmtRounding;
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

  const InvoiceReturnOfficeMixItem({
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
    required this.isAmtRounding,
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

  factory InvoiceReturnOfficeMixItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeMixItem(
      returnId: _i(json['Return_ID']),
      invoiceNo: _s(json['InvoiceNo']),
      returnDate: _s(json['Returndate']),
      salesReturnDate: _s(json['SalesReturnDate']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      partyId: _i(json['Party_ID']),
      currencyName: _s(json['Currency_Name']),
      convertBy: _d(json['Convert_By']),
      totalPcs: _i(json['Total_Pcs']),
      totalCts: _d(json['Total_Cts']),
      totalAmt: _d(json['Total_Amt']),
      pricePerCts: _d(json['Price_Per_Cts']),
      grossAmt: _d(json['Gross_Amt']),
      netAmt: _d(json['Net_Amt']),
      afterCurrencyValue: _d(json['AfterCurrencyValue']),
      voucherName: _s(json['Voucher_Name']),
      usdRate: _d(json['Usd_Rate']),
      inNo: _s(json['InNo']),
      billType: _s(json['BillType']),
      billTypeId: _i(json['BillType_Id']),
      remark: _s(json['Remark']),
      paymentDueDays: _i(json['Payment_Due_Days']),
      paymentDueDate: _s(json['Payment_Due_Date']),
      taxAmt: _d(json['Tax_Amt']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      partyEmailId: _s(json['PartyEmailID']),
      mailTelephoneNo: _s(json['Mail_Telephone_No']),
      mailEmailId: _s(json['Mail_Email_Id']),
      partyKyc: _s(json['Party_KYC']),
      entryDate: _s(json['Entry_Date']),
      updateDate: _s(json['Update_Date']),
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
      preCarriage: _s(json['Pre_Carriage']),
      placeOfReceipt: _s(json['Place_Of_Receipt']),
      payBankLedger: _s(json['PayBank_Ledger']),
      vesselType: _s(json['Vessel_type']),
      vesselNo: _s(json['Vessel_No']),
      portOfLoading: _s(json['Port_Of_Loading']),
      portDischarge: _s(json['Port_Discharge']),
      finalDestination: _s(json['Final_Destination']),
      preInsuredBy: _s(json['PreInsuredBy']),
      eInvoiceAckNo: _s(json['E_Invoice_Ack_No']),
      eInvoiceAckDate: _s(json['E_Invoice_Ack_Date']),
      eInvoiceIrnNo: _s(json['E_Invoice_IRN_No']),
      eInvoiceQrCode: _s(json['E_Invoice_QR_Code']),
      eInvoiceDate: _s(json['E_Invoice_Date']),
      eInvoiceStatus: _s(json['E_Invoice_Status']),
      eInvoiceBy: _s(json['E_Invoice_By']),
      eInvoiceCancelDate: _s(json['E_Invoice_Cancel_Date']),
      eInvoiceCancelBy: _s(json['E_Invoice_Cancel_By']),
      invRemark: _s(json['Inv_Remark']),
      minRate: _d(json['Min_Rate']),
      minAmt: _d(json['Min_Amt']),
      minPer: _d(json['Min_Per']),
      maxRate: _d(json['Max_Rate']),
      maxAmt: _d(json['Max_Amt']),
      maxPer: _d(json['Max_Per']),
      isAmtRounding: _s(json['IsAmtRoundng']),
      isTaxRounding: _s(json['IsTaxRounding']),
      entryTime: _s(json['Entry_Time']),
      updateTime: _s(json['Update_Time']),
      partyCountry: _s(json['Party_Country']),
      deliverAssignBy: _s(json['Deliver_Assign_By']),
      deliverBy: _s(json['Deliver_By']),
      deliverDate: _s(json['Deliver_Date']),
      deliverIp: _s(json['Deliver_IP']),
      isDelivered: _b(json['Is_Delivered']),
      deliveredDate: _s(json['Delivered_Date']),
      receivePartyName: _s(json['Receive_Party_Name']),
      receivePartyMobileNo: _s(json['Receive_Party_MobileNo']),
      receiveDate: _s(json['Receive_Date']),
    );
  }

  // Delivery status
  bool get isDeliveryCompleted => isDelivered;

  String get statusLabel => isDelivered ? 'Delivered' : 'Pending';
}
