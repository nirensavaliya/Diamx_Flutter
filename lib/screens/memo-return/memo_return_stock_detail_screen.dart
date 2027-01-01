import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/memo_return_transaction_types..dart';
import '../../models/memo_return_models/memo_return_stock_detail_model.dart';
import '../../models/memo_return_models/memo_return_stock_model.dart';
import '../../providers/memo_return_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_images.dart';
import '../../utills/app_toast.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/delivery_fit_text.dart';
import '../../widgets/delivery_info_dialog.dart';
import '../../widgets/delivery_list_mail_action.dart';
import '../../widgets/delivery_module_print.dart';

class MemoReturnStockDetailScreen extends StatefulWidget {
  const MemoReturnStockDetailScreen({super.key, required this.item});

  final MemoReturnStockItem item;

  @override
  State<MemoReturnStockDetailScreen> createState() =>
      _MemoReturnStockDetailScreenState();
}

class _MemoReturnStockDetailScreenState
    extends State<MemoReturnStockDetailScreen> {
  bool _isLoading = true;
  String? _error;
  List<MemoReturnStockDetailItem> _stones = const [];
  bool _isPrintBusy = false;
  String _printBusyMessage = '';

  MemoReturnStockItem get _item => widget.item;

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
      final stones = await context
          .read<MemoReturnProvider>()
          .loadStockDetail(_item.memoReturnNo);
      if (!mounted) return;
      setState(() {
        _stones = stones;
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
    if (_stones.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: _error ?? 'No diamonds available to print.',
        isSuccess: false,
      );
      return;
    }

    final printed = await runDeliveryModulePrint(
      context: context,
      formType: MemoReturnTransactionTypes.stock,
      transactionType: MemoReturnTransactionTypes.stock,
      tranId: _item.memoReturnId,
      transactionNo: _item.memoReturnNo,
      isMemo: true,
      showSignatureAction: statusPrintNeedsSignature(
        status: _item.deliveredStatus,
        deliveredStatusFilter:
            context.read<MemoReturnProvider>().selectedDeliveredStatus,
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
              'Memo Return Details',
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
              _HeaderCard(item: _item),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text(
                    'Diamond Details',
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.09),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Text(
                      '${_stones.length} Diamonds',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        color: AppColors.primaryDark,
                        fontSize: 10,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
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
              else if (!_isLoading)
                ..._stones.map(
                  (stone) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: _StoneCard(stone: stone),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: (_isLoading || _stones.isEmpty)
              ? null
              : DeliveryPrintBottomBar(
                  label: 'PRINT MEMO RETURN',
                  enabled: !_isPrintBusy && !_isLoading,
                  onPressed: _onPrint,
                ),
        ),
        if (_isLoading) const FullScreenLoader(message: 'Loading diamonds...'),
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
  const _HeaderCard({required this.item});

  final MemoReturnStockItem item;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isDelivered ? AppColors.success : AppColors.accentDark;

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
                                item.memoReturnNo,
                                if (item.memoDate.isNotEmpty) item.memoDate,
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
                          item.statusLabel,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            color: statusColor,
                            fontSize: 8.5,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      DeliveryInfoMailActions(
                        transactionId: item.memoReturnId,
                        transactionType:
                        MemoReturnTransactionTypes.stock,
                        showMail: item.isDelivered,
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
                          label: 'TotalCts',
                          value: item.totalCarat.toStringAsFixed(3),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Total Pcs',
                          value: item.totalStone.toString(),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Rate',
                          value: _formatNumber(item.pricePerCts),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Final Amt',
                          value: _money(item.totalAmt),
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

void _showInfo(BuildContext context, MemoReturnStockItem item) {
  DeliveryInfoDialog.showForMemo(
    context: context,
    title: 'Delivery Info · ${item.memoReturnNo}',
    billingCompanyName: item.billingCompanyName,
    billingName: item.billingName,
    billingAddress: item.billingAddress,
    shippingCompanyName: item.shippingCompanyName,
    shippingAddress: item.shippingAddress,
    cityName: item.cityName,
    stateName: item.stateName,
    deliverBy: item.deliverBy,
    deliverAssignBy: item.deliverAssignBy,
    deliverDate: item.deliverDate,
    deliveredDate: item.deliveredDate,
    mailTelephoneNo: item.mailTelephoneNo,
    shipTelephoneNo: item.shipTelephoneNo,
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

/// Memo detail card ke rows, aur neeche response ki baaki saari keys.
class _StoneCard extends StatelessWidget {
  const _StoneCard({required this.stone});

  final MemoReturnStockDetailItem stone;

  @override
  Widget build(BuildContext context) {
    final labLabel = stone.labReportNo.isNotEmpty
        ? stone.labReportNo
        : _text(stone.labName);

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _bold(_text(stone.shapeName), 12),
              _bold(
                stone.weight > 0
                    ? '${stone.weight.toStringAsFixed(3)} Cts'
                    : '-',
                11.5,
              ),
              _semi(_text(stone.colorName)),
              _semi(_text(stone.clarityName)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _semi(_text(stone.stoneNo)),
              _semi(
                '${_text(stone.cutName)}  ${_text(stone.polishName)}  ${_text(stone.symmName)}',
              ),
              Flexible(
                child: Text(
                  labLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _semi(_discount(stone.memoReturnDiscount)),
              _primary('Total : ${_money(stone.memoReturnAmt)}'),
              _primary('\$/CTS : ${_money(stone.memoReturnRate)}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bold(String text, double size) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.textPrimary,
          fontSize: size,
        ),
      );

  Widget _semi(String text) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratSemiBold,
          color: AppColors.textPrimary,
          fontSize: 11,
        ),
      );

  Widget _primary(String text) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.primaryDark,
          fontSize: 12.5,
        ),
      );
}

class _KeyRow extends StatelessWidget {
  const _KeyRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              label,
              style: TextStyle(
                fontFamily: FontFamily.montserratRegular,
                color: AppColors.textSecondary,
                fontSize: 10,
              ),
            ),
          ),
          Expanded(
            child: Text(
              _text(value),
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                color: AppColors.textPrimary,
                fontSize: 10.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _text(String value) => value.trim().isEmpty ? '-' : value.trim();

String _discount(double value) {
  if (value == 0) return '-';
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

String _money(double value) => '\$${value.toStringAsFixed(2)}';
