
String _s(dynamic value) => value?.toString() ?? '';

int _i(dynamic value) => int.tryParse(value?.toString() ?? '') ?? 0;

double _d(dynamic value) =>
    double.tryParse(value?.toString() ?? '') ?? 0.0;

class InvoiceReturnOfficeMixDetailResponse {
  final String message;
  final String error;
  final List<InvoiceReturnOfficeMixDetailItem> result;
  final bool isSessionExpire;
  final bool isSuccess;
  final String statusCode;

  const InvoiceReturnOfficeMixDetailResponse({
    required this.message,
    required this.error,
    required this.result,
    required this.isSessionExpire,
    required this.isSuccess,
    required this.statusCode,
  });

  factory InvoiceReturnOfficeMixDetailResponse.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeMixDetailResponse(
      message: _s(json['Message']),
      error: _s(json['Error']),
      result: (json['Result'] as List<dynamic>? ?? [])
          .map((e) => InvoiceReturnOfficeMixDetailItem.fromJson(
        e as Map<String, dynamic>,
      ))
          .toList(),
      isSessionExpire: json['IsSessionExpire'] ?? false,
      isSuccess: json['IsSuccess'] ?? false,
      statusCode: _s(json['StatusCode']),
    );
  }

  bool get isListSuccess => error.trim().isEmpty;
}

class InvoiceReturnOfficeMixDetailItem {
  final int returnId;
  final int id;
  final String invoiceNo;
  final String returnDate;
  final String saleRetnDate;
  final int paymentDueDays;
  final String paymentDueDate;
  final String branchName;
  final String partyName;
  final int partyId;
  final int packetId;
  final String packetName;
  final String itemDescription;
  final String size;
  final String shape;
  final String color;
  final String shade;
  final String clarity;
  final int pcs;
  final double cts;
  final double pricePerCts;
  final double totalAmount;
  final double totalAmountInr;
  final double finalAmt;
  final int billTypeId;
  final double taxAmt;
  final String currencyName;
  final double convertBy;
  final double usdRate;
  final double finalAmtInr;
  final String entryBy;
  final String updateBy;
  final int? mCutId;
  final String cut;
  final int? mCategoryId;
  final String category;
  final int? mDiamondTypeId;
  final String diamondType;
  final int? mLocationId;
  final String location;
  final String image;
  final String video;
  final String growthType;
  final String entryDate;
  final String updateDate;
  final double minRate;
  final double maxRate;
  final double minAmt;
  final double maxAmt;
  final double minPer;
  final double maxPer;
  final String voucherName;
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
  final String shippingName;
  final String shippingAddress;
  final String shippingAddress2;
  final String shippCountry;
  final String shippCity;
  final String shippState;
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
  final String remark;
  final String invRemark;
  final String isAmtRounding;
  final String isTaxRounding;
  final double packetCostAmt;
  final double packetCostRate;
  final String entryTime;
  final String updateTime;
  final String partyCountry;
  final String saleInvoiceNo;
  final String saleInvoiceDate;
  final String saleInvoiceBillNo;

  const InvoiceReturnOfficeMixDetailItem({
    required this.returnId,
    required this.id,
    required this.invoiceNo,
    required this.returnDate,
    required this.saleRetnDate,
    required this.paymentDueDays,
    required this.paymentDueDate,
    required this.branchName,
    required this.partyName,
    required this.partyId,
    required this.packetId,
    required this.packetName,
    required this.itemDescription,
    required this.size,
    required this.shape,
    required this.color,
    required this.shade,
    required this.clarity,
    required this.pcs,
    required this.cts,
    required this.pricePerCts,
    required this.totalAmount,
    required this.totalAmountInr,
    required this.finalAmt,
    required this.billTypeId,
    required this.taxAmt,
    required this.currencyName,
    required this.convertBy,
    required this.usdRate,
    required this.finalAmtInr,
    required this.entryBy,
    required this.updateBy,
    required this.mCutId,
    required this.cut,
    required this.mCategoryId,
    required this.category,
    required this.mDiamondTypeId,
    required this.diamondType,
    required this.mLocationId,
    required this.location,
    required this.image,
    required this.video,
    required this.growthType,
    required this.entryDate,
    required this.updateDate,
    required this.minRate,
    required this.maxRate,
    required this.minAmt,
    required this.maxAmt,
    required this.minPer,
    required this.maxPer,
    required this.voucherName,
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
    required this.shippingName,
    required this.shippingAddress,
    required this.shippingAddress2,
    required this.shippCountry,
    required this.shippCity,
    required this.shippState,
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
    required this.remark,
    required this.invRemark,
    required this.isAmtRounding,
    required this.isTaxRounding,
    required this.packetCostAmt,
    required this.packetCostRate,
    required this.entryTime,
    required this.updateTime,
    required this.partyCountry,
    required this.saleInvoiceNo,
    required this.saleInvoiceDate,
    required this.saleInvoiceBillNo,
  });

  factory InvoiceReturnOfficeMixDetailItem.fromJson(
      Map<String, dynamic> json,
      ) {
    return InvoiceReturnOfficeMixDetailItem(
      returnId: _i(json['Return_ID']),
      id: _i(json['ID']),
      invoiceNo: _s(json['InvoiceNo']),
      returnDate: _s(json['Return_Date']),
      saleRetnDate: _s(json['SaleRetnDate']),
      paymentDueDays: _i(json['Payment_Due_Days']),
      paymentDueDate: _s(json['Payment_Due_Date']),
      branchName: _s(json['Branch_Name']),
      partyName: _s(json['Party_Name']),
      partyId: _i(json['Party_ID']),
      packetId: _i(json['Packet_ID']),
      packetName: _s(json['Packet_Name']),
      itemDescription: _s(json['Item_Description']),
      size: _s(json['Size']),
      shape: _s(json['Shape']),
      color: _s(json['Color']),
      shade: _s(json['Shade']),
      clarity: _s(json['Clarity']),
      pcs: _i(json['Pcs']),
      cts: _d(json['Cts']),
      pricePerCts: _d(json['Price_Per_Cts']),
      totalAmount: _d(json['Total_Amount']),
      totalAmountInr: _d(json['Total_Amount_INR']),
      finalAmt: _d(json['Final_Amt']),
      billTypeId: _i(json['BillType_Id']),
      taxAmt: _d(json['Tax_Amt']),
      currencyName: _s(json['Currency_Name']),
      convertBy: _d(json['Convert_By']),
      usdRate: _d(json['Usd_Rate']),
      finalAmtInr: _d(json['Final_Amt_Inr']),
      entryBy: _s(json['Entry_By']),
      updateBy: _s(json['Update_By']),
      mCutId: json['M_Cut_ID'] == null ? null : _i(json['M_Cut_ID']),
      cut: _s(json['Cut']),
      mCategoryId: json['M_Category_ID'] == null
          ? null
          : _i(json['M_Category_ID']),
      category: _s(json['Category']),
      mDiamondTypeId: json['M_Diamond_Type_ID'] == null
          ? null
          : _i(json['M_Diamond_Type_ID']),
      diamondType: _s(json['Diamond_Type']),
      mLocationId: json['M_Location_ID'] == null
          ? null
          : _i(json['M_Location_ID']),
      location: _s(json['Location']),
      image: _s(json['Image']),
      video: _s(json['Video']),
      growthType: _s(json['Growth_Type']),
      entryDate: _s(json['Entry_Date']),
      updateDate: _s(json['Update_Date']),
      minRate: _d(json['Min_Rate']),
      maxRate: _d(json['Max_Rate']),
      minAmt: _d(json['Min_Amt']),
      maxAmt: _d(json['Max_Amt']),
      minPer: _d(json['Min_Per']),
      maxPer: _d(json['Max_Per']),
      voucherName: _s(json['Voucher_Name']),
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
      shippingName: _s(json['ShippingName']),
      shippingAddress: _s(json['ShippingAddress']),
      shippingAddress2: _s(json['ShippingAddress2']),
      shippCountry: _s(json['Shipp_country']),
      shippCity: _s(json['Shipp_City']),
      shippState: _s(json['Shipp_State']),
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
      remark: _s(json['Remark']),
      invRemark: _s(json['Inv_Remark']),
      isAmtRounding: _s(json['IsAmtRoundng']),
      isTaxRounding: _s(json['IsTaxRounding']),
      packetCostAmt: _d(json['PacketCostAmt']),
      packetCostRate: _d(json['PacketCostRate']),
      entryTime: _s(json['Entry_Time']),
      updateTime: _s(json['Update_Time']),
      partyCountry: _s(json['Party_Country']),
      saleInvoiceNo: _s(json['Sale_Invoice_No']),
      saleInvoiceDate: _s(json['SaleInvoice_Date']),
      saleInvoiceBillNo: _s(json['Sale_Invoice_BillNo']),
    );
  }
}
