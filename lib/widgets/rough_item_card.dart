import 'package:diamax_flutter/models/rough_memo_model.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:flutter/material.dart';

import '../models/rough_sale_invoice_model.dart';

class RoughItemCard extends StatelessWidget {
  const RoughItemCard({
    super.key,
    required this.rejectionOrLot,
    required this.lotName,
    required this.rejeCateName,
    required this.mainLotNo,
    required this.categoryName,
    required this.sievesName,
    required this.packetNo,
    required this.pcs,
    required this.cts,
    required this.totalPricePerCts,
    required this.premium,
    required this.totalAmt,
    required this.stockCts,
    required this.stockAvgPrice,
  });

  factory RoughItemCard.fromMemo(AdminRoughMemoDetailItem i) => RoughItemCard(
    rejectionOrLot: i.rejectionOrLot,
    lotName: i.lotName,
    rejeCateName: i.rejeCateName,
    mainLotNo: i.mainLotNo,
    categoryName: i.categoryName,
    sievesName: i.sievesName,
    packetNo: i.packetNo,
    pcs: i.pcs,
    cts: i.cts,
    totalPricePerCts: i.totalPricePerCts,
    premium: i.premium,
    totalAmt: i.totalAmt,
    stockCts: i.stockCts,
    stockAvgPrice: i.stockAvgPrice,
  );

  factory RoughItemCard.fromSale(AdminRoughSaleDetailItem i) => RoughItemCard(
    rejectionOrLot: i.rejectionOrLot,
    lotName: i.lotName,
    rejeCateName: i.rejeCateName,
    mainLotNo: i.mainLotNo,
    categoryName: i.categoryName,
    sievesName: i.sievesName,
    packetNo: i.packetNo,
    pcs: i.pcs,
    cts: i.cts,
    totalPricePerCts: i.totalPricePerCts,
    premium: i.premium,
    totalAmt: i.totalAmt,
    stockCts: i.stockCts,
    stockAvgPrice: i.stockAvgPrice,
  );

  final String rejectionOrLot;
  final String lotName;
  final String rejeCateName;
  final String mainLotNo;
  final String categoryName;
  final String sievesName;
  final String packetNo;
  final int pcs;
  final double cts;
  final double totalPricePerCts;
  final double premium;
  final double totalAmt;
  final double stockCts;
  final double stockAvgPrice;

  static const Color _lotColor = Color(0xFF2E7D9B);
  static const Color _rejColor = Color(0xFFB06A2C);

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  bool get _isRejWise => rejectionOrLot.toLowerCase().contains('rej');

  String get _title {
    final t = _isRejWise ? rejeCateName : lotName;
    if (t.trim().isNotEmpty) return t.trim();
    if (mainLotNo.trim().isNotEmpty) return mainLotNo.trim();
    return '-';
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _isRejWise ? _rejColor : _lotColor;
    final typeLabel = rejectionOrLot.trim().isNotEmpty
        ? rejectionOrLot.trim()
        : (_isRejWise ? 'Rej Wise' : 'Lot Wise');

    final chips = <MapEntry<String, String>>[
      MapEntry('Main Lot', mainLotNo),
      MapEntry('Category', categoryName),
      MapEntry('Sieve', sievesName),
      MapEntry('Packet', packetNo),
    ].where((e) => e.value.trim().isNotEmpty).toList();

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
                  color: typeColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  _isRejWise
                      ? Icons.layers_outlined
                      : Icons.inventory_2_outlined,
                  size: 18,
                  color: typeColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 12,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 7, vertical: 2),
                      decoration: BoxDecoration(
                        color: typeColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        typeLabel,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          color: typeColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                '\$${totalAmt.toStringAsFixed(2)}',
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
          const SizedBox(height: 12),
          Divider(height: 1, color: _borderColor.withValues(alpha: 0.5)),
          const SizedBox(height: 12),
          Row(
            children: [
              _stat('Pcs', '$pcs'),
              _stat('Cts', cts.toStringAsFixed(2)),
              _stat('Rate/ct', '\$${totalPricePerCts.toStringAsFixed(2)}'),
              if (premium > 0) _stat('Premium', '${premium.toStringAsFixed(2)}%'),
            ],
          ),
          if (stockCts > 0) ...[
            const SizedBox(height: 10),
            Text(
              'Stock: ${stockCts.toStringAsFixed(2)} ct  •  '
                  'Avg \$${stockAvgPrice.toStringAsFixed(2)}/ct',
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                fontSize: 9,
                color: _textSecondary,
              ),
            ),
          ],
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

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 9,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 11,
              color: _textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}