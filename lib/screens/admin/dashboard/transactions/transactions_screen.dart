import 'package:diamax_flutter/models/admin_transaction_memo_model.dart';
import 'package:diamax_flutter/providers/admin_transaction_provider.dart';
import 'package:diamax_flutter/screens/admin/dashboard/transactions/transation_detail_screen.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/admin_transaction_sale_model.dart';
import '../CommonScaffold.dart';

enum TransactionType { sale, memo, hold }

class TransactionItem {
  final TransactionType type;
  final String code;
  final String date;
  final String party;
  final String amount;

  const TransactionItem({
    required this.type,
    required this.code,
    required this.date,
    required this.party,
    required this.amount,
  });
}

class TransactionsScreen extends StatefulWidget {
  final VoidCallback? onBackTap;
  final VoidCallback? onMenuTap;

  const TransactionsScreen({super.key, this.onBackTap, this.onMenuTap});

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int selectedTab = 0;

  final Color blue = AppColors.primary;
  final Color orange = AppColors.accentDark;
  final Color purple = AppColors.primaryLight;

  static const List<String> _tabs = ['Sales', 'Memo', 'Hold'];

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor =>
      AppColors.secondary.withValues(alpha: 0.85);

  final List<TransactionItem> _items = const [
    TransactionItem(
      type: TransactionType.sale,
      code: 'PS/1473',
      date: '30/11/2026',
      party: 'AKL Jewellers',
      amount: '₹2,45,000',
    ),
    TransactionItem(
      type: TransactionType.memo,
      code: 'M/954',
      date: '30/11/2026',
      party: 'XYZ Diamonds',
      amount: '₹85,000',
    ),
    TransactionItem(
      type: TransactionType.hold,
      code: 'H/203',
      date: '30/11/2026',
      party: 'Ramesh Gems',
      amount: '₹1,20,000',
    ),
    TransactionItem(
      type: TransactionType.sale,
      code: 'PS/1472',
      date: '30/11/2026',
      party: 'Pooja Jewellery',
      amount: '₹3,10,000',
    ),
    TransactionItem(
      type: TransactionType.memo,
      code: 'M/953',
      date: '30/11/2026',
      party: 'Shree Gems',
      amount: '₹75,000',
    ),
    TransactionItem(
      type: TransactionType.sale,
      code: 'PS/1471',
      date: '30/11/2026',
      party: 'Diamond Mart',
      amount: '₹1,75,000',
    ),
  ];

  List<TransactionItem> get _filtered {
    switch (selectedTab) {
      case 0:
        return _items
            .where((e) => e.type == TransactionType.sale)
            .toList();
      case 1:
        return _items
            .where((e) => e.type == TransactionType.memo)
            .toList();
      case 2:
        return _items
            .where((e) => e.type == TransactionType.hold)
            .toList();
      default:
        return [];
    }
  }

  // TOTAL SUMMARY DATA

  double get _totalAmount {
    return _filtered.fold(
      0,
          (sum, item) {
        final amount = item.amount
            .replaceAll('₹', '')
            .replaceAll(',', '')
            .trim();
        return sum + (double.tryParse(amount) ?? 0);
      },
    );
  }

  String _formattedAmount(double value) {
    final amount = value.toInt().toString();
    final buffer = StringBuffer();

    for (int i = 0; i < amount.length; i++) {
      buffer.write(amount[i]);

      final remaining = amount.length - i - 1;

      if (remaining > 0 && remaining % 2 == 1) {
        buffer.write(',');
      }
    }

    return '₹$buffer';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminTransactionProvider>();
    final isSaleTab = selectedTab == 0;
    final isMemoTab = selectedTab == 1;
    final memoList = provider.memoList;
    final saleList = provider.saleList;
    final list = _filtered;

    final int totalOrders =
    isSaleTab ? saleList.length : isMemoTab ? memoList.length : list.length;
    final String summaryTotal = isSaleTab
        ? '\$${provider.saleTotalAmount.toStringAsFixed(2)}'
        : isMemoTab
        ? '\$${provider.memoTotalAmount.toStringAsFixed(2)}'
        : _formattedAmount(_totalAmount);

    return CommonScaffold(
      title: 'Transactions',
      onMenuTap: widget.onMenuTap,
      onBackTap: widget.onBackTap,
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

                // SUMMARY STATISTICS
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                  child: _buildSummary(
                    totalOrders: totalOrders,
                    totalAmount: summaryTotal,
                  ),
                ),

                Expanded(
                  child: isSaleTab
                      ? _buildSaleList(provider, saleList)
                      :isMemoTab
                      ? _buildMemoList(provider, memoList)
                      :(list.isEmpty
                            ? _buildEmpty()
                            : ListView.separated(
                                physics: const BouncingScrollPhysics(),
                                padding: const EdgeInsets.fromLTRB(
                                  20,
                                  10,
                                  20,
                                  115,
                                ),
                                itemCount: list.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, i) =>
                                    _transactionCard(list[i]),
                              )),
                ),
              ],
            ),
          ),
          if (isSaleTab && provider.isSaleLoading)
            const FullScreenLoader(message: 'Loading sales...'),
          if (isMemoTab && provider.isMemoLoading)
            const FullScreenLoader(message: 'Loading memos...'),
        ],
      ),
    );
  }

  Widget _buildMemoList(
    AdminTransactionProvider memoProvider,
    List<AdminMemoSummary> memoList,
  ) {
    if (memoProvider.isMemoLoading) {
      return const SizedBox.shrink();
    }
    if (memoProvider.memoError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            memoProvider.memoError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }
    if (memoList.isEmpty) {
      return _buildEmpty();
    }
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<AdminTransactionProvider>()
          .loadMemoSummary(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: memoList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _memoCard(memoList[i]),
      ),
    );
  }

  Widget _memoCard(AdminMemoSummary memo) {
    final color = _colorFor(TransactionType.memo);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        final adminProvider = context.read<AdminTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: adminProvider,
              child: TransactionDetailScreen(
                memoSummary: memo,
                item: TransactionItem(
                  type: TransactionType.memo,
                  code: memo.memoNo,
                  date: memo.memoDate,
                  party: memo.partyName,
                  amount: '\$${memo.netAmt.toStringAsFixed(2)}',
                ),
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Icon(
                _iconFor(TransactionType.memo),
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    memo.partyName.isNotEmpty ? memo.partyName : '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: _textPrimary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${memo.memoNo} • ${memo.status}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      color: _textPrimary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${memo.memoDate} • ${memo.totalPacketPcs} Pcs • ${memo.totalCarat.toStringAsFixed(3)} Cts',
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
            Icon(
              Icons.chevron_right_rounded,
              color: _textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSaleList(
      AdminTransactionProvider provider,
      List<AdminSaleInvoiceSummary> saleList,
      ) {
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
    if (saleList.isEmpty) return _buildEmpty();
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<AdminTransactionProvider>()
          .loadSaleSummary(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: saleList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => _saleCard(saleList[i]),
      ),
    );
  }

  Widget _saleCard(AdminSaleInvoiceSummary sale) {
    final color = _colorFor(TransactionType.sale);
    final amount = '\$${sale.netAmt.toStringAsFixed(2)}';

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        final adminProvider = context.read<AdminTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: adminProvider,
              child: TransactionDetailScreen(
                item: TransactionItem(
                  type: TransactionType.sale,
                  code: sale.invoiceNo,
                  date: sale.invoiceDate,
                  party: sale.partyName,
                  amount: amount,
                ),
              ),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Icon(_iconFor(TransactionType.sale), color: color, size: 30),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    sale.partyName.isNotEmpty ? sale.partyName : '-',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: _textPrimary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${sale.invoiceNo} • ${sale.status}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      color: _textPrimary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${sale.invoiceDate} • ${sale.totalPacketPcs} Pcs • ${sale.totalCarat.toStringAsFixed(3)} Cts',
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
              amount,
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

  // SEGMENTED TABS

  Widget _buildTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _borderColor.withValues(alpha: 0.6),
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / _tabs.length;

          return SizedBox(
            height: 42,
            child: Stack(
              children: [
                // Sliding selected border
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
                      border: Border.all(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Tab labels
                Row(
                  children: List.generate(_tabs.length, (i) {
                    final selected = selectedTab == i;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => selectedTab = i);
                          final p = context.read<AdminTransactionProvider>();
                          if (i == 0) p.loadSaleSummary();
                          if (i == 1) p.loadMemoSummary();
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

  Widget _buildSummary({
    required int totalOrders,
    required String totalAmount,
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
                Text(
                  'Total ${_tabs[selectedTab]} Amount',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 11,
                    color: _textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  totalAmount,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratExtraBold,
                    fontSize: 20,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '$totalOrders Orders',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 11,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() {
    return Container(
      width: 1,
      height: 40,
      margin: const EdgeInsets.symmetric(horizontal: 10),
      color: Colors.white.withValues(alpha: 0.25),
    );
  }

  Widget _summaryItem({
    required IconData icon,
    required String value,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: Colors.white, size: 20),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratExtraBold,
                    fontSize: 17,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: TextStyle(
                  fontFamily: FontFamily.montserratMedium,
                  fontSize: 10,
                  color: Colors.white.withValues(alpha: 0.75),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // CARD DECORATION

  BoxDecoration _cardDecoration({double radius = 18}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDark.withValues(alpha: 0.045),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Color _colorFor(TransactionType t) {
    switch (t) {
      case TransactionType.sale:
        return blue;
      case TransactionType.memo:
        return purple;
      case TransactionType.hold:
        return orange;
    }
  }

  IconData _iconFor(TransactionType t) {
    switch (t) {
      case TransactionType.sale:
        return Icons.shopping_cart_rounded;
      case TransactionType.memo:
        return Icons.description_rounded;
      case TransactionType.hold:
        return Icons.hourglass_bottom_rounded;
    }
  }

  String _labelFor(TransactionType t) {
    switch (t) {
      case TransactionType.sale:
        return 'Sale';
      case TransactionType.memo:
        return 'Memo';
      case TransactionType.hold:
        return 'Hold';
    }
  }

  // TRANSACTION CARD

  Widget _transactionCard(TransactionItem item) {
    final color = _colorFor(item.type);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TransactionDetailScreen(item: item),
          ),
        );
        },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            SizedBox(
              width: 42,
              child: Icon(
                _iconFor(item.type),
                color: color,
                size: 30,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.party,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      color: _textPrimary,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.code,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      color: _textPrimary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${item.date} • ${item.party}',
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
              item.amount,
              maxLines: 1,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: _textPrimary,
                fontSize: 11,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              color: _textSecondary,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  // EMPTY STATE

  Widget _buildEmpty() {
    return Center(
      child: Text(
        'No transactions found',
        style: TextStyle(
          fontFamily: FontFamily.montserratMedium,
          color: _textSecondary,
          fontSize: 12,
        ),
      ),
    );
  }
}