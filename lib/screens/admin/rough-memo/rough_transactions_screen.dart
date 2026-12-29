import 'package:diamax_flutter/models/jewellery_memo_model.dart'; // jewelleryStatusColor
import 'package:diamax_flutter/models/rough_memo_model.dart';
import 'package:diamax_flutter/providers/rough_transaction_provider.dart';
import 'package:diamax_flutter/screens/admin/rough-memo/rough_sale_invoice_detail_screen.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/utills/app_permissions.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/rough_sale_invoice_model.dart';
import '../dashboard/CommonScaffold.dart';
import 'rough_memo_detail_screen.dart';

class RoughTransactionsScreen extends StatefulWidget {
  final bool embedded;
  final String searchQuery;
  final ValueChanged<int>? onTabChanged;

  const RoughTransactionsScreen({
    super.key,
    this.embedded = false,
    this.searchQuery = '',
    this.onTabChanged,
  });

  @override
  State<RoughTransactionsScreen> createState() =>
      _RoughTransactionsScreenState();
}

class _RoughTransactionsScreenState extends State<RoughTransactionsScreen> {
  int selectedTab = 0;
  // Legacy: static const List<String> _tabs = ['Memo', 'Sale'];
  List<TxnTab> get _tabs => AppPermissions.roughTabs;

  String get _activeTabId {
    final tabs = _tabs;
    if (tabs.isEmpty) return '';
    return tabs[selectedTab.clamp(0, tabs.length - 1)].id;
  }

  static const Color _dueColor = Color(0xFFE58A32);

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  bool _matchesSearch(String party, String no) {
    final q = widget.searchQuery.trim().toLowerCase();
    if (q.isEmpty) return true;
    return party.toLowerCase().contains(q) || no.toLowerCase().contains(q);
  }

  void _loadTab(String tabId, {bool forceRefresh = false}) {
    final p = context.read<RoughTransactionProvider>();
    if (tabId == AppPermissions.tabMemo) {
      p.loadMemoSummary(forceRefresh: forceRefresh);
    } else if (tabId == AppPermissions.tabSale) {
      p.loadSaleSummary(forceRefresh: forceRefresh);
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final tabs = _tabs;
      if (tabs.isEmpty) return;
      _loadTab(tabs.first.id, forceRefresh: true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final content = _buildContent(context);
    if (widget.embedded) return content;

    final provider = context.watch<RoughTransactionProvider>();
    final activeTabId = _activeTabId;
    String? loaderMessage;
    if (activeTabId == AppPermissions.tabMemo && provider.isMemoLoading) {
      loaderMessage = 'Loading memos...';
    } else if (activeTabId == AppPermissions.tabSale &&
        provider.isSaleLoading) {
      loaderMessage = 'Loading sales...';
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        CommonScaffold(
          title: 'Rough Transactions',
          showBack: true,
          onBackTap: () => Navigator.pop(context),
          body: content,
        ),
        if (loaderMessage != null) FullScreenLoader(message: loaderMessage),
      ],
    );
  }

  Widget _buildContent(BuildContext context) {
    final provider = context.watch<RoughTransactionProvider>();
    final tabs = _tabs;
    final activeTabId = _activeTabId;
    final isMemoTab = activeTabId == AppPermissions.tabMemo;
    final isSaleTab = activeTabId == AppPermissions.tabSale;

    if (tabs.isEmpty) {
      return Center(
        child: Text(
          'No rough transaction tabs enabled',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 13,
            color: _textSecondary,
          ),
        ),
      );
    }

    return Container(
      color: AppColors.background,
      child: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(
              20,
              widget.embedded ? 8 : 14,
              20,
              6,
            ),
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
                subLabel:
                    '${provider.memoTotalCarat.toStringAsFixed(2)} ct total',
              ),
            )
          else if (isSaleTab)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
              child: _buildSummary(
                title: 'Total Sale Amount',
                totalAmount:
                    '\$${provider.saleTotalAmount.toStringAsFixed(2)}',
                countLabel: '${provider.saleList.length} Sales',
                subLabel:
                    '${provider.saleTotalCarat.toStringAsFixed(2)} ct total',
                // extraLabel: provider.saleTotalOutstanding > 0
                //     ? 'Due: \$${provider.saleTotalOutstanding.toStringAsFixed(2)}'
                //     : null,
              ),
            ),
          Expanded(
            child: isMemoTab
                ? _buildMemoList(provider)
                : _buildSaleList(provider),
          ),
        ],
      ),
    );
  }

  // ---------- Tabs ----------
  Widget _buildTabs() {
    final tabs = _tabs;
    if (tabs.isEmpty) return const SizedBox.shrink();
    final safeIndex = selectedTab.clamp(0, tabs.length - 1);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: _borderColor.withValues(alpha: 0.6)),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / tabs.length;
          return SizedBox(
            height: 42,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  left: safeIndex * segmentWidth,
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
                  children: List.generate(tabs.length, (i) {
                    final selected = safeIndex == i;
                    final tab = tabs[i];
                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (selectedTab == i) return;
                          setState(() => selectedTab = i);
                          widget.onTabChanged?.call(i);
                          _loadTab(tab.id, forceRefresh: true);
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
                            child: Text(tab.label),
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
    String? subLabel,
    String? extraLabel,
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
                if (subLabel != null) ...[
                  const SizedBox(height: 2),
                  Text(subLabel,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        fontSize: 10,
                        color: _textSecondary,
                      )),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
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
              // if (extraLabel != null) ...[
              //   const SizedBox(height: 6),
              //   Text(extraLabel,
              //       style: TextStyle(
              //         fontFamily: FontFamily.montserratBold,
              //         fontSize: 10,
              //         color: _dueColor,
              //       )),
              // ],
            ],
          ),
        ],
      ),
    );
  }

  // ---------- Memo list ----------
  Widget _buildMemoList(RoughTransactionProvider provider) {
    if (provider.isMemoLoading) return const SizedBox.shrink();

    if (provider.memoError != null) return _buildError(provider.memoError!);

    final list = provider.memoList
        .where((m) => _matchesSearch(m.partyName, m.memoNo))
        .toList();
    if (list.isEmpty) return _buildEmpty('No rough memos found');

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<RoughTransactionProvider>()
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

  Widget _memoCard(AdminRoughMemoSummary memo) {
    final statusColor = jewelleryStatusColor(memo.status);

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: () {
        final provider = context.read<RoughTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: provider,
              child: RoughMemoDetailScreen(memo: memo),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            // SizedBox(
            //   width: 42,
            //   child: Icon(Icons.hexagon_outlined,
            //       color: AppColors.primaryLight, size: 30),
            // ),
            // const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _partyText(memo.partyName),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(child: _numberText(memo.memoNo)),
                      const SizedBox(width: 6),
                      _statusChip(memo.status, statusColor),
                    ],
                  ),
                  const SizedBox(height: 3),
                  _metaText(
                    '${memo.memoDate} • ${memo.totalStone} Stones • '
                        '${memo.totalCarat.toStringAsFixed(2)} ct • '
                        '\$${memo.pricePerCts.toStringAsFixed(2)}/ct',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _amountText('\$${memo.netAmt.toStringAsFixed(2)}'),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: _textSecondary, size: 22),
          ],
        ),
      ),
    );
  }

  // ---------- Sale list ----------
  Widget _buildSaleList(RoughTransactionProvider provider) {
    if (provider.isSaleLoading) return const SizedBox.shrink();

    if (provider.saleError != null) return _buildError(provider.saleError!);

    final list = provider.saleList
        .where((s) => _matchesSearch(s.partyName, s.saleInvoiceNo))
        .toList();
    if (list.isEmpty) return _buildEmpty('No rough sales found');

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<RoughTransactionProvider>()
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

  Widget _saleCard(AdminRoughSaleSummary sale) {
    final statusColor = jewelleryStatusColor(sale.status);

    return InkWell(
      onTap: () {
        final provider = context.read<RoughTransactionProvider>();
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChangeNotifierProvider.value(
              value: provider,
              child: RoughSaleDetailScreen(sale: sale),
            ),
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: _cardDecoration(),
        child: Row(
          children: [
            // SizedBox(
            //   width: 42,
            //   child: Icon(Icons.shopping_cart_rounded,
            //       color: AppColors.primary, size: 28),
            // ),
            // const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _partyText(sale.partyName),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      Flexible(child: _numberText(sale.saleInvoiceNo)),
                      const SizedBox(width: 6),
                      _statusChip(sale.status, statusColor),
                    ],
                  ),
                  const SizedBox(height: 3),
                  _metaText(
                    '${sale.saleInvoiceDate} • ${sale.totalPcs} Pcs • '
                        '${sale.totalCts.toStringAsFixed(2)} ct • '
                        '\$${sale.pricePerCts.toStringAsFixed(2)}/ct',
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _amountText('\$${sale.netAmt.toStringAsFixed(2)}'),
                // if (sale.outstandingAmount > 0) ...[
                //   const SizedBox(height: 2),
                //   Text(
                //     'Due: \$${sale.outstandingAmount.toStringAsFixed(2)}',
                //     maxLines: 1,
                //     style: TextStyle(
                //       fontFamily: FontFamily.montserratMedium,
                //       color: _dueColor,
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

  // ---------- Shared bits ----------
  BoxDecoration _cardDecoration({double radius = 18}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDark.withValues(alpha: 0.045),
          blurRadius: 5,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }

  Widget _partyText(String name) => Text(
    name.trim().isNotEmpty ? name : '-',
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: FontFamily.montserratBold,
      color: _textPrimary,
      fontSize: 11,
    ),
  );

  Widget _numberText(String text) => Text(
    text,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: TextStyle(
      fontFamily: FontFamily.montserratSemiBold,
      color: _textPrimary,
      fontSize: 10,
    ),
  );

  Widget _statusChip(String status, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      status,
      style: TextStyle(
        fontFamily: FontFamily.montserratBold,
        fontSize: 8,
        color: color,
      ),
    ),
  );

  Widget _metaText(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerLeft,
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: FontFamily.montserratRegular,
        color: _textSecondary,
        fontSize: 9,
      ),
    ),
  );

  Widget _amountText(String text) => FittedBox(
    fit: BoxFit.scaleDown,
    alignment: Alignment.centerRight,
    child: Text(
      text,
      maxLines: 1,
      style: TextStyle(
        fontFamily: FontFamily.montserratBold,
        color: _textPrimary,
        fontSize: 11,
      ),
    ),
  );

  Widget _buildError(String message) => Center(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: FontFamily.montserratMedium,
          color: _textSecondary,
        ),
      ),
    ),
  );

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