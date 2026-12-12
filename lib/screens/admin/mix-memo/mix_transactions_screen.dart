import 'package:diamax_flutter/models/jewellery_memo_model.dart'; // jewelleryStatusColor
import 'package:diamax_flutter/models/mix_memo_model.dart';
import 'package:diamax_flutter/providers/mix_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/mix_sale_invoice_model.dart';
import '../dashboard/CommonScaffold.dart';
import 'mix_memo_detail_screen.dart';
import 'mix_sale_detail_screen.dart';

class MixTransactionsScreen extends StatefulWidget {
  const MixTransactionsScreen({super.key});

  @override
  State<MixTransactionsScreen> createState() => _MixTransactionsScreenState();
}

class _MixTransactionsScreenState extends State<MixTransactionsScreen> {
  int selectedTab = 0;
  static const List<String> _tabs = ['Memo', 'Sale Invoice'];

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MixTransactionProvider>().loadMemoSummary();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MixTransactionProvider>();
    final isMemoTab = selectedTab == 0;
    final isSaleTab = selectedTab == 1;

    return CommonScaffold(
      title: 'Mix Transactions',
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
                  child: _buildTabs(),
                ),
                if (isMemoTab)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                    child: _buildSummary(
                      title: 'Total Memo Amount',
                      totalAmount:
                      '\$${provider.memoTotalAmount.toStringAsFixed(2)}',
                      countLabel: '${provider.memoList.length} Memos',
                    ),
                  )
                else if (isSaleTab)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                    child: _buildSummary(
                      title: 'Total Sale Amount',
                      totalAmount: '\$${provider.saleTotalAmount.toStringAsFixed(2)}',
                      countLabel: '${provider.saleList.length} Sales',
                    ),
                  ),
                Expanded(
                  child: isMemoTab
                      ? _buildMemoList(provider)
                      : _buildSaleList(provider),
                ),
              ],
            ),
          ),
          if (isMemoTab && provider.isMemoLoading)
            const FullScreenLoader(message: 'Loading memos...'),
          if (isSaleTab && provider.isSaleLoading)
            const FullScreenLoader(message: 'Loading sales...'),
        ],
      ),
    );
  }

  // ---------- Tabs ----------
  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _borderColor.withValues(alpha: 0.6)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / _tabs.length;
          return SizedBox(
            height: 42,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  left: selectedTab * segmentWidth,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.primary, width: 1),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(_tabs.length, (i) {
                    final selected = selectedTab == i;
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (selectedTab == i) return;
                          setState(() => selectedTab = i);
                          if (i == 0) {
                            context
                                .read<MixTransactionProvider>()
                                .loadMemoSummary(forceRefresh: true);
                          } else if (i == 1) {
                            context.read<MixTransactionProvider>().loadSaleSummary(forceRefresh: true);
                          }
                        },
                        child: Center(
                          child: AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: TextStyle(
                              fontFamily: selected
                                  ? FontFamily.montserratBold
                                  : FontFamily.montserratMedium,
                              fontSize: 11,
                              color: selected
                                  ? AppColors.primary
                                  : _textSecondary,
                            ),
                            child: Text(_tabs[i]),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ---------- Summary ----------
  Widget _buildSummary({
    required String title,
    required String totalAmount,
    required String countLabel,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratMedium,
                      fontSize: 11,
                      color: _textSecondary,
                    )),
                const SizedBox(height: 4),
                Text(totalAmount,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratExtraBold,
                      fontSize: 20,
                      color: AppColors.primary,
                    )),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(countLabel,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 11,
                  color: AppColors.primary,
                )),
          ),
        ],
      ),
    );
  }

  // ---------- Memo list ----------
  Widget _buildMemoList(MixTransactionProvider provider) {
    if (provider.isMemoLoading) return const SizedBox.shrink();

    if (provider.memoError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            provider.memoError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }

    final list = provider.memoList;
    if (list.isEmpty) return _buildEmpty('No mix memos found');

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<MixTransactionProvider>()
          .loadMemoSummary(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        addAutomaticKeepAlives: false,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RepaintBoundary(child: _memoCard(list[i])),
      ),
    );
  }

  Widget _memoCard(AdminMixMemoSummary memo) {
    final statusColor = jewelleryStatusColor(memo.status);

    return InkWell(
      onTap: () {
        final provider = context.read<MixTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: provider,
              child: MixMemoDetailScreen(memo: memo),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.045),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Icon(Icons.diamond_outlined,
                  color: AppColors.primaryLight, size: 30),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memo.partyName.trim().isNotEmpty ? memo.partyName : '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: _textPrimary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          memo.memoNo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            color: _textPrimary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          memo.status,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratBold,
                            fontSize: 8,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${memo.memoDate} • ${memo.totalStone} Stones • '
                        '${memo.totalCarat.toStringAsFixed(2)} ct • '
                        '\$${memo.pricePerCts.toStringAsFixed(2)}/ct',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratRegular,
                      color: _textSecondary,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '\$${memo.netAmt.toStringAsFixed(2)}',
              maxLines: 1,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: _textPrimary,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: _textSecondary, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleList(MixTransactionProvider provider) {
    if (provider.isSaleLoading) return const SizedBox.shrink();

    if (provider.saleError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            provider.saleError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }

    final list = provider.saleList;
    if (list.isEmpty) return _buildEmpty('No mix sales found');

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<MixTransactionProvider>()
          .loadSaleSummary(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        addAutomaticKeepAlives: false,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RepaintBoundary(child: _saleCard(list[i])),
      ),
    );
  }

  Widget _saleCard(AdminMixSaleSummary sale) {
    final statusColor = jewelleryStatusColor(sale.status);

    return InkWell(
      onTap: () {
        final provider = context.read<MixTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: provider,
              child: MixSaleDetailScreen(sale: sale),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: _borderColor),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.045),
              blurRadius: 5,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Icon(Icons.shopping_cart_rounded,
                  color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.partyName.trim().isNotEmpty ? sale.partyName : '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: _textPrimary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          sale.saleInvoiceNo,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            color: _textPrimary,
                            fontSize: 10,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: statusColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          sale.status,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratBold,
                            fontSize: 8,
                            color: statusColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${sale.saleInvoiceDate} • ${sale.totalPcs} Pcs • '
                        '${sale.totalCts.toStringAsFixed(2)} ct • '
                        '\$${sale.pricePerCts.toStringAsFixed(2)}/ct',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratRegular,
                      color: _textSecondary,
                      fontSize: 9,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  '\$${sale.netAmt.toStringAsFixed(2)}',
                  maxLines: 1,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: _textPrimary,
                    fontSize: 11,
                  ),
                ),
                // if (sale.outstandingAmount > 0) ...[
                //   const SizedBox(height: 2),
                //   Text(
                //     'Due: \$${sale.outstandingAmount.toStringAsFixed(2)}',
                //     maxLines: 1,
                //     style: TextStyle(
                //       fontFamily: FontFamily.montserratMedium,
                //       color: const Color(0xFFE58A32),
                //       fontSize: 8.5,
                //     ),
                //   ),
                // ],
              ],
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: _textSecondary, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(String text) => Center(
    child: Text(
      text,
      style: TextStyle(
        fontFamily: FontFamily.montserratMedium,
        color: _textSecondary,
        fontSize: 12,
      ),
    ),
  );
}