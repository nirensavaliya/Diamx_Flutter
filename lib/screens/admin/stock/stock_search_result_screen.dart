import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:diamax_flutter/screens/admin/stock/stone_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/stock_model.dart';
import '../../../providers/stock_provider.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import 'export_to_excel_screen.dart';

class StockSearchResultScreen extends StatelessWidget {
  const StockSearchResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final stones = context.watch<StockProvider>().filteredStones;

    return CommonScaffold(
      title: "Search Result",
      showBack: true,
      body: Container(
        color: AppColors.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
          children: [
            _buildResultsHeader(context, stones.length),
            const SizedBox(height: 9),
            if (stones.isEmpty)
              _buildEmptyState()
            else
              ...stones.map(
                    (stone) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _StockCard(
                    item: stone,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => StoneDetailScreen(item: stone),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsHeader(BuildContext context, int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Search Results ($count Stones)',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 12.5,
              color: AppColors.text,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExportToExcelScreen(
                selectedRecords: count,
                onDownloadTap: () {},
                onShareTap: () {},
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5ED),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC8E6D0)),
            ),
            child: Row(
              children: [
                const Icon(Icons.table_view_rounded,
                    size: 14, color: AppColors.green),
                const SizedBox(width: 4),
                Text(
                  'Export Excel',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 9.5,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded,
              size: 38, color: AppColors.muted),
          const SizedBox(height: 9),
          Text(
            'No Stones Found',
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

class _StockCard extends StatelessWidget {
  final StockItem item;
  final VoidCallback? onTap;

  const _StockCard({
    required this.item,
    this.onTap,
  });

  static const Color _navy = Color(0xFF14233E);
  static const Color _blue = Color(0xFF1F6FEB);
  static const Color _border = Color(0xFFE8EBF2);

  @override
  Widget build(BuildContext context) {
    final status = _getStatusStyle(item.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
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
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _stoneInfoCell(
                                      'STONE ID',
                                      item.id,
                                      valueColor: _blue,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell('SHAPE', item.shape),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell('CARAT', item.carat),
                                  ),
                                  const SizedBox(width: 3),
                                  _StatusBadge(
                                    label: status.label,
                                    color: status.color,
                                  ),
                                ],
                              ),
                            ),
                            _stoneDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _stoneInfoCell('COLOR', item.color),
                                  ),
                                  Expanded(
                                    child:
                                    _stoneInfoCell('CLARITY', item.clarity),
                                  ),
                                  Expanded(
                                    child: _stoneInfoCell('CUT', item.cut),
                                  ),
                                ],
                              ),
                            ),
                            _stoneDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _stoneInfoCell(
                                      'RAP RATE',
                                      item.rapRate,
                                    ),
                                  ),
                                  Expanded(
                                    child: _stoneInfoCell(
                                      'AMOUNT',
                                      item.amount,
                                      valueColor: _blue,
                                      valueSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 26,
                          color: Color(0xFF858EA2),
                        ),
                      ),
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
        ),
      ),
    );
  }

  Widget _stoneInfoCell(
      String label,
      dynamic value, {
        Color? valueColor,
        double valueSize = 11,
      }) {
    final displayValue = value == null || value.toString().trim().isEmpty
        ? '-'
        : value.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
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
        Text(
          displayValue,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.w500,
            color: valueColor ?? _navy,
          ),
        ),
      ],
    );
  }



  Widget _stoneDivider() => Container(height: 0.7, color: _border);

  static _StatusStyle _getStatusStyle(StockStatus status) {
    switch (status) {
      case StockStatus.available:
        return const _StatusStyle('Available', Color(0xFF269B5B));
      case StockStatus.memo:
        return const _StatusStyle('Memo', Color(0xFFEF9B32));
      case StockStatus.hold:
        return const _StatusStyle('Hold', Color(0xFF9652D4));
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusStyle {
  final String label;
  final Color color;

  const _StatusStyle(this.label, this.color);
}