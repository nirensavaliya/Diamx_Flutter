import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:flutter/material.dart';

import '../../../../models/jewellery_stock_model.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';

class JewelleryStockDetailScreen extends StatelessWidget {
  final JewelleryStockItem item;

  const JewelleryStockDetailScreen({super.key, required this.item});

  String _money(double v) => v > 0 ? '\$${v.toStringAsFixed(2)}' : '';
  String _g(double v) => v > 0 ? '${v.toStringAsFixed(2)} g' : '';
  String _ct(double v) => v > 0 ? '${v.toStringAsFixed(2)} ct' : '';

  @override
  Widget build(BuildContext context) {
    final statusColor = jewelleryStockStatusColor(item.status);

    final jewelleryRows = <_Row>[
      _Row('Type', item.type),
      _Row('Sub Type', item.subType),
      _Row('Size', item.size),
      _Row('Location', item.location),
      _Row(
        'Lab',
        item.lab.isEmpty
            ? ''
            : (item.labReportNo.isEmpty
            ? item.lab
            : '${item.lab} #${item.labReportNo}'),
      ),
    ].where((r) => r.value.trim().isNotEmpty).toList();

    final metalRows = <_Row>[
      _Row('Metal', item.metal),
      _Row('Metal Weight', _g(item.metalWeight)),
      _Row(
        'Extra Metal',
        item.extraMetalWeight > 0
            ? '${item.extraMetalName.isEmpty ? '' : '${item.extraMetalName} • '}'
            '${item.extraMetalWeight.toStringAsFixed(2)} g'
            : '',
      ),
      _Row('Gross Weight', _g(item.grossWeight)),
      _Row('Metal Rate', _money(item.metalRate)),
      _Row('Metal Amount', _money(item.metalAmt)),
      _Row('Extra Metal Amount', _money(item.extraMetalAmt)),
    ].where((r) => r.value.isNotEmpty).toList();

    final diamondRows = <_Row>[
      _Row('Shape', item.shape),
      _Row('Color', item.color),
      _Row('Clarity', item.clarity),
      _Row('D. Type', item.diamondType),
      _Row('G. Type', item.growthType),
      _Row('Stone Pcs', item.stonePcs > 0 ? '${item.stonePcs}' : ''),
      _Row('Stone Weight', _ct(item.stoneWeight)),
      _Row('Diamond Rate', _money(item.diamondRate)),
      _Row('Stone Cost', _money(item.stoneCost)),
    ].where((r) =>
        r.label == 'D. Type' || r.label == 'G. Type' || r.value.isNotEmpty).toList();

    final priceRows = <_Row>[
      _Row('Metal Amount', _money(item.metalAmt + item.extraMetalAmt)),
      _Row('Stone Cost', _money(item.stoneCost)),
      _Row('Final Price', _money(item.price)),
    ].where((r) => r.value.isNotEmpty).toList();

    return CommonScaffold(
      title: item.jewelleryNo,
      showBack: true,
      body: Container(
        color: AppColors.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
          children: [
            _mediaCard(),
            const SizedBox(height: 10),
            _titleCard(statusColor),
            if (jewelleryRows.isNotEmpty)
              _section('Jewellery', Icons.auto_awesome_rounded, jewelleryRows),
            if (metalRows.isNotEmpty)
              _section('Metal', Icons.circle_outlined, metalRows),
            if (diamondRows.isNotEmpty)
              _section('Diamond', Icons.diamond_outlined, diamondRows),
            if (priceRows.isNotEmpty)
              _section('Price', Icons.payments_outlined, priceRows,
                  highlightLast: true),
          ],
        ),
      ),
    );
  }

  // ---------- Image / placeholder ----------
  Widget _mediaCard() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item.hasImage)
              Image.network(
                item.image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              )
            else
              _placeholder(),
            if (item.hasVideo)
              Positioned(
                right: 10,
                bottom: 10,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.black54,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.play_arrow_rounded,
                      color: Colors.white, size: 24),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navy.withValues(alpha: 0.08),
            const Color(0xFFDDAE55).withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome_rounded,
              size: 44, color: AppColors.navy),
          const SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Title ----------
  Widget _titleCard(Color statusColor) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.name,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.jewelleryNo,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    fontSize: 11,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 7, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        item.status,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 9.5,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                'PRICE',
                style: TextStyle(
                  fontFamily: FontFamily.montserratMedium,
                  fontSize: 9,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                '\$${item.price.toStringAsFixed(2)}',
                style: TextStyle(
                  fontFamily: FontFamily.montserratExtraBold,
                  fontSize: 18,
                  color: AppColors.primary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Sections ----------
  Widget _section(
      String title,
      IconData icon,
      List<_Row> rows, {
        bool highlightLast = false,
      }) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: AppColors.navy),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 12.5,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(height: 0.7, color: AppColors.border),
            const SizedBox(height: 4),
            for (var i = 0; i < rows.length; i++)
              _kv(rows[i], highlight: highlightLast && i == rows.length - 1),
          ],
        ),
      ),
    );
  }

  Widget _kv(_Row r, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              r.label,
              style: TextStyle(
                fontFamily: highlight
                    ? FontFamily.montserratBold
                    : FontFamily.montserratMedium,
                fontSize: 11,
                color: highlight ? AppColors.text : AppColors.textSecondary,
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
                fontFamily: highlight
                    ? FontFamily.montserratExtraBold
                    : FontFamily.montserratBold,
                fontSize: highlight ? 13 : 11.5,
                color: highlight ? AppColors.primary : AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AppColors.border),
  );
}

class _Row {
  const _Row(this.label, this.value);
  final String label;
  final String value;
}