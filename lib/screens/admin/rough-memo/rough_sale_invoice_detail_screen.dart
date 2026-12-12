import 'package:diamax_flutter/models/jewellery_memo_model.dart'; // jewelleryStatusColor
import 'package:diamax_flutter/models/rough_memo_model.dart';
import 'package:diamax_flutter/providers/rough_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/rough_sale_invoice_model.dart';
import '../../../widgets/rough_item_card.dart';
import '../dashboard/CommonScaffold.dart';

class RoughSaleDetailScreen extends StatefulWidget {
  const RoughSaleDetailScreen({super.key, required this.sale});

  final AdminRoughSaleSummary sale;

  @override
  State<RoughSaleDetailScreen> createState() => _RoughSaleDetailScreenState();
}

class _RoughSaleDetailScreenState extends State<RoughSaleDetailScreen> {
  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;

  static const Color _dueColor = Color(0xFFE58A32);
  static const Color _paidColor = Color(0xFF2E9B5F);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<RoughTransactionProvider>().loadSaleDetail(
        saleInvoiceId: widget.sale.saleInvoiceId,
        saleInvoiceNo: widget.sale.saleInvoiceNo,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RoughTransactionProvider>();

    return CommonScaffold(
      title: 'Sale Invoice Details',
      // title: 'Invoice ${widget.sale.saleInvoiceNo}',
      showBack: true,
      onBackTap: () => Navigator.pop(context),
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: _buildHeader(),
                ),
                Expanded(child: _buildBody(provider)),
              ],
            ),
          ),
          if (provider.isSaleDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  // ---------- Header ----------
  Widget _buildHeader() {
    final s = widget.sale;
    final statusColor = jewelleryStatusColor(s.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  s.partyName.trim().isNotEmpty ? s.partyName : '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 13,
                    color: _textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  s.status,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 9,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${s.saleInvoiceNo} • ${s.saleInvoiceDate}',
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 10,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat('Pcs', '${s.totalPcs}'),
              _stat('Carat', s.totalCts.toStringAsFixed(2)),
              _stat('Total', '\$${s.netAmt.toStringAsFixed(2)}',
                  highlight: true),
            ],
          ),
          const SizedBox(height: 12),
          Divider(height: 1, color: AppColors.primary.withValues(alpha: 0.12)),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat('Paid', '\$${s.paymentAmount.toStringAsFixed(2)}',
                  color: _paidColor),
              _stat('outStanding Amt.', '\$${s.outstandingAmount.toStringAsFixed(2)}',
                  color: s.outstandingAmount > 0 ? _dueColor : _textPrimary),
              const Expanded(child: SizedBox()),
            ],
          ),
        ],
      ),
    );
  }

  Widget _stat(
      String label,
      String value, {
        bool highlight = false,
        Color? color,
      }) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 10,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: highlight
                  ? FontFamily.montserratExtraBold
                  : FontFamily.montserratBold,
              fontSize: highlight ? 15 : 13,
              color: color ?? (highlight ? AppColors.primary : _textPrimary),
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Body ----------
  Widget _buildBody(RoughTransactionProvider provider) {
    if (provider.isSaleDetailLoading) return const SizedBox.shrink();

    if (provider.saleDetailError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            provider.saleDetailError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }

    final list = provider.saleDetailList;
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No items found',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: _textSecondary,
            fontSize: 12,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<RoughTransactionProvider>().loadSaleDetail(
        saleInvoiceId: widget.sale.saleInvoiceId,
        saleInvoiceNo: widget.sale.saleInvoiceNo,
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RoughItemCard.fromSale(list[i]),
      ),
    );
  }
}