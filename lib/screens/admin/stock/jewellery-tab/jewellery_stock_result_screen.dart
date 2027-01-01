import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/jewellery_stock_model.dart';
import '../../../../providers/jewellery_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';
import '../../../../widgets/app_loader.dart';
import 'jewellery_stock_detail_screen.dart';

class JewelleryStockResultScreen extends StatefulWidget {
  const JewelleryStockResultScreen({super.key});

  @override
  State<JewelleryStockResultScreen> createState() =>
      _JewelleryStockResultScreenState();
}

class _JewelleryStockResultScreenState extends State<JewelleryStockResultScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.extentAfter < 1200) {
      context.read<JewelleryStockProvider>().loadMoreJewelleryStocks();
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
    final p = context.watch<JewelleryStockProvider>();
    final items = p.jewelleryResults;
    final searching = p.isJewellerySearching;
    final itemCount =
        1 + (items.isEmpty ? 1 : items.length) + (p.isJewelleryMoreLoading ? 1 : 0);

    return CommonScaffold(
      title: 'Jewellery Result',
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
                        _header(items.length),
                        if (items.isNotEmpty) ...[
                          const SizedBox(height: 9),
                          _summaryCard(p.jewellerySummary),
                        ],
                      ],
                    ),
                  );
                }

                if (items.isEmpty) {
                  if (searching) return const SizedBox.shrink();
                  if (p.jewellerySearchError != null) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text(
                          p.jewellerySearchError!,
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

                final i = index - 1;
                if (i >= items.length) {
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

                final item = items[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: RepaintBoundary(
                    child: _JewelleryCard(
                      item: item,
                      onTap: () {
                        final provider = context.read<JewelleryStockProvider>();
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ChangeNotifierProvider.value(
                              value: provider,
                              child: JewelleryStockDetailScreen(
                                stockId: item.stockId,
                                item: item,
                              ),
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
          if (searching)
            const FullScreenLoader(message: 'Searching jewellery...'),
        ],
      ),
    );
  }

  Widget _header(int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Search Results ($count Pieces)',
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

  Widget _summaryCard(JewelleryStockSummary s) {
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
              _summaryCell('PIECES', '${s.pieces}'),
              _summaryCell('METAL WT', '${_fmt(s.metalWeight)} g'),
              _summaryCell('DIAMOND', '${_fmt(s.stoneWeight)} ct'),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Container(height: 0.7, color: const Color(0xFFE8EBF2)),
          ),
          Row(
            children: [
              _summaryCell(
                'TOTAL PRICE',
                '\$${_fmt(s.totalPrice)}',
                valueColor: AppColors.primary,
              ),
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
          const Icon(Icons.search_off_rounded,
              size: 38, color: AppColors.muted),
          const SizedBox(height: 9),
          Text(
            'No Jewellery Found',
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

class _JewelleryCard extends StatelessWidget {
  final JewelleryStockItem item;
  final VoidCallback? onTap;

  const _JewelleryCard({required this.item, this.onTap});

  static const Color _navy = Color(0xFF14233E);
  static const Color _blue = Color(0xFF1F6FEB);
  static const Color _border = Color(0xFFE8EBF2);

  String _colorClarity() {
    if (item.color.isEmpty && item.clarity.isEmpty) return '';
    if (item.clarity.isEmpty) return item.color;
    if (item.color.isEmpty) return item.clarity;
    return '${item.color} / ${item.clarity}';
  }

  @override
  Widget build(BuildContext context) {
    final statusColor = jewelleryStockStatusColor(item.stockStatus);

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
                              padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.jewelleryName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w700,
                                            color: _navy,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          item.jewelleryNo,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 10.5,
                                            fontWeight: FontWeight.w600,
                                            color: _blue,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  _StatusBadge(
                                    label: item.stockStatus,
                                    color: statusColor,
                                  ),
                                ],
                              ),
                            ),
                            Container(height: 0.7, color: _border),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(child: _cell('TYPE', item.type)),
                                  Expanded(child: _cell('METAL', item.metal)),
                                  Expanded(
                                    child: _cell(
                                      'METAL WT',
                                      '${item.totalMetalWeight.toStringAsFixed(2)} g',
                                    ),
                                  ),
                                  Expanded(
                                    child: _cell(
                                      'DIAMOND',
                                      '${item.totalStoneWeight.toStringAsFixed(2)} ct',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(height: 0.7, color: _border),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(child: _cell('SHAPE', item.shape)),
                                  Expanded(
                                    child: _cell(
                                      'COLOR / CLARITY',
                                      _colorClarity(),
                                    ),
                                  ),
                                  Expanded(
                                    child: _cell(
                                      'FINAL COST',
                                      '\$${item.finalCost.toStringAsFixed(2)}',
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

  Widget _cell(
    String label,
    String value, {
    Color? valueColor,
    double valueSize = 11,
  }) {
    final display = value.trim().isEmpty ? '-' : value;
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
          display,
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
          Text(
            label,
            maxLines: 1,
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
