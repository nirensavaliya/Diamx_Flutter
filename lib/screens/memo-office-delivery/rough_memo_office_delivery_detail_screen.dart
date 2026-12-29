import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/delivery_rough_memo_model.dart';
import '../../models/memo.dart';
import '../../providers/memo_office_delivery_provider.dart';
import '../../providers/delivery_print_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_toast.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/delivery_list_mail_action.dart';
import '../../widgets/delivery_module_print.dart';
import '../../widgets/mix_rough_delivery_detail_card.dart';

class RoughMemoOfficeDeliveryDetailScreen extends StatefulWidget {
  const RoughMemoOfficeDeliveryDetailScreen({
    super.key,
    required this.memoNo,
    this.memo,
  });

  final String memoNo;
  final Memo? memo;

  @override
  State<RoughMemoOfficeDeliveryDetailScreen> createState() =>
      _RoughMemoOfficeDeliveryDetailScreenState();
}

class _RoughMemoOfficeDeliveryDetailScreenState
    extends State<RoughMemoOfficeDeliveryDetailScreen> {
  bool _loading = true;
  String? _error;
  List<RoughMemoDeliveryItem> _items = const [];
  bool _isPrintBusy = false;
  String _printBusyMessage = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  bool get _needsSignatureForPrint {
    final memo = widget.memo;
    if (memo != null) return memoPrintNeedsSignature(memo);
    return statusPrintNeedsSignature(
      deliveredStatusFilter:
          context.read<MemoOfficeDeliveryProvider>().selectedDeliveredStatus,
      isPending: _items.isEmpty
          ? null
          : _items.any((item) => item.pendingPcs > 0 || item.pendingCts > 0),
    );
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final items = await context
          .read<MemoOfficeDeliveryProvider>()
          .loadRoughOfficeDetail(widget.memoNo);
      if (!mounted) return;
      setState(() {
        _items = items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Bad state: ', '');
        _loading = false;
      });
    }
  }

  Future<void> _onPrint() async {
    if (_isPrintBusy || _loading) return;
    if (_items.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'No rough details available to print.',
        isSuccess: false,
      );
      return;
    }

    final printed = await runDeliveryModulePrint(
      context: context,
      formType: DeliveryPrintProvider.memoFormType,
      transactionType: DeliveryPrintProvider.roughMemoIssueType,
      tranId: widget.memo?.memoId ?? _items.first.memoId,
      transactionNo: widget.memoNo,
      isMemo: true,
      showSignatureAction: _needsSignatureForPrint,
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

  MixRoughDeliveryHeaderData? get _header {
    if (widget.memo != null) {
      return MixRoughDeliveryHeaderData.fromMemo(
        widget.memo!,
        isInvoice: false,
      );
    }
    if (_items.isEmpty) return null;
    return MixRoughDeliveryHeaderData.fromRoughMemoItems(_items);
  }

  DeliveryDetailInfo? get _delivery {
    const type = DeliveryPrintProvider.roughMemoIssueType;
    if (widget.memo != null) {
      return DeliveryDetailInfo.fromMemo(widget.memo!, transactionType: type);
    }
    if (_items.isEmpty) return null;
    return DeliveryDetailInfo.fromRoughMemo(_items.first, transactionType: type);
  }

  @override
  Widget build(BuildContext context) {
    final header = _header;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: AppColors.white,
        elevation: 0,
        centerTitle: false,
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
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
        ),
        title: Text(
          'Memo Details',
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            color: AppColors.white,
            fontSize: 19,
          ),
        ),
      ),
      body: Stack(
        children: [
          if (_loading)
            const FullScreenLoader(message: 'Loading rough memo details...')
          else if (_error != null)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextButton(onPressed: _load, child: const Text('Retry')),
                  ],
                ),
              ),
            )
          else
            RefreshIndicator(
              color: AppColors.primary,
              onRefresh: _load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 28),
                children: [
                  if (header != null)
                    MixRoughDeliveryHeaderCard(
                      data: header,
                      delivery: _delivery,
                    ),
                  if (header != null) const SizedBox(height: 16),
                  if (_items.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No rough memo details found',
                          style: TextStyle(
                            fontFamily: FontFamily.montserratMedium,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ..._items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: MixRoughDeliveryItemCard(
                          item: MixRoughDeliveryItemData.fromRoughMemo(item),
                          showDiamondAndGrowth: true,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          DeliveryPrintBusyOverlay(
            busy: _isPrintBusy,
            message: _printBusyMessage,
          ),
        ],
      ),
      bottomNavigationBar: (_loading || _items.isEmpty)
          ? null
          : DeliveryPrintBottomBar(
              label: 'PRINT MEMO',
              enabled: !_isPrintBusy && !_loading,
              onPressed: _onPrint,
            ),
    );
  }
}
