import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/mix_stock_model.dart';
import '../../../../providers/mix_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';
import '../../../../widgets/app_loader.dart';

class MixStockResultScreen extends StatelessWidget {
  const MixStockResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MixStockProvider>();
    final items = p.mixResults;
    final searching = p.isMixSearching;
    final totalRows = p.mixSummary?.totalRows ?? items.length;
    final itemCount = 1 + (items.isEmpty ? 1 : items.length);

    return CommonScaffold(
      title: 'Mix Result',
      showBack: true,
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: ListView.builder(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Column(
                      children: [
                        _header(totalRows),
                        if (items.isNotEmpty) ...[
                          const SizedBox(height: 9),
                          _summaryCard(items, totalRows),
                        ],
                      ],
                    ),
                  );
                }

                if (items.isEmpty) {
                  if (searching) return const SizedBox.shrink();
                  if (p.mixSearchError != null) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          p.mixSearchError!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratMedium,
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    );
                  }
                  return _emptyState();
                }

                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RepaintBoundary(
                    child: _MixStockCard(item: items[index - 1]),
                  ),
                );
              },
            ),
          ),
          if (searching) const FullScreenLoader(message: 'Searching mix...'),
        ],
      ),
    );
  }

  Widget _header(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Search Results ($count Packets)',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 12.5,
              color: AppColors.text,
            ),
          ),
        ),
      ],
    );
  }

  String _fmt(double v, {int decimals = 2}) {
    final fixed = v.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final withCommas = parts[0].replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
      (_) => ',',
    );
    return parts.length > 1 ? '$withCommas.${parts[1]}' : withCommas;
  }

  Widget _summaryCard(List<MixStockItem> items, int totalRows) {
    final pcs = items.fold(0.0, (s, e) => s + e.totalPcs);
    final cts = items.fold(0.0, (s, e) => s + e.totalCts);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          _summaryCell('PACKETS', '$totalRows'),
          _summaryCell('TOTAL PCS', _fmt(pcs, decimals: 0)),
          _summaryCell('TOTAL CTS', _fmt(cts)),
        ],
      ),
    );
  }

  Widget _summaryCell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w500,
              color: Color(0xFF9299A8),
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 2),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              maxLines: 1,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: Color(0xFF14233E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 38, color: AppColors.muted),
          const SizedBox(height: 9),
          Text(
            'No Mix Packets Found',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try changing your search filters.',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

class _MixStockCard extends StatelessWidget {
  final MixStockItem item;

  const _MixStockCard({required this.item});

  static const Color _navy = Color(0xFF14233E);
  static const Color _blue = Color(0xFF1F6FEB);
  static const Color _border = Color(0xFFE8EBF2);

  String _text(String value) => value.trim().isEmpty ? '-' : value;

  String _num(double value, {int decimals = 2}) {
    if (decimals == 0) return value.toStringAsFixed(0);
    return value.toStringAsFixed(decimals);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _border),
        boxShadow: [
          BoxShadow(
            color: _navy.withValues(alpha: 0.035),
            blurRadius: 7,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _text(item.packetName),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: _navy,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _text(item.diamondType),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: _blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 0.7, color: _border),
                  _row([
                    _cell('SHAPE', _text(item.shape)),
                    _cell('COLOR', _text(item.color)),
                    _cell('SIZE', _text(item.size)),
                    _cell('QUALITY', _text(item.quality)),
                  ]),
                  Container(height: 0.7, color: _border),
                  _row([
                    _cell('PCS', _num(item.pcs, decimals: 0)),
                    _cell('CTS', _num(item.cts)),
                    _cell('MEMO PCS', _num(item.memoPcs, decimals: 0)),
                    _cell('MEMO CTS', _num(item.memoCts)),
                  ]),
                  Container(height: 0.7, color: _border),
                  _row([
                    _cell('TOTAL PCS', _num(item.totalPcs, decimals: 0)),
                    _cell('TOTAL CTS', _num(item.totalCts)),
                    _cell('SHADE', _text(item.shade)),
                    _cell('CUT', _text(item.cut)),
                  ]),
                  Container(height: 0.7, color: _border),
                  _row([
                    _cell('CATEGORY', _text(item.category)),
                    _cell('LOCATION', _text(item.location)),
                    _cell('MIX CON', _text(item.mixConName)),
                    _cell('REMARKS', _text(item.remarks)),
                  ]),
                ],
              ),
            ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              width: 4,
              child: Container(color: const Color(0xFFF2C51D)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<Widget> cells) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
      child: Row(children: cells),
    );
  }

  Widget _cell(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 8,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9299A8),
              letterSpacing: 0.2,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: _navy,
            ),
          ),
        ],
      ),
    );
  }
}
