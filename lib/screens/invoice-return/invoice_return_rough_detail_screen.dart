import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/memo_return_transaction_types..dart';
import '../../models/invoice_return_models/invoice_return_rough_detail_model.dart';
import '../../models/invoice_return_models/invoice_return_rough_model.dart';
import '../../providers/invoice_return_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_images.dart';
import '../../utills/app_toast.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/delivery_fit_text.dart';
import '../../widgets/delivery_info_dialog.dart';
import '../../widgets/delivery_list_mail_action.dart';
import '../../widgets/delivery_module_print.dart';
import '../../widgets/mix_rough_delivery_detail_card.dart';

class InvoiceReturnRoughDetailScreen extends StatefulWidget {
  const InvoiceReturnRoughDetailScreen({super.key, required this.item});

  final InvoiceReturnRoughItem item;

  @override
  State<InvoiceReturnRoughDetailScreen> createState() =>
      _InvoiceReturnRoughDetailScreenState();
}

class _InvoiceReturnRoughDetailScreenState
    extends State<InvoiceReturnRoughDetailScreen> {
  bool _isLoading = true;
  String? _error;
  List<InvoiceReturnRoughDetailItem> _items = const [];
  bool _isPrintBusy = false;
  String _printBusyMessage = '';

  InvoiceReturnRoughItem get _item => widget.item;

  bool get _isDelivered =>
      _item.deliveredStatus.trim().toUpperCase().contains('DELIVERED');

  String get _statusLabel {
    final raw = _item.deliveredStatus.trim();
    if (raw.isEmpty) return '';
    return raw[0].toUpperCase() + raw.substring(1).toLowerCase();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final items = await context
          .read<SaleReturnProvider>()
          .loadRoughDetail(_item.salesReturnNo);
      if (!mounted) return;
      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Bad state: ', '');
        _isLoading = false;
      });
    }
  }

  Future<void> _onPrint() async {
    if (_isPrintBusy || _isLoading) return;
    if (_items.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: _error ?? 'No rough details available to print.',
        isSuccess: false,
      );
      return;
    }

    final printed = await runDeliveryModulePrint(
      context: context,
      formType: MemoReturnTransactionTypes.roughSales,
      transactionType: MemoReturnTransactionTypes.roughSales,
      tranId: _item.salesReturnId,
      transactionNo: _item.salesReturnNo,
      isMemo: false,
      showSignatureAction: statusPrintNeedsSignature(
        status: _item.deliveredStatus,
        deliveredStatusFilter:
            context.read<SaleReturnProvider>().selectedDeliveredStatus,
      ),
      onBusy: (busy, message) {
        if (!mounted) return;
        setState(() {
          _isPrintBusy = busy;
          _printBusyMessage = message;
        });
      },
    );
    if (printed && mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            toolbarHeight: 90,
            backgroundColor: AppColors.primaryDark,
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppColors.white,
            elevation: 0,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    AppColors.primaryLight,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -25,
                    top: -28,
                    child: Icon(
                      Icons.receipt_long_outlined,
                      color: AppColors.white.withValues(alpha: 0.08),
                      size: 125,
                    ),
                  ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Center(
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                ),
              ),
            ),
            titleSpacing: 12,
            title: Text(
              'Invoice Return Details',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: AppColors.white,
                fontSize: 19,
              ),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
            children: [
              _HeaderCard(
                item: _item,
                isDelivered: _isDelivered,
                statusLabel: _statusLabel,
              ),
              const SizedBox(height: 16),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    _error!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratMedium,
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                )
              else if (!_isLoading && _items.isEmpty)
                const Padding(
                  padding: EdgeInsets.only(top: 24),
                  child: Center(
                    child: Text('No rough sale return details found'),
                  ),
                )
              else if (!_isLoading)
                ..._items.map(
                  (item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: MixRoughDeliveryItemCard(
                      item: MixRoughDeliveryItemData(
                        packetName: item.packetNo,
                        shape: '',
                        size: '',
                        color: '',
                        clarity: '',
                        diamondType: '',
                        category: item.categoryName,
                        sievesName: item.sievesName,
                        pcs: item.pcs.toDouble(),
                        carat: item.cts,
                        rate: item.perCtsPrice,
                        finalAmt: item.totalAmt,
                      ),
                      showDiamondAndGrowth: true,
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: (_isLoading || _items.isEmpty)
              ? null
              : DeliveryPrintBottomBar(
                  label: 'PRINT SALE RETURN',
                  enabled: !_isPrintBusy && !_isLoading,
                  onPressed: _onPrint,
                ),
        ),
        if (_isLoading)
          const FullScreenLoader(message: 'Loading rough details...'),
        if (_isPrintBusy)
          FullScreenLoader(
            message: _printBusyMessage.isNotEmpty
                ? _printBusyMessage
                : 'Please wait...',
          ),
      ],
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({
    required this.item,
    required this.isDelivered,
    required this.statusLabel,
  });

  final InvoiceReturnRoughItem item;
  final bool isDelivered;
  final String statusLabel;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        isDelivered ? AppColors.success : AppColors.accentDark;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: statusColor.withValues(alpha: 0.22)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.055),
            blurRadius: 17,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(19),
        child: Stack(
          children: [
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 4, color: statusColor),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [AppColors.primary, AppColors.primaryDark],
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(9),
                          child: Image.asset(
                            AppImages.imgDiamond,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.partyName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              [
                                item.salesReturnNo,
                                if (item.salesReturnDate.isNotEmpty)
                                  item.salesReturnDate,
                              ].join(' · '),
                              style: TextStyle(
                                fontFamily: FontFamily.montserratMedium,
                                color: AppColors.textSecondary,
                                fontSize: 9.5,
                                letterSpacing: 0.3,
                              ),
                            ),
                            if (item.entryBy.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Entry By: ${item.entryBy}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratRegular,
                                  color: AppColors.textSecondary,
                                  fontSize: 9.5,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.11),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: statusColor.withValues(alpha: 0.18),
                          ),
                        ),
                        child: Text(
                          statusLabel,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            color: statusColor,
                            fontSize: 8.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      DeliveryInfoMailActions(
                        transactionId: item.salesReturnId,
                        transactionType: MemoReturnTransactionTypes.roughSales,
                        showMail: isDelivered,
                        onInfoTap: () => _showInfo(context, item),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Divider(
                    height: 1,
                    color: AppColors.secondary.withValues(alpha: 0.85),
                  ),
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: 'T. Pcs',
                          value: '${item.totalPcs}',
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. CTS',
                          value: item.totalCts.toStringAsFixed(3),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Price/CTC',
                          value: _formatNumber(item.pricePerCts),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. Amt',
                          value: '\$${item.totalPrice.toStringAsFixed(2)}',
                          highlight: true,
                        ),
                      ),
                    ],
                  ),
                  ReceivePartyListRow(
                    deliveredDate: item.deliveredDate,
                    receiveDate: item.receiveDate,
                    receivePartyName: item.receivePartyName,
                    receivePartyMobileNo: item.receivePartyMobileNo,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showInfo(BuildContext context, InvoiceReturnRoughItem item) {
  DeliveryInfoDialog.showForMemo(
    context: context,
    title: 'Delivery Info · ${item.salesReturnNo}',
    billingCompanyName: '',
    billingName: '',
    billingAddress: item.billingAddress,
    shippingCompanyName: '',
    shippingAddress: item.shippingAddress,
    cityName: item.cityName,
    stateName: item.stateName,
    deliverBy: item.deliverBy,
    deliverAssignBy: item.deliverAssignBy,
    deliverDate: item.deliverDate,
    deliveredDate: item.deliveredDate,
    mailTelephoneNo: '',
    shipTelephoneNo: '',
  );
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            color: AppColors.textSecondary,
            fontSize: 8.5,
          ),
        ),
        const SizedBox(height: 4),
        highlight
            ? DeliveryFitText(
                value,
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  color: AppColors.primary,
                  fontSize: 10.5,
                ),
              )
            : Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  color: AppColors.textPrimary,
                  fontSize: 10.5,
                ),
              ),
      ],
    );
  }
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}
