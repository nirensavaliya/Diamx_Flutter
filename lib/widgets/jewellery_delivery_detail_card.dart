import 'package:flutter/material.dart';

import '../models/delivery_jewellery_invoice_model.dart';
import '../models/delivery_jewellery_memo_model.dart';
import '../models/invoice.dart';
import '../models/memo.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/app_images.dart';
import 'delivery_fit_text.dart';
import 'delivery_list_mail_action.dart';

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
    final pcs = memo.totalQty.toStringAsFixed(0);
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
      totalStoneWeight: memo.totalStoneWeight,
      finalAmt: amt,
      currencyName: memo.currencyName,
      isInvoice: false,
    );
  }

  factory JewelleryDeliveryHeaderData.fromInvoice(Invoice invoice) {
    final pcs = invoice.totalQty.toStringAsFixed(0);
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
      totalStoneWeight: invoice.totalStoneWeight,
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
    required this.styleNo,
    required this.type,
    required this.subType,
    required this.metalWeight,
    required this.grossWeight,
    required this.diamondPcs,
    required this.diamondWeight,
    required this.amount,
  });

  final String name;
  final String jewelleryNo;
  final String styleNo;
  final String type;
  final String subType;
  final double metalWeight;
  final double grossWeight;
  final int diamondPcs;
  final double diamondWeight;
  final double amount;

  factory JewelleryDeliveryItemData.fromMemo(
    JewelleryMemoItem item, {
    double? amount,
  }) {
    return JewelleryDeliveryItemData(
      name: item.name,
      jewelleryNo: item.jewelleryNo,
      styleNo: item.styleNo,
      type: item.type,
      subType: item.subType,
      metalWeight: item.detailMetalWeight,
      grossWeight: item.detailGrossWeight,
      diamondPcs: item.stonePcs,
      diamondWeight: item.detailStoneWeight,
      amount: amount ?? item.displayAmt,
    );
  }

  factory JewelleryDeliveryItemData.fromInvoice(
    JewelleryInvoiceItem item, {
    double? amount,
  }) {
    return JewelleryDeliveryItemData(
      name: item.name,
      jewelleryNo: item.jewelleryNo,
      styleNo: item.styleNo,
      type: item.type,
      subType: item.subType,
      metalWeight: item.detailMetalWeight,
      grossWeight: item.detailGrossWeight,
      diamondPcs: item.stonePcs,
      diamondWeight: item.detailStoneWeight,
      amount: amount ?? item.displayAmt,
    );
  }
}

class JewelleryDeliveryHeaderCard extends StatelessWidget {
  const JewelleryDeliveryHeaderCard({
    super.key,
    required this.data,
    this.delivery,
  });

  final JewelleryDeliveryHeaderData data;
  final DeliveryDetailInfo? delivery;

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
                      if (delivery != null) ...[
                        const SizedBox(width: 4),
                        DeliveryDetailActions(info: delivery!),
                      ],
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
                          value: data.totalPcs,
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. M. Weight',
                          value: data.totalMetalWeight.toStringAsFixed(2),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. S. Weight',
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
                  if (delivery != null) DeliveryDetailReceiveRow(info: delivery!),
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
    final amount = item.amount > 0 ? _money(item.amount) : '';
    final fields = <TextSpan>[
      for (final value in [
        item.name.trim(),
        item.styleNo.trim(),
        item.type.trim(),
        item.subType.trim(),
      ])
        if (value.isNotEmpty) _value(value),
      if (item.metalWeight > 0)
        _field('M. Weight', item.metalWeight.toStringAsFixed(2)),
      if (item.grossWeight > 0)
        _field('G. Weight', item.grossWeight.toStringAsFixed(2)),
      if (item.diamondPcs > 0) _field('D. Pcs', '${item.diamondPcs}'),
      if (item.diamondWeight > 0)
        _field('D. Weight', item.diamondWeight.toStringAsFixed(3)),
    ];
    final rows = <List<TextSpan>>[
      for (var i = 0; i < fields.length; i += 2)
        fields.sublist(i, i + 1 < fields.length ? i + 2 : i + 1),
    ];
    final lastRow = amount.isNotEmpty && rows.isNotEmpty
        ? rows.removeLast()
        : const <TextSpan>[];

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
          if (item.jewelleryNo.trim().isNotEmpty) ...[
            Text.rich(
              _value(
                item.jewelleryNo.trim(),
                bold: true,
                color: AppColors.primary,
              ),
            ),
            if (fields.isNotEmpty || amount.isNotEmpty)
              const SizedBox(height: 6),
          ],
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            _FieldRow(fields: rows[i]),
          ],
          if (amount.isNotEmpty) ...[
            if (rows.isNotEmpty) const SizedBox(height: 6),
            _AmountRow(
              fields: lastRow,
              amount: TextSpan(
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
            ),
          ],
        ],
      ),
    );
  }

  TextSpan _value(String value, {bool bold = false, Color? color}) {
    return TextSpan(
      text: value,
      style: TextStyle(
        fontFamily:
            bold ? FontFamily.montserratBold : FontFamily.montserratSemiBold,
        color: color ?? AppColors.textPrimary,
        fontSize: bold ? 12 : 11,
        height: 1.3,
      ),
    );
  }

  TextSpan _field(String label, String value) {
    return TextSpan(
      children: [
        TextSpan(
          text: '$label: ',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: AppColors.textSecondary,
            fontSize: 10.5,
            height: 1.3,
          ),
        ),
        TextSpan(
          text: value,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 11,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

class _FieldRow extends StatelessWidget {
  const _FieldRow({required this.fields});

  final List<TextSpan> fields;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text.rich(fields.first)),
        const SizedBox(width: 8),
        Expanded(
          child: fields.length > 1
              ? Text.rich(fields[1])
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}

/// Keeps the amount beside the last fields when it fits, otherwise below them.
class _AmountRow extends StatelessWidget {
  const _AmountRow({required this.fields, required this.amount});

  final List<TextSpan> fields;
  final TextSpan amount;

  static const double _gap = 12;

  @override
  Widget build(BuildContext context) {
    final amountText = Align(
      alignment: Alignment.centerRight,
      child: Text.rich(amount),
    );
    if (fields.isEmpty) return amountText;

    final textScaler = MediaQuery.textScalerOf(context);
    final baseStyle = DefaultTextStyle.of(context).style;
    final textDirection = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final spans = [...fields, amount];
        var needed = _gap * (spans.length - 1) + 8;
        for (final span in spans) {
          final painter = TextPainter(
            text: TextSpan(style: baseStyle, children: [span]),
            textDirection: textDirection,
            textScaler: textScaler,
            maxLines: 1,
          )..layout();
          needed += painter.width.ceilToDouble();
          painter.dispose();
        }

        if (needed <= constraints.maxWidth) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [for (final span in spans) Text.rich(span)],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _FieldRow(fields: fields),
            const SizedBox(height: 6),
            amountText,
          ],
        );
      },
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

String _money(double value, [String currency = '']) {
  final code = currency.trim().isEmpty ? 'USD' : currency.trim();
  final symbol = code.toUpperCase() == 'USD' ? '\$' : '$code ';
  return '$symbol${value.toStringAsFixed(2)}';
}
