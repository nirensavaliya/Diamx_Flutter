import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:diamax_flutter/screens/admin/stock/stone_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/stock_search_model.dart';
import '../../../providers/stock_provider.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../widgets/app_loader.dart';
import 'export_to_excel_screen.dart';

class StockSearchResultScreen extends StatefulWidget {
  const StockSearchResultScreen({super.key});

  @override
  State<StockSearchResultScreen> createState() =>
      _StockSearchResultScreenState();
}

class _StockSearchResultScreenState extends State<StockSearchResultScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    // Neeche 300px bachne par agla page
    if (_scroll.position.extentAfter < 1200) {
      context.read<StockProvider>().loadMoreStocks();
    }
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StockProvider>();
    final stones = provider.searchRows;
    final summary = provider.searchSummary;
    final totalRows = summary?.totalRows ?? stones.length;
    final isSearching = context.select<StockProvider, bool>((p) => p.isSearching);

    // 0 = header + summary, phir rows (ya empty state), phir bottom loader
    final bodyCount = stones.isEmpty ? 1 : stones.length;
    final itemCount = 1 + bodyCount + (provider.isMoreLoading ? 1 : 0);

    return CommonScaffold(
      title: "Search Result",
      showBack: true,
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: ListView.builder(
              controller: _scroll,
              cacheExtent: 800,
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
              itemCount: itemCount,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: Column(
                      children: [
                        _buildResultsHeader(context, totalRows),
                        if (summary != null) ...[
                          const SizedBox(height: 9),
                          _buildSummaryCard(summary),
                        ],
                      ],
                    ),
                  );
                }

                if (stones.isEmpty) {
                  if (isSearching) return const SizedBox.shrink();
                  if (provider.searchError != null) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 40,
                      ),
                      child: Center(
                        child: Text(
                          provider.searchError!,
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
                  return _buildEmptyState();
                }

                final i = index - 1;
                if (i >= stones.length) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5),
                      ),
                    ),
                  );
                }

                final stone = stones[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RepaintBoundary(
                    child: _StockCard(
                      item: stone,
                      // TODO: Stone detail API milne par yahan StoneDetailScreen kholna
                      onTap: (){
                        final p = context.read<StockProvider>();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(
                              value: p,
                              child: StoneDetailScreen(item: stone),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
          if (isSearching) const FullScreenLoader(message: 'Searching stock...'),

        ]

      ),
    );
  }

  // ---------- Header ----------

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

  // ---------- Summary ----------

  // 1234567.8 -> 1,234,567.80
  String _fmt(double v, {int decimals = 2}) {
    final fixed = v.toStringAsFixed(decimals);
    final parts = fixed.split('.');
    final neg = parts[0].startsWith('-');
    final digits = neg ? parts[0].substring(1) : parts[0];
    final withCommas = digits.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+$)'),
          (_) => ',',
    );
    final decimalPart = parts.length > 1 ? '.${parts[1]}' : '';
    return '${neg ? '-' : ''}$withCommas$decimalPart';
  }

  Widget _buildSummaryCard(StockSearchSummary s) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          Row(
            children: [
              _summaryCell('STONES', _fmt(s.totalRows.toDouble(), decimals: 0)),
              _summaryCell('CARAT', _fmt(s.weight, decimals: 3)),
              _summaryCell('LIVE RAP', '\$${_fmt(s.liveRap)}'),
            ],
          ),
          _summaryDivider(),
          Row(
            children: [
              _summaryCell(
                'SALE AMT',
                '\$${_fmt(s.saleAmt)}',
                valueColor: AppColors.primary,
              ),
              _summaryCell('SALE RATE', '\$${_fmt(s.saleRate)}'),
              _summaryCell('SALE DISC', '${_fmt(s.saleDisc)}%'),
            ],
          ),
          _summaryDivider(),
          Row(
            children: [
              _summaryCell('COST AMT', '\$${_fmt(s.costAmt)}'),
              _summaryCell('COST RATE', '\$${_fmt(s.costRate)}'),
              _summaryCell('COST DISC', '${_fmt(s.costDisc)}%'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryCell(String label, String value, {Color? valueColor}) {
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
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? const Color(0xFF14233E),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Container(height: 0.7, color: const Color(0xFFE8EBF2)),
  );

  // ---------- Empty ----------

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

// ======================= Stock Card =======================

class _StockCard extends StatelessWidget {
  final StockSearchRow item;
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
    final status = _getStatusStyle(item.stockStatus);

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
            clipBehavior: Clip.hardEdge,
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
                                      item.stoneNo,
                                      valueColor: _blue,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell('SHAPE', item.shape),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell(
                                      'CARAT',
                                      item.weight.toStringAsFixed(3),
                                    ),
                                  ),
                                  const SizedBox(width: 3),
                                  // "PENDING GRADING" jaise lambe status ke liye
                                  Flexible(
                                    flex: 3,
                                    child: _StatusBadge(
                                      label: status.label,
                                      color: status.color,
                                    ),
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
                                      'RATE',
                                      '\$${item.webRate.toStringAsFixed(2)}/ct',
                                    ),
                                  ),
                                  Expanded(
                                    child: _stoneInfoCell(
                                      'AMOUNT',
                                      '\$${item.webAmt.toStringAsFixed(2)}',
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
            fontWeight: FontWeight.w600,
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
            fontWeight: FontWeight.w700,
            color: valueColor ?? _navy,
          ),
        ),
      ],
    );
  }

  Widget _stoneDivider() => Container(height: 0.7, color: _border);

  /// API ki StockStatus string ko label + color me badalta hai.
  /// "PENDING GRADING" -> "Pending Grading"
  static _StatusStyle _getStatusStyle(String raw) {
    final text = raw.trim();
    if (text.isEmpty) return const _StatusStyle('-', Color(0xFF858EA2));

    final label = text
        .toLowerCase()
        .split(RegExp(r'\s+'))
        .map((w) => w.isEmpty ? w : '${w[0].toUpperCase()}${w.substring(1)}')
        .join(' ');

    final up = text.toUpperCase();
    Color color;
    if (up.contains('AVAILABLE')) {
      color = const Color(0xFF269B5B);
    } else if (up.contains('MEMO')) {
      color = const Color(0xFFEF9B32);
    } else if (up.contains('HOLD')) {
      color = const Color(0xFF9652D4);
    } else if (up.contains('SOLD')) {
      color = const Color(0xFFD64545);
    } else {
      color = const Color(0xFF1F6FEB); // Pending Grading, etc.
    }
    return _StatusStyle(label, color);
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
          Icon(Icons.circle, size: 7, color: color),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: color,
              ),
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