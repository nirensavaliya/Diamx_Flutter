import 'package:flutter/material.dart';

import '../models/delivery_mix_invoice_model.dart';
import '../models/delivery_mix_memo_model.dart';
import '../models/delivery_rough_invoice_model.dart';
import '../models/delivery_rough_memo_model.dart';
import '../models/invoice.dart';
import '../models/memo.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/app_images.dart';
import 'delivery_fit_text.dart';
import 'delivery_list_mail_action.dart';

class MixRoughDeliveryHeaderData {
  const MixRoughDeliveryHeaderData({
    required this.title,
    required this.number,
    required this.dateLabel,
    required this.entryBy,
    required this.metaLine,
    required this.statusLabel,
    required this.isPending,
    required this.totalPcs,
    required this.totalCtc,
    required this.pricePerCtc,
    required this.totalAmt,
    required this.currencyName,
    required this.isInvoice,
  });

  final String title;
  final String number;
  final String dateLabel;
  final String entryBy;
  final String metaLine;
  final String statusLabel;
  final bool isPending;
  final String totalPcs;
  final double totalCtc;
  final double pricePerCtc;
  final double totalAmt;
  final String currencyName;
  final bool isInvoice;

  factory MixRoughDeliveryHeaderData.fromMemo(
    Memo memo, {
    required bool isInvoice,
  }) {
    final pcs = memo.totalPcs > 0
        ? memo.totalPcs.toStringAsFixed(0)
        : memo.pendingStone.toString();
    final amt = memo.dollarPrice != 0
        ? memo.dollarPrice
        : (memo.total != 0 ? memo.total : memo.pendingAmount);
    return MixRoughDeliveryHeaderData(
      title: memo.customerName.isNotEmpty ? memo.customerName : memo.name,
      number: memo.id,
      dateLabel: memo.dateLabel,
      entryBy: memo.entryBy,
      metaLine: '',
      statusLabel: memo.statusLabel,
      isPending: memo.status == MemoStatus.pending,
      totalPcs: pcs,
      totalCtc: memo.totalCarat,
      pricePerCtc: memo.ppc,
      totalAmt: amt,
      currencyName: memo.currencyName,
      isInvoice: isInvoice,
    );
  }

  factory MixRoughDeliveryHeaderData.fromInvoice(Invoice invoice) {
    final pcs = invoice.totalPcs > 0
        ? invoice.totalPcs.toStringAsFixed(0)
        : invoice.diamondCount.toString();
    final amt = invoice.listGrandTotal != 0
        ? invoice.listGrandTotal
        : invoice.grandTotal;
    return MixRoughDeliveryHeaderData(
      title: invoice.customerName.isNotEmpty
          ? invoice.customerName
          : invoice.title,
      number: invoice.id,
      dateLabel: invoice.dateLabel,
      entryBy: invoice.entryBy,
      metaLine: '',
      statusLabel: invoice.statusLabel,
      isPending: invoice.status == InvoiceStatus.pending,
      totalPcs: pcs,
      totalCtc: invoice.totalCarat,
      pricePerCtc: invoice.averageRate,
      totalAmt: amt,
      currencyName: invoice.currencyName,
      isInvoice: true,
    );
  }

  factory MixRoughDeliveryHeaderData.fromMixMemo(MixMemoDeliveryItem item) {
    return MixRoughDeliveryHeaderData(
      title: item.partyName.isNotEmpty ? item.partyName : item.packetName,
      number: item.memoNo,
      dateLabel: item.memoDate,
      entryBy: item.entryBy,
      metaLine: '',
      statusLabel: item.status.isNotEmpty ? item.status : 'Pending',
      isPending: item.isPending,
      totalPcs: item.pcs.toStringAsFixed(0),
      totalCtc: item.cts,
      pricePerCtc: item.pricePerCts != 0 ? item.pricePerCts : item.rate,
      totalAmt: item.finalAmt,
      currencyName: item.currencyName,
      isInvoice: false,
    );
  }

  factory MixRoughDeliveryHeaderData.fromMixInvoice(
    MixInvoiceDeliveryItem item,
  ) {
    return MixRoughDeliveryHeaderData(
      title: item.partyName.isNotEmpty ? item.partyName : item.packetName,
      number: item.saleInvoiceNo,
      dateLabel: item.saleInvoiceDate,
      entryBy: item.entryBy,
      metaLine: '',
      statusLabel: item.status,
      isPending: item.isPending,
      totalPcs: item.pcs.toStringAsFixed(0),
      totalCtc: item.cts,
      pricePerCtc: item.pricePerCts != 0 ? item.pricePerCts : item.displayRate,
      totalAmt: item.finalAmt,
      currencyName: item.currencyName,
      isInvoice: true,
    );
  }

  factory MixRoughDeliveryHeaderData.fromRoughMemo(RoughMemoDeliveryItem item) {
    final title = item.sellerName.isNotEmpty
        ? item.sellerName
        : (item.itemName.isNotEmpty ? item.itemName : item.lotName);
    return MixRoughDeliveryHeaderData(
      title: title.isNotEmpty ? title : item.memoNo,
      number: item.memoNo,
      dateLabel: item.memoDate,
      entryBy: '',
      metaLine: [
        if (item.lotName.isNotEmpty) item.lotName,
        if (item.categoryName.isNotEmpty) item.categoryName,
      ].join(' · '),
      statusLabel: item.statusLabel,
      isPending: item.isPending,
      totalPcs: '${item.totalPcs}',
      totalCtc: item.totalCts,
      pricePerCtc: item.pricePerCts != 0 ? item.pricePerCts : item.displayRate,
      totalAmt: item.displayAmt,
      currencyName: '',
      isInvoice: false,
    );
  }

  factory MixRoughDeliveryHeaderData.fromRoughInvoice(
    RoughInvoiceDeliveryItem item,
  ) {
    final title = item.sellerName.isNotEmpty
        ? item.sellerName
        : (item.itemName.isNotEmpty ? item.itemName : item.displayLot);
    return MixRoughDeliveryHeaderData(
      title: title.isNotEmpty ? title : item.saleInvoiceNo,
      number: item.saleInvoiceNo,
      dateLabel: item.saleInvoiceDate,
      entryBy: '',
      metaLine: [
        if (item.displayLot.isNotEmpty) item.displayLot,
        if (item.categoryName.isNotEmpty) item.categoryName,
      ].join(' · '),
      statusLabel: item.statusLabel,
      isPending: item.isPending,
      totalPcs: '${item.pcs}',
      totalCtc: item.cts,
      pricePerCtc: item.pricePerCts != 0 ? item.pricePerCts : item.displayRate,
      totalAmt: item.displayAmt,
      currencyName: '',
      isInvoice: true,
    );
  }

  factory MixRoughDeliveryHeaderData.fromMixMemoItems(
    List<MixMemoDeliveryItem> items,
  ) {
    final first = items.first;
    final totalPcs = items.fold<double>(0, (s, e) => s + e.detailPcs);
    final totalCtc = items.fold<double>(0, (s, e) => s + e.detailCts);
    final totalAmt = items.fold<double>(0, (s, e) => s + e.amt);
    return MixRoughDeliveryHeaderData(
      title: first.partyName.isNotEmpty ? first.partyName : first.packetName,
      number: first.memoNo,
      dateLabel: first.memoDate,
      entryBy: first.entryBy,
      metaLine: '',
      statusLabel: first.status.isNotEmpty ? first.status : 'Pending',
      isPending: first.isPending,
      totalPcs: totalPcs.toStringAsFixed(0),
      totalCtc: totalCtc,
      pricePerCtc: _weighted(
        items,
        (e) => e.pricePerCts != 0 ? e.pricePerCts : e.rate,
        (e) => e.detailCts,
      ),
      totalAmt: totalAmt,
      currencyName: first.currencyName,
      isInvoice: false,
    );
  }

  factory MixRoughDeliveryHeaderData.fromMixInvoiceItems(
    List<MixInvoiceDeliveryItem> items,
  ) {
    final first = items.first;
    final totalPcs = items.fold<double>(0, (s, e) => s + e.detailPcs);
    final totalCtc = items.fold<double>(0, (s, e) => s + e.detailCts);
    final totalAmt = items.fold<double>(0, (s, e) => s + e.totalAmount);
    return MixRoughDeliveryHeaderData(
      title: first.partyName.isNotEmpty ? first.partyName : first.packetName,
      number: first.saleInvoiceNo,
      dateLabel: first.saleInvoiceDate,
      entryBy: first.entryBy,
      metaLine: '',
      statusLabel: first.status,
      isPending: first.isPending,
      totalPcs: totalPcs.toStringAsFixed(0),
      totalCtc: totalCtc,
      pricePerCtc: _weighted(
        items,
        (e) => e.pricePerCts != 0 ? e.pricePerCts : e.displayRate,
        (e) => e.detailCts,
      ),
      totalAmt: totalAmt,
      currencyName: first.currencyName,
      isInvoice: true,
    );
  }

  factory MixRoughDeliveryHeaderData.fromRoughMemoItems(
    List<RoughMemoDeliveryItem> items,
  ) {
    final first = items.first;
    final totalPcs = items.fold<int>(0, (s, e) => s + e.detailPcs);
    final totalCtc = items.fold<double>(0, (s, e) => s + e.detailCts);
    final totalAmt = items.fold<double>(0, (s, e) => s + e.displayAmt);
    final title = first.sellerName.isNotEmpty
        ? first.sellerName
        : (first.itemName.isNotEmpty ? first.itemName : first.lotName);
    return MixRoughDeliveryHeaderData(
      title: title.isNotEmpty ? title : first.memoNo,
      number: first.memoNo,
      dateLabel: first.memoDate,
      entryBy: '',
      metaLine: [
        if (first.lotName.isNotEmpty) first.lotName,
        if (first.categoryName.isNotEmpty) first.categoryName,
      ].join(' · '),
      statusLabel: first.statusLabel,
      isPending: first.isPending,
      totalPcs: '$totalPcs',
      totalCtc: totalCtc,
      pricePerCtc: _weighted(
        items,
        (e) => e.pricePerCts != 0 ? e.pricePerCts : e.displayRate,
        (e) => e.detailCts,
      ),
      totalAmt: totalAmt,
      currencyName: '',
      isInvoice: false,
    );
  }

  factory MixRoughDeliveryHeaderData.fromRoughInvoiceItems(
    List<RoughInvoiceDeliveryItem> items,
  ) {
    final first = items.first;
    final totalPcs = items.fold<int>(0, (s, e) => s + e.detailPcs);
    final totalCtc = items.fold<double>(0, (s, e) => s + e.detailCts);
    final totalAmt = items.fold<double>(0, (s, e) => s + e.displayAmt);
    final title = first.sellerName.isNotEmpty
        ? first.sellerName
        : (first.itemName.isNotEmpty ? first.itemName : first.displayLot);
    return MixRoughDeliveryHeaderData(
      title: title.isNotEmpty ? title : first.saleInvoiceNo,
      number: first.saleInvoiceNo,
      dateLabel: first.saleInvoiceDate,
      entryBy: '',
      metaLine: [
        if (first.displayLot.isNotEmpty) first.displayLot,
        if (first.categoryName.isNotEmpty) first.categoryName,
      ].join(' · '),
      statusLabel: first.statusLabel,
      isPending: first.isPending,
      totalPcs: '$totalPcs',
      totalCtc: totalCtc,
      pricePerCtc: _weighted(
        items,
        (e) => e.pricePerCts != 0 ? e.pricePerCts : e.displayRate,
        (e) => e.detailCts,
      ),
      totalAmt: totalAmt,
      currencyName: '',
      isInvoice: true,
    );
  }
}

class MixRoughDeliveryItemData {
  const MixRoughDeliveryItemData({
    required this.packetName,
    required this.shape,
    required this.size,
    required this.color,
    required this.clarity,
    required this.diamondType,
    this.growthType = '',
    required this.category,
    this.sievesName = '',
    this.pcs = 0,
    required this.carat,
    required this.rate,
    required this.finalAmt,
  });

  final String packetName;
  final String shape;
  final String size;
  final String color;
  final String clarity;
  final String diamondType;
  final String growthType;
  final String category;
  final String sievesName;
  final double pcs;
  final double carat;
  final double rate;
  final double finalAmt;

  factory MixRoughDeliveryItemData.fromMixMemo(MixMemoDeliveryItem item) {
    return MixRoughDeliveryItemData(
      packetName: item.packetName,
      shape: item.shape,
      size: item.size,
      color: item.color,
      clarity: item.clarity,
      diamondType: item.diamondType,
      growthType: item.growthType,
      category: item.category,
      pcs: item.detailPcs,
      carat: item.detailCts,
      rate: item.rate != 0 ? item.rate : item.pricePerCts,
      finalAmt: item.amt,
    );
  }

  factory MixRoughDeliveryItemData.fromMixInvoice(MixInvoiceDeliveryItem item) {
    return MixRoughDeliveryItemData(
      packetName: item.packetName,
      shape: item.shape,
      size: item.size,
      color: item.color,
      clarity: item.clarity,
      diamondType: item.diamondType,
      growthType: item.growthType,
      category: item.category,
      pcs: item.detailPcs,
      carat: item.detailCts,
      rate: item.displayRate != 0 ? item.displayRate : item.pricePerCts,
      finalAmt: item.totalAmount,
    );
  }

  factory MixRoughDeliveryItemData.fromRoughMemo(RoughMemoDeliveryItem item) {
    return MixRoughDeliveryItemData(
      packetName: item.packetNo.isNotEmpty ? item.packetNo : item.itemName,
      shape: item.shape,
      size: item.size,
      color: item.color,
      clarity: item.clarity,
      diamondType: item.diamondType,
      growthType: item.growthType,
      category: item.categoryName,
      sievesName: item.sievesName,
      pcs: item.detailPcs.toDouble(),
      carat: item.detailCts,
      rate: item.displayRate != 0
          ? item.displayRate
          : (item.pricePerCts != 0 ? item.pricePerCts : item.totalRate),
      finalAmt: item.displayAmt,
    );
  }

  factory MixRoughDeliveryItemData.fromRoughInvoice(
    RoughInvoiceDeliveryItem item,
  ) {
    return MixRoughDeliveryItemData(
      packetName: item.packetNo.isNotEmpty ? item.packetNo : item.itemName,
      shape: item.shape,
      size: item.size,
      color: item.color,
      clarity: item.clarity,
      diamondType: item.diamondType,
      growthType: item.growthType,
      category: item.categoryName,
      sievesName: item.sievesName,
      pcs: item.detailPcs.toDouble(),
      carat: item.detailCts,
      rate: item.displayRate != 0 ? item.displayRate : item.pricePerCts,
      finalAmt: item.displayAmt,
    );
  }
}

class MixRoughDeliveryHeaderCard extends StatelessWidget {
  const MixRoughDeliveryHeaderCard({
    super.key,
    required this.data,
    this.delivery,
  });

  final MixRoughDeliveryHeaderData data;
  final DeliveryDetailInfo? delivery;

  @override
  Widget build(BuildContext context) {
    final statusColor = data.isPending
        ? AppColors.accentDark
        : AppColors.success;
    final showStatus = data.statusLabel.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: showStatus
              ? statusColor.withValues(alpha: 0.22)
              : AppColors.secondary.withValues(alpha: 0.85),
        ),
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
              child: Container(
                width: 4,
                color: showStatus ? statusColor : AppColors.accentDark,
              ),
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
                            ] else if (data.metaLine.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                data.metaLine,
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
                      if (showStatus)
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
                        child: _Metric(label: 'T. Pcs', value: data.totalPcs),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. CTS',
                          value: data.totalCtc.toStringAsFixed(3),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'PPC',
                          value: _money(data.pricePerCtc, data.currencyName),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: 'T. Amt',
                          value: _money(data.totalAmt, data.currencyName),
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

class MixRoughDeliveryItemCard extends StatelessWidget {
  const MixRoughDeliveryItemCard({
    super.key,
    required this.item,
    this.showDiamondAndGrowth = false,
  });

  final MixRoughDeliveryItemData item;
  final bool showDiamondAndGrowth;

  @override
  Widget build(BuildContext context) {
    final packetName = item.packetName.trim();
    final amount = item.finalAmt > 0 ? _money(item.finalAmt) : '';
    final fields = <Widget>[
      if (item.shape.trim().isNotEmpty) _value(item.shape.trim()),
      if (item.size.trim().isNotEmpty) _value(item.size.trim()),
      if (item.color.trim().isNotEmpty) _value(item.color.trim()),
      if (item.clarity.trim().isNotEmpty) _value(item.clarity.trim()),
      if (!showDiamondAndGrowth && item.diamondType.trim().isNotEmpty)
        _value(item.diamondType.trim()),
      if (item.category.trim().isNotEmpty) _value(item.category.trim()),
      if (item.sievesName.trim().isNotEmpty)
        _titledValue('Sieve', item.sievesName.trim()),
    ];
    final metrics = <TextSpan>[
      if (item.pcs > 0) _titledSpan('Pcs', item.pcs.toStringAsFixed(0)),
      if (item.carat > 0) _titledSpan('Carat', item.carat.toStringAsFixed(3)),
      if (item.rate > 0) _titledSpan('PPC', _money(item.rate)),
      if (amount.isNotEmpty) _titledSpan('Amt', amount, highlight: true),
    ];
    final typeValues = showDiamondAndGrowth
        ? [
            item.diamondType.trim(),
            item.growthType.trim(),
          ].where((v) => v.isNotEmpty).toList()
        : const <String>[];

    final sections = <Widget>[
      if (packetName.isNotEmpty)
        Text(
          packetName,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            color: AppColors.textPrimary,
            fontSize: 13,
            height: 1.3,
          ),
        ),
      for (var i = 0; i < fields.length; i += 2)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: fields[i]),
            const SizedBox(width: 8),
            Expanded(
              child: i + 1 < fields.length
                  ? fields[i + 1]
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      if (typeValues.isNotEmpty)
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _value(typeValues[0])),
            const SizedBox(width: 8),
            Expanded(
              child: typeValues.length > 1
                  ? _value(typeValues[1])
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      if (metrics.isNotEmpty) _MetricLine(spans: metrics),
    ];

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
          for (var i = 0; i < sections.length; i++) ...[
            if (i > 0) const SizedBox(height: 6),
            sections[i],
          ],
        ],
      ),
    );
  }

  Widget _value(String value, {bool bold = false}) {
    return Text(
      value,
      style: TextStyle(
        fontFamily: bold
            ? FontFamily.montserratSemiBold
            : FontFamily.montserratMedium,
        color: AppColors.textPrimary,
        fontSize: 11,
        height: 1.3,
      ),
    );
  }

  Widget _titledValue(String label, String value) {
    return Text.rich(_titledSpan(label, value));
  }
}

TextSpan _titledSpan(String label, String value, {bool highlight = false}) {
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
          fontFamily: highlight
              ? FontFamily.montserratBold
              : FontFamily.montserratSemiBold,
          color: highlight ? AppColors.primary : AppColors.textPrimary,
          fontSize: 11,
          height: 1.3,
        ),
      ),
    ],
  );
}

class _MetricLine extends StatelessWidget {
  const _MetricLine({required this.spans});

  final List<TextSpan> spans;

  static const double _gap = 14;

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final baseStyle = DefaultTextStyle.of(context).style;
    final textDirection = Directionality.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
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
          return Wrap(
            spacing: _gap,
            runSpacing: 6,
            children: [for (final span in spans) Text.rich(span)],
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < spans.length; i += 2) ...[
              if (i > 0) const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: Text.rich(spans[i])),
                  const SizedBox(width: 8),
                  Expanded(
                    child: i + 1 < spans.length
                        ? Text.rich(spans[i + 1])
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ],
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

double _weighted<T>(
  List<T> rows,
  double Function(T row) rateOf,
  double Function(T row) ctsOf,
) {
  var weighted = 0.0;
  var cts = 0.0;
  for (final row in rows) {
    final rowCts = ctsOf(row);
    final rate = rateOf(row);
    if (rowCts <= 0 || rate == 0) continue;
    weighted += rate * rowCts;
    cts += rowCts;
  }
  return cts > 0 ? weighted / cts : 0;
}

String _money(double value, [String currency = '']) {
  final code = currency.trim().isEmpty ? 'USD' : currency.trim();
  final symbol = code.toUpperCase() == 'USD' ? '\$' : '$code ';
  return '$symbol${value.toStringAsFixed(2)}';
}
