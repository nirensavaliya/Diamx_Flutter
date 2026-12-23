import 'package:flutter/material.dart';

import '../models/delivery_jewellery_invoice_model.dart';
import '../models/delivery_jewellery_memo_model.dart';
import '../models/invoice.dart';
import '../models/memo.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/app_images.dart';

class JewelleryDeliveryHeaderData {
  const JewelleryDeliveryHeaderData({
    required this.title,
    required this.number,
    required this.dateLabel,
    required this.entryBy,
    required this.statusLabel,
    required this.isPending,
    required this.totalPcs,
    required this.totalMetalWeight,
    required this.totalStoneWeight,
    required this.finalAmt,
    required this.currencyName,
    required this.isInvoice,
  });

  final String title;
  final String number;
  final String dateLabel;
  final String entryBy;
  final String statusLabel;
  final bool isPending;
  final String totalPcs;
  final double totalMetalWeight;
  final double totalStoneWeight;
  final double finalAmt;
  final String currencyName;
  final bool isInvoice;

  factory JewelleryDeliveryHeaderData.fromMemo(Memo memo) {
    final pcs = memo.totalPcs > 0
        ? _formatNumber(memo.totalPcs)
        : memo.pendingStone.toString();
    final amt = memo.dollarPrice != 0
        ? memo.dollarPrice
        : (memo.total != 0 ? memo.total : memo.pendingAmount);
    return JewelleryDeliveryHeaderData(
      title: memo.customerName.isNotEmpty ? memo.customerName : memo.name,
      number: memo.id,
      dateLabel: memo.dateLabel,
      entryBy: memo.entryBy,
      statusLabel: memo.statusLabel,
      isPending: memo.status == MemoStatus.pending,
      totalPcs: pcs,
      totalMetalWeight: memo.totalMetalWeight,
      totalStoneWeight: memo.totalCarat,
      finalAmt: amt,
      currencyName: memo.currencyName,
      isInvoice: false,
    );
  }

  factory JewelleryDeliveryHeaderData.fromInvoice(Invoice invoice) {
    final pcs = invoice.totalPcs > 0
        ? _formatNumber(invoice.totalPcs)
        : invoice.diamondCount.toString();
    final amt = invoice.listGrandTotal != 0
        ? invoice.listGrandTotal
        : invoice.grandTotal;
    return JewelleryDeliveryHeaderData(
      title: invoice.customerName.isNotEmpty
          ? invoice.customerName
          : invoice.title,
      number: invoice.id,
      dateLabel: invoice.dateLabel,
      entryBy: invoice.entryBy,
      statusLabel: invoice.statusLabel,
      isPending: invoice.status == InvoiceStatus.pending,
      totalPcs: pcs,
      totalMetalWeight: invoice.totalMetalWeight,
      totalStoneWeight: invoice.totalCarat,
      finalAmt: amt,
      currencyName: invoice.currencyName,
      isInvoice: true,
    );
  }
}

class JewelleryDeliveryItemData {
  const JewelleryDeliveryItemData({
    required this.name,
    required this.jewelleryNo,
    required this.type,
    required this.subType,
    required this.totalStoneWeight,
    required this.totalMetalWeight,
    required this.weight,
    required this.shape,
    required this.clarity,
    required this.amount,
  });

  final String name;
  final String jewelleryNo;
  final String type;
  final String subType;
  final double totalStoneWeight;
  final double totalMetalWeight;
  final double weight;
  final String shape;
  final String clarity;
  final double amount;

  factory JewelleryDeliveryItemData.fromMemo(JewelleryMemoItem item) {
    return JewelleryDeliveryItemData(
      name: item.name,
      jewelleryNo: item.jewelleryNo,
      type: item.type,
      subType: item.subType,
      totalStoneWeight: item.displayStoneWeight,
      totalMetalWeight: item.displayMetalWeight,
      weight: item.displayWeight,
      shape: item.diamondShape,
      clarity: item.diamondClarity,
      amount: item.displayAmt,
    );
  }

  factory JewelleryDeliveryItemData.fromInvoice(JewelleryInvoiceItem item) {
    return JewelleryDeliveryItemData(
      name: item.name,
      jewelleryNo: item.jewelleryNo,
      type: item.type,
      subType: item.subType,
      totalStoneWeight: item.displayStoneWeight,
      totalMetalWeight: item.displayMetalWeight,
      weight: item.displayWeight,
      shape: item.diamondShape,
      clarity: item.diamondClarity,
      amount: item.displayAmt,
    );
  }
}

class JewelleryDeliveryHeaderCard extends StatelessWidget {
  const JewelleryDeliveryHeaderCard({super.key, required this.data});

  final JewelleryDeliveryHeaderData data;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        data.isPending ? AppColors.accentDark : AppColors.success;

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
                            colors: [
                              AppColors.primary,
                              AppColors.primaryDark,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: data.isInvoice
                            ? const Icon(
                                Icons.receipt_long_outlined,
                                color: AppColors.secondary,
                                size: 21,
                              )
                            : Padding(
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
                              data.title,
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
                                data.number,
                                if (data.dateLabel.isNotEmpty) data.dateLabel,
                              ].join(' · '),
                              style: TextStyle(
                                fontFamily: FontFamily.montserratMedium,
                                color: AppColors.textSecondary,
                                fontSize: 9.5,
                                letterSpacing: 0.3,
                              ),
                            ),
                            if (data.entryBy.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                'Entry By: ${data.entryBy}',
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
                          data.statusLabel,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            color: statusColor,
                            fontSize: 8.5,
                          ),
                        ),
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
                          label: 'Total Pcs',
                          value: data.totalPcs,
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Total Metal Weight',
                          value: data.totalMetalWeight.toStringAsFixed(2),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Total Stone Weight',
                          value: data.totalStoneWeight.toStringAsFixed(3),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'Final Amt',
                          value: _money(data.finalAmt, data.currencyName),
                          highlight: true,
                        ),
                      ),
                    ],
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

class JewelleryDeliveryItemCard extends StatelessWidget {
  const JewelleryDeliveryItemCard({super.key, required this.item});

  final JewelleryDeliveryItemData item;

  @override
  Widget build(BuildContext context) {
    final fields = <(String, bool)>[
      if (item.type.trim().isNotEmpty) (item.type.trim(), false),
      if (item.subType.trim().isNotEmpty) (item.subType.trim(), false),
      if (item.weight > 0) ('${item.weight.toStringAsFixed(2)} g', true),
      if (item.totalMetalWeight > 0)
        ('${item.totalMetalWeight.toStringAsFixed(2)} g', true),
    ];
    final name = item.name.trim();
    final carat = item.totalStoneWeight > 0
        ? '${item.totalStoneWeight.toStringAsFixed(3)} ct'
        : '';
    final amount = item.amount > 0 ? _money(item.amount) : '';
    final showCaratAmt = carat.isNotEmpty || amount.isNotEmpty;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (name.isNotEmpty)
            Text(
              name,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: AppColors.textPrimary,
                fontSize: 13,
                height: 1.3,
              ),
            ),
          if (name.isNotEmpty && (fields.isNotEmpty || showCaratAmt))
            const SizedBox(height: 8),
          for (var i = 0; i < fields.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _value(fields[i].$1, bold: fields[i].$2)),
                const SizedBox(width: 8),
                Expanded(
                  child: i + 1 < fields.length
                      ? _value(fields[i + 1].$1, bold: fields[i + 1].$2)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
          if (showCaratAmt) ...[
            if (fields.isNotEmpty) const SizedBox(height: 6),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: carat.isNotEmpty
                      ? _value(carat, bold: true)
                      : const SizedBox.shrink(),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: amount.isNotEmpty
                      ? Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: 'Amt: ',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratMedium,
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                  height: 1.3,
                                ),
                              ),
                              TextSpan(
                                text: amount,
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratBold,
                                  color: AppColors.primary,
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.right,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _value(String value, {bool bold = false}) {
    return Text(
      value,
      style: TextStyle(
        fontFamily:
            bold ? FontFamily.montserratSemiBold : FontFamily.montserratMedium,
        color: AppColors.textPrimary,
        fontSize: 11,
        height: 1.3,
      ),
    );
  }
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
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            color: AppColors.textSecondary,
            fontSize: 8.5,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: highlight ? AppColors.primary : AppColors.textPrimary,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
}

String _money(double value, [String currency = '']) {
  final code = currency.trim().isEmpty ? 'USD' : currency.trim();
  final symbol = code.toUpperCase() == 'USD' ? '\$' : '$code ';
  return '$symbol${value.toStringAsFixed(2)}';
}
