import 'package:diamax_flutter/models/jewellery_memo_model.dart';
import 'package:diamax_flutter/models/jewellery_sale_detail_model.dart';
import 'package:diamax_flutter/providers/jewellery_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/CommonScaffold.dart';

class JewellerySaleDetailScreen extends StatefulWidget {
  const JewellerySaleDetailScreen({super.key, required this.sale});

  final AdminJewellerySaleSummary sale;

  @override
  State<JewellerySaleDetailScreen> createState() =>
      _JewellerySaleDetailScreenState();
}

class _JewellerySaleDetailScreenState extends State<JewellerySaleDetailScreen> {
  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JewelleryTransactionProvider>().loadSaleDetail(
        saleInvoiceId: widget.sale.saleInvoiceId,
        saleInvoiceNo: widget.sale.saleInvoiceNo,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JewelleryTransactionProvider>();

    return CommonScaffold(
      title: 'Sale Invoice Details',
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
              _headerStat('Qty', '${s.totalQty}'),
              _headerStat('Metal', '${s.totalMetalWeight.toStringAsFixed(2)} g'),
              _headerStat('Stone', '${s.totalStoneWeight.toStringAsFixed(2)} ct'),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'Total',
                style: TextStyle(
                  fontFamily: FontFamily.montserratMedium,
                  fontSize: 10,
                  color: _textSecondary,
                ),
              ),
              const Spacer(),
              Text(
                '\$${s.netAmt.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: FontFamily.montserratExtraBold,
                  fontSize: 16,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value) {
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
              fontFamily: FontFamily.montserratBold,
              fontSize: 13,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Body ----------
  Widget _buildBody(JewelleryTransactionProvider provider) {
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
      onRefresh: () => context
          .read<JewelleryTransactionProvider>()
          .loadSaleDetail(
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
        itemBuilder: (_, i) => _itemCard(list[i]),
      ),
    );
  }

  // ---------- Item card ----------
  Widget _itemCard(AdminJewellerySaleDetailItem item) {
    final chips = <MapEntry<String, String>>[
      MapEntry('Type', item.type),
      MapEntry('Sub Type', item.subType),
      MapEntry(
        'Lab',
        item.lab.trim().isEmpty
            ? ''
            : (item.labReportNo.trim().isEmpty
            ? item.lab
            : '${item.lab} #${item.labReportNo}'),
      ),
      MapEntry('Size', item.jewellerySize),
      MapEntry('Location', item.location),
    ].where((e) => e.value.trim().isNotEmpty).toList();

    // Metal section
    final metalRows = <_Row>[
      _Row('Metal', item.metal),
      _Row('Metal Weight', _g(item.metalWeight)),
      _Row('Extra Metal', _extraMetal(item)),
      _Row('Gross Weight', _g(item.totalMetalGrossWeight)),
      _Row('Metal Rate', _money(item.metalRate)),
      _Row('Metal Amount', _money(item.metalAmt)),
      _Row('Extra Metal Rate', _money(item.otherMetalRate)),
      _Row('Extra Metal Amount', _money(item.extraMetalAmt)),
    ].where((r) => r.value.isNotEmpty).toList();

    // Diamond section
    final diamondRows = <_Row>[
      _Row('Shape', item.shape),
      _Row('Color', item.color),
      _Row('Clarity', item.clarity),
      _Row('D. Type', item.diamondType),
      _Row('G. Type', item.growthType),
      _Row('Diamond Lab', item.diamondLab),
      _Row('Diamond Size', item.diamondSize),
      _Row('Position', item.diamondPosition),
      _Row('Stone Pcs', item.stonePcs > 0 ? '${item.stonePcs}' : ''),
      _Row('Stone Weight', _ct(item.stoneWeight)),
      _Row('Total Stone Weight', _ct(item.totalStoneWeight)),
      _Row('Diamond Rate', _money(item.diamondRate)),
      _Row('Stone Cost', _money(item.stoneCost)),
    ].where((r) =>
        r.label == 'D. Type' || r.label == 'G. Type' || r.value.isNotEmpty).toList();

    // Amount section
    final amountRows = <_Row>[
      _Row('Sale Amount', _money(item.saleAmt)),
      _Row('Final Cost', _money(item.finalCost)),
    ].where((r) => r.value.isNotEmpty).toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.diamond_outlined,
                    size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.jewelleryName.trim().isNotEmpty
                          ? item.jewelleryName
                          : item.jewelleryNo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 12,
                        color: _textPrimary,
                      ),
                    ),
                    if (item.jewelleryNo.trim().isNotEmpty &&
                        item.jewelleryName.trim().isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        item.jewelleryNo,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratMedium,
                          fontSize: 9,
                          color: _textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Text(
                '\$${item.finalAmt.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: FontFamily.montserratExtraBold,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
          if (chips.isNotEmpty) ...[
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: chips.map((e) => _chip(e.key, e.value)).toList(),
            ),
          ],
          if (metalRows.isNotEmpty)
            _section('Metal', Icons.circle_outlined, metalRows),
          if (diamondRows.isNotEmpty)
            _section('Diamond', Icons.diamond_outlined, diamondRows),
          if (amountRows.isNotEmpty)
            _section('Amount', Icons.payments_outlined, amountRows),
        ],
      ),
    );
  }

  Widget _section(String title, IconData icon, List<_Row> rows) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Divider(height: 1, color: _borderColor.withValues(alpha: 0.5)),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(icon, size: 13, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              title,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 10,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ...rows.map(_kv),
      ],
    );
  }

  Widget _kv(_Row r) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              r.label,
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                fontSize: 10,
                color: _textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              r.value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 10.5,
                color: _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                fontSize: 9,
                color: _textSecondary,
              ),
            ),
            TextSpan(
              text: value.trim(),
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 10,
                color: _textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Formatters (0 / empty => '' taaki row hide ho jaye) ----------
  String _g(double v) => v > 0 ? '${v.toStringAsFixed(2)} g' : '';
  String _ct(double v) => v > 0 ? '${v.toStringAsFixed(2)} ct' : '';
  String _money(double v) => v > 0 ? '\$${v.toStringAsFixed(2)}' : '';

  String _extraMetal(AdminJewellerySaleDetailItem i) {
    if (i.extraMetalWeight <= 0) return '';
    final w = '${i.extraMetalWeight.toStringAsFixed(2)} g';
    return i.otherMetal.trim().isEmpty ? w : '${i.otherMetal.trim()} • $w';
  }
}

class _Row {
  const _Row(this.label, this.value);
  final String label;
  final String value;
}