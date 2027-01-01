class ApiConstants {
  static const String baseUrl = 'http://local.diamx.net/diamx-api/';
  // static const String baseUrl = 'http://diamxapp.diamx.net/diamx-api/';

  /// Confirm / validate product (client) id.
  static const String confirmProductId = 'confirm-product-id';
  /// Load branches for saved product id.
  static const String getAllBranch = 'get-all-branch';
  /// User login.
  static const String login = 'login';
  static const String getPartyList = 'get-party-list';
  static const String getPartyListFormWise = 'get-PartyList-Form-Wise';
  static const String logout = 'logout';

  /// Upload print / digital signature image.
  static const String savePrintUrlPath = 'save-Print-Url-Path';

  /// Get server print PDF URL for a transaction.
  static const String getPrintUrlPath = 'get-Print-Url-Path';

  /// Available print templates for a form (Memo Issue, etc.).
  static const String getPrintListDetail = 'get-Print-List-detail';

  /// Send delivery signature email for a transaction.
  static const String sendEmailSignature = 'send-email-signature';

  /// App general settings, including delivery mail send flag.
  static const String getGeneralSetting = 'get-general-setting';

  /// Memo issue summary / list (legacy).
  static const String getMemoIssueSummaryDetail = 'get-memo-issue-summary-detail';

  /// Memo issue delivery list / detail.
  static const String getMemoIssueDelivery = 'get-Memo-Issue-Delivery';

  /// Invoice summary / list (legacy).
  static const String getInvoiceSummaryDetail = 'get-invoice-summary-detail';

  /// Sale invoice delivery list / detail.\
  static const String getSaleInvoiceDelivery = 'get-Sale-Invoice-Delivery';
  static const String getUserPermission = 'get-User-Form-Wise-Permission';
  static const String getAdminMemoIssueSummary = 'get-memo-issue-summary';
  static const String getAdminMemoIssueDetail = 'get-memo-issue-detail';
  static const String getAdminSalesInvoiceSummary = 'get-sales-invoice-summary';
  static const String getAdminSalesInvoiceDetail = 'get-sales-invoice-detail';
  static const String getAdminHoldSummary = 'get-hold-summary';
  static const String getHoldDetail = 'get-hold-detail';
  static const String stockSearchGetData = 'stock-search-getdata';
  static const String getSearchStockDetails = 'get-Search-Stock-Details';
  static const String getJewelleryMemoIssueSummary = 'get-jewellery-memo-issue-summary';
  static const String getJewelleryMemoIssueDetail = 'get-jewellery-memo-issue-detail';
  static const String getJewellerySalesInvoiceSummary = 'get-jewellery-sales-invoice-summary';
  static const String getJewelleryHoldSummary = 'get-jewellery-hold-summary';
  static const String getJewelleryHoldDetail = 'get-jewellery-hold-detail';
  static const String getMixMemoIssueSummary = 'get-mix-memo-issue-summary';
  static const String getMixMemoIssueDetail = 'get-mix-memo-issue-detail';
  static const String getMixSalesInvoiceSummary = 'get-mix-sales-invoice-summary';
  static const String getMixSalesInvoiceDetail = 'get-mix-sales-invoice-detail';
  static const String getRoughMemoIssueSummary = 'get-rough-memo-issue-summary';
  static const String getRoughMemoIssueDetail = 'get-rough-memo-issue-detail';
  static const String getRoughSalesInvoiceSummary = 'get-rough-sales-invoice-summary';
  static const String getRoughSalesInvoiceDetail = 'get-rough-sales-invoice-detail';
  static const String getJewellerySalesInvoiceDetail = 'get-jewellery-sales-invoice-detail';
  static const String getDashboardStock = 'get-dashboard-stock';

  static const String getJewelleryMemoIssueDelivery = 'get-Jewellery-Memo-Issue-Delivery';
  static const String getMixMemoIssueDelivery = 'get-Mix-Memo-Issue-Delivery';
  static const String getRoughMemoIssueDelivery = 'get-Rough-Memo-Issue-Delivery';

  static const String getJewelleryInvoiceDelivery = 'get-Jewellery-Invoice-Delivery';
  static const String getMixInvoiceDelivery = 'get-Mix-Invoice-Delivery';
  static const String getRoughInvoiceDelivery = 'get-Rough-Invoice-Delivery';

//return
  static const String getMemoReturnDelivery = 'get-Memo-Return-Delivery';
  static const String getJewelleryMemoReturnDelivery = 'get-Jewellery-Memo-Return-Delivery';
  static const String getMixMemoReturnDelivery = 'get-Mix-Memo-Return-Delivery';
  static const String getRoughMemoReturnDelivery = 'get-Rough-Memo-Return-Delivery';
  static const String getSaleReturnDelivery = 'get-Sale-Return-Delivery';
  static const String getJewellerySaleReturnDelivery = 'get-Jewellery-Sale_Return-Delivery';
  static const String getMixInvoiceReturnDelivery = 'get-Mix-Invoice-Return-Delivery';
  static const String getRoughInvoiceReturnDelivery = 'get-Rough-Invoice-Return-Delivery';
  static const String jewelleryStockSearchGetData = 'jewellery-stock-search-getdata';
  static const String getJewelleryStockSearchDetails = 'get-jewellery-stock-search-details';
  static const String getJewelleryMasterDataList = 'jewellery-master-data-list';
  static const String getJewellerySubTypeList = 'jewellery-mastertypevalue-subtype-list';
  static const String getJewelleryCategoryList = 'jewellery-category-list';
  static const String getJewelleryMetalList = 'jewellery-base-metal-Purity-And-Color-Rate';
  static const String getBranchList = 'get-branch-list';
  static const String getMixMasterDataList = 'mix-master-data-list';
  static const String getMixSizeList = 'mix-size-list';
  static const String mixStockSearchGetData = 'mix-stock-search-getdata';


  /// Stock search filters ka live total count (Search button ka badge).
  static const String stockCount = 'stock-count';
  static const String verifyTwoFA = 'verify-TwoFA';
}
