import 'package:diamax_flutter/models/admin_transaction_memo_model.dart';
import 'package:diamax_flutter/providers/admin_transaction_provider.dart';
import 'package:diamax_flutter/providers/jewellery_transaction_provider.dart';
import 'package:diamax_flutter/providers/mix_transaction_provider.dart';
import 'package:diamax_flutter/providers/rough_transaction_provider.dart';
import 'package:diamax_flutter/screens/admin/dashboard/transactions/transation_detail_screen.dart';
import 'package:diamax_flutter/screens/admin/jewellery/jewellery_transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/mix-memo/mix_transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/rough-memo/rough_transactions_screen.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/utills/app_permissions.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/admin_transaction_hold_model.dart';
import '../../../../models/admin_transaction_sale_model.dart';
import '../CommonScaffold.dart';

class _TxnModule {
  final String id;
  final String label;
  final IconData icon;

  const _TxnModule({
    required this.id,
    required this.label,
    required this.icon,
  });
}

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
  final bool showBack;

  const TransactionsScreen({
    super.key,
    this.onBackTap,
    this.onMenuTap,
    this.showBack = false,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  int selectedTab = 0;

  final Color blue = AppColors.primary;
  final Color orange = AppColors.accentDark;
  final Color purple = AppColors.primaryLight;

  // Legacy fixed labels (reference) — active stock tabs AppPermissions.stockTabs se.
  // static const List<String> _tabs = ['Sales', 'Memo', 'Hold'];

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  int _selectedCategory = 0;

  List<TxnTab> get _stockTabs => AppPermissions.stockTabs;

  List<TxnTab> get _currentTypeTabs =>
      AppPermissions.tabsForModule(_selectedModuleId);

  String get _activeTypeTabId {
    final tabs = _currentTypeTabs;
    if (tabs.isEmpty) return '';
    return tabs[selectedTab.clamp(0, tabs.length - 1)].id;
  }

  // Legacy labels (reference) — active tabs ab AppPermissions se aate hain.
  // static const List<String> _categories = [
  //   'Polished Diamond',
  //   'Loose Diamond',
  //   'Jewellery',
  //   'Gems Stone',
  //   'Watch',
  // ];
  // static const List<IconData> _categoryIcons = [
  //   Icons.diamond_outlined,
  //   Icons.diamond_rounded,
  //   Icons.diamond,
  //   Icons.circle_outlined,
  //   Icons.watch_outlined,
  // ];

  static const Map<String, _TxnModule> _allModules = {
    AppPermissions.moduleStock: _TxnModule(
      id: AppPermissions.moduleStock,
      label: 'Stock',
      icon: Icons.diamond_outlined,
    ),
    AppPermissions.moduleJewellery: _TxnModule(
      id: AppPermissions.moduleJewellery,
      label: 'Jewellery',
      icon: Icons.diamond,
    ),
    AppPermissions.moduleMix: _TxnModule(
      id: AppPermissions.moduleMix,
      label: 'Mix',
      icon: Icons.layers_outlined,
    ),
    AppPermissions.moduleRough: _TxnModule(
      id: AppPermissions.moduleRough,
      label: 'Rough',
      icon: Icons.grain,
    ),
  };

  List<_TxnModule> get _visibleModules => AppPermissions
      .enabledTransactionModules
      .map((id) => _allModules[id]!)
      .toList();

  String get _selectedModuleId {
    final modules = _visibleModules;
    if (modules.isEmpty) return '';
    final index = _selectedCategory.clamp(0, modules.length - 1);
    return modules[index].id;
  }

  bool get _isPolishedModule =>
      _selectedModuleId == AppPermissions.moduleStock &&
      AppPermissions.stock;

  // -------------------------------------------------------------------------
  // FILTER STATE
  // -------------------------------------------------------------------------

  final TextEditingController _searchCtrl = TextEditingController();
  final FocusNode _searchFocus = FocusNode();
  String _query = '';
  bool _isSearchOpen = false;

  // Module providers — search/filter AppBar se sab modules par kaam karein
  late final JewelleryTransactionProvider _jewelleryProvider;
  late final MixTransactionProvider _mixProvider;
  late final RoughTransactionProvider _roughProvider;

  // Har tab ka apna filter: 0 = Sales, 1 = Memo, 2 = Hold
  final List<DateTime?> _fromDate = [null, null, null];
  final List<DateTime?> _toDate = [null, null, null];
  final List<String> _status = ['', 'PENDING', ''];
  static const List<String> _defaultStatus = ['', 'PENDING', ''];

  // '' = All. Ye values apni API ke hisaab se check/badal lena.
  static const List<List<String>> _statusOptions = [
    ['', 'INVOICE'], // Sales
    ['', 'PENDING', 'RETURN', 'INVOICE'], // Memo
    ['', 'HOLD', 'RELEASE'], // Hold
  ];

  bool get _supportsCompleteStatus =>
      _selectedModuleId == AppPermissions.moduleJewellery ||
      _selectedModuleId == AppPermissions.moduleMix ||
      _selectedModuleId == AppPermissions.moduleRough;

  List<String> _statusOptionsFor(int tab) {
    final options = List<String>.from(_statusOptions[tab]);
    // Jewellery / Mix / Rough lists COMPLETE status dikhati hain.
    if (_supportsCompleteStatus && (tab == 0 || tab == 1) &&
        !options.contains('COMPLETE')) {
      options.add('COMPLETE');
    }
    return options;
  }

  @override
  void initState() {
    super.initState();
    _jewelleryProvider = JewelleryTransactionProvider();
    _mixProvider = MixTransactionProvider();
    _roughProvider = RoughTransactionProvider();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _searchFocus.dispose();
    _jewelleryProvider.dispose();
    _mixProvider.dispose();
    _roughProvider.dispose();
    super.dispose();
  }

  void _openSearch() {
    setState(() => _isSearchOpen = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _searchFocus.requestFocus();
    });
  }

  void _closeSearch() {
    _searchCtrl.clear();
    _searchFocus.unfocus();
    setState(() {
      _isSearchOpen = false;
      _query = '';
    });
  }

  // 05/12/2026 (API ka dd/MM/yyyy format)
  String _fmt(DateTime? d) {
    if (d == null) return '';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  int get _activeFilterCount {
    final tab = _filterTabIndex;
    int c = 0;
    if (_fromDate[tab] != null) c++;
    if (_toDate[tab] != null) c++;
    if (_status[tab] != _defaultStatus[tab]) c++;
    return c;
  }

  bool _match(String q, String party, String no) {
    if (q.isEmpty) return true;
    return party.toLowerCase().contains(q) || no.toLowerCase().contains(q);
  }

  int get _filterTabIndex =>
      AppPermissions.filterSlotForTabId(_activeTypeTabId);

  String get _filterTabLabel {
    final tabs = _currentTypeTabs;
    if (tabs.isEmpty) return '';
    return tabs[selectedTab.clamp(0, tabs.length - 1)].label;
  }

  void _reloadModuleTab(String moduleId) {
    final tabs = AppPermissions.tabsForModule(moduleId);
    if (tabs.isEmpty) return;
    final tabId = tabs[selectedTab.clamp(0, tabs.length - 1)].id;

    switch (moduleId) {
      case AppPermissions.moduleJewellery:
        if (tabId == AppPermissions.tabMemo) {
          _jewelleryProvider.loadMemoSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabSale) {
          _jewelleryProvider.loadSaleSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabHold) {
          _jewelleryProvider.loadHoldSummary(forceRefresh: true);
        }
        return;
      case AppPermissions.moduleMix:
        if (tabId == AppPermissions.tabMemo) {
          _mixProvider.loadMemoSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabSale) {
          _mixProvider.loadSaleSummary(forceRefresh: true);
        }
        return;
      case AppPermissions.moduleRough:
        if (tabId == AppPermissions.tabMemo) {
          _roughProvider.loadMemoSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabSale) {
          _roughProvider.loadSaleSummary(forceRefresh: true);
        }
        return;
      default:
        final p = context.read<AdminTransactionProvider>();
        if (tabId == AppPermissions.tabSale) {
          p.loadSaleSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabMemo) {
          p.loadMemoSummary(forceRefresh: true);
        } else if (tabId == AppPermissions.tabHold) {
          p.loadHoldSummary(forceRefresh: true);
        }
    }
  }

  void _applyFilters(int tab) {
    final from = _fmt(_fromDate[tab]);
    final to = _fmt(_toDate[tab]);
    final status = _status[tab];
    final tabId = _activeTypeTabId;

    switch (_selectedModuleId) {
      case AppPermissions.moduleJewellery:
        if (tabId == AppPermissions.tabMemo) {
          _jewelleryProvider.loadMemoSummary(
            memoStatus: status,
            fromDate: from,
            forceRefresh: true,
          );
        } else if (tabId == AppPermissions.tabSale) {
          _jewelleryProvider.loadSaleSummary(
            status: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        } else if (tabId == AppPermissions.tabHold) {
          _jewelleryProvider.loadHoldSummary(
            status: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        }
        return;
      case AppPermissions.moduleMix:
        if (tabId == AppPermissions.tabMemo) {
          _mixProvider.loadMemoSummary(
            memoStatus: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        } else if (tabId == AppPermissions.tabSale) {
          _mixProvider.loadSaleSummary(
            status: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        }
        return;
      case AppPermissions.moduleRough:
        if (tabId == AppPermissions.tabMemo) {
          _roughProvider.loadMemoSummary(
            memoStatus: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        } else if (tabId == AppPermissions.tabSale) {
          _roughProvider.loadSaleSummary(
            status: status,
            fromDate: from,
            toDate: to,
            forceRefresh: true,
          );
        }
        return;
      default:
        final p = context.read<AdminTransactionProvider>();
        switch (tabId) {
          case AppPermissions.tabSale:
            p.loadSaleSummary(
              status: status,
              fromDate: from,
              toDate: to,
              forceRefresh: true,
            );
            break;
          case AppPermissions.tabMemo:
            p.loadMemoSummary(
              memoStatus: status,
              fromDate: from,
              toDate: to,
              forceRefresh: true,
            );
            break;
          case AppPermissions.tabHold:
            p.loadHoldSummary(
              status: status,
              fromDate: from,
              toDate: to,
              forceRefresh: true,
            );
            break;
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminTransactionProvider>();
    final isPolished = _isPolishedModule;
    final activeTabId = _activeTypeTabId;
    final isSaleTab = activeTabId == AppPermissions.tabSale;
    final isMemoTab = activeTabId == AppPermissions.tabMemo;

    final q = _query.trim().toLowerCase();

    final memoList = provider.memoList
        .where((m) => _match(q, m.partyName, m.memoNo))
        .toList();
    final saleList = provider.saleList
        .where((s) => _match(q, s.partyName, s.invoiceNo))
        .toList();
    final holdList = provider.holdList
        .where((h) => _match(q, h.partyName, h.holdNo))
        .toList();

    final double saleTotal = saleList.fold(0.0, (s, e) => s + e.netAmt);
    final double memoTotal = memoList.fold(0.0, (s, e) => s + e.netAmt);
    final double holdTotal = holdList.fold(0.0, (s, e) => s + e.totalAmt);

    final int totalOrders =
        isSaleTab ? saleList.length : isMemoTab ? memoList.length : holdList.length;
    final String summaryTotal = isSaleTab
        ? '\$${saleTotal.toStringAsFixed(2)}'
        : isMemoTab
            ? '\$${memoTotal.toStringAsFixed(2)}'
            : '\$${holdTotal.toStringAsFixed(2)}';

    final modules = _visibleModules;
    if (modules.isNotEmpty && _selectedCategory >= modules.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) setState(() => _selectedCategory = 0);
      });
    }

    return ListenableBuilder(
      listenable: Listenable.merge([
        _jewelleryProvider,
        _mixProvider,
        _roughProvider,
      ]),
      builder: (context, _) {
        final loaderMessage = _transactionLoaderMessage(provider);
        return Stack(
          fit: StackFit.expand,
          children: [
            CommonScaffold(
      title: 'Transactions',
      showBack: widget.showBack,
      onMenuTap: widget.onMenuTap,
      onBackTap: widget.onBackTap,
      titleWidget: _isSearchOpen ? _buildAppBarSearchField() : null,
      actions: [
        if (_isSearchOpen)
          AppBarAction(
            icon: Icons.close_rounded,
            onTap: _closeSearch,
          )
        else
          AppBarAction.search(onTap: _openSearch),
        AppBarAction.filter(
          onTap: _openFilterSheet,
          badge: _activeFilterCount,
        ),
      ],
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: Column(
              children: [
                if (modules.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: _buildCategoryTabs(),
                  ),

                if (modules.isEmpty)
                  Expanded(
                    child: Center(
                      child: Text(
                        'No transaction module available',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratMedium,
                          fontSize: 13,
                          color: _textSecondary,
                        ),
                      ),
                    ),
                  )
                else if (isPolished) ...[
                  if (_stockTabs.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 6),
                      child: _buildTabs(),
                    ),
                  if (_stockTabs.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 6, 20, 4),
                      child: _buildSummary(
                        totalOrders: totalOrders,
                        totalAmount: summaryTotal,
                      ),
                    ),
                  Expanded(
                    child: _stockTabs.isEmpty
                        ? Center(
                            child: Text(
                              'No stock transaction tabs enabled',
                              style: TextStyle(
                                fontFamily: FontFamily.montserratMedium,
                                fontSize: 13,
                                color: _textSecondary,
                              ),
                            ),
                          )
                        : isSaleTab
                            ? _buildSaleList(provider, saleList)
                            : isMemoTab
                                ? _buildMemoList(provider, memoList)
                                : _buildHoldList(provider, holdList),
                  ),
                ] else
                  Expanded(child: _buildPermissionModuleBody()),
              ],
            ),
          ),
        ],
      ),
            ),
            if (loaderMessage != null)
              FullScreenLoader(message: loaderMessage),
          ],
        );
      },
    );
  }

  String? _transactionLoaderMessage(AdminTransactionProvider stockProvider) {
    final tabId = _activeTypeTabId;
    switch (_selectedModuleId) {
      case AppPermissions.moduleJewellery:
        if (tabId == AppPermissions.tabMemo &&
            _jewelleryProvider.isMemoLoading) {
          return 'Loading memos...';
        }
        if (tabId == AppPermissions.tabSale &&
            _jewelleryProvider.isSaleLoading) {
          return 'Loading sales...';
        }
        if (tabId == AppPermissions.tabHold &&
            _jewelleryProvider.isHoldLoading) {
          return 'Loading holds...';
        }
        return null;
      case AppPermissions.moduleMix:
        if (tabId == AppPermissions.tabMemo && _mixProvider.isMemoLoading) {
          return 'Loading memos...';
        }
        if (tabId == AppPermissions.tabSale && _mixProvider.isSaleLoading) {
          return 'Loading sales...';
        }
        return null;
      case AppPermissions.moduleRough:
        if (tabId == AppPermissions.tabMemo && _roughProvider.isMemoLoading) {
          return 'Loading memos...';
        }
        if (tabId == AppPermissions.tabSale && _roughProvider.isSaleLoading) {
          return 'Loading sales...';
        }
        return null;
      default:
        if (!_isPolishedModule) return null;
        if (tabId == AppPermissions.tabSale && stockProvider.isSaleLoading) {
          return 'Loading sales...';
        }
        if (tabId == AppPermissions.tabMemo && stockProvider.isMemoLoading) {
          return 'Loading memos...';
        }
        if (tabId == AppPermissions.tabHold && stockProvider.isHoldLoading) {
          return 'Loading holds...';
        }
        return null;
    }
  }

  Widget _buildPermissionModuleBody() {
    switch (_selectedModuleId) {
      case AppPermissions.moduleJewellery:
        return ChangeNotifierProvider.value(
          value: _jewelleryProvider,
          child: JewelleryTransactionsScreen(
            embedded: true,
            searchQuery: _query,
            onTabChanged: (i) => setState(() => selectedTab = i),
          ),
        );
      case AppPermissions.moduleMix:
        return ChangeNotifierProvider.value(
          value: _mixProvider,
          child: MixTransactionsScreen(
            embedded: true,
            searchQuery: _query,
            onTabChanged: (i) => setState(() => selectedTab = i),
          ),
        );
      case AppPermissions.moduleRough:
        return ChangeNotifierProvider.value(
          value: _roughProvider,
          child: RoughTransactionsScreen(
            embedded: true,
            searchQuery: _query,
            onTabChanged: (i) => setState(() => selectedTab = i),
          ),
        );
      default:
        return Center(
          child: Text(
            'No transaction module available',
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
              fontSize: 13,
            ),
          ),
        );
    }
  }

  // -------------------------------------------------------------------------
  // APP BAR SEARCH FIELD
  // -------------------------------------------------------------------------

  Widget _buildAppBarSearchField() {
    return Container(
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: TextField(
        controller: _searchCtrl,
        focusNode: _searchFocus,
        onChanged: (v) => setState(() => _query = v),
        style: TextStyle(
          fontFamily: FontFamily.montserratMedium,
          fontSize: 13,
          color: AppColors.white,
        ),
        cursorColor: AppColors.white,
        decoration: InputDecoration(
          hintText: 'Search party / txn no.',
          hintStyle: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            fontSize: 12,
            color: AppColors.white.withValues(alpha: 0.7),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: 18,
            color: AppColors.white.withValues(alpha: 0.85),
          ),
          suffixIcon: _query.isEmpty
              ? null
              : IconButton(
                  icon: Icon(
                    Icons.clear_rounded,
                    size: 16,
                    color: AppColors.white.withValues(alpha: 0.85),
                  ),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _query = '');
                  },
                ),
          border: InputBorder.none,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // FILTER BOTTOM SHEET
  // -------------------------------------------------------------------------

  Future<void> _openFilterSheet() async {
    final tab = _filterTabIndex;
    DateTime? from = _fromDate[tab];
    DateTime? to = _toDate[tab];
    final statusOptions = _statusOptionsFor(tab);
    String status = statusOptions.contains(_status[tab])
        ? _status[tab]
        : _defaultStatus[tab];
    final statusTitle = tab == 1 || _filterTabLabel == 'Memo'
        ? 'Memo Status'
        : 'Transaction Status';
    final filterTitle = _isPolishedModule
        ? 'Filters • $_filterTabLabel'
        : 'Filters • ${_visibleModules.isEmpty ? '' : _visibleModules[_selectedCategory.clamp(0, _visibleModules.length - 1)].label} • $_filterTabLabel';

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheet) {
            Future<void> pick(bool isFrom) async {
              final init = (isFrom ? from : to) ?? DateTime.now();
              final picked = await showDatePicker(
                context: ctx,
                initialDate: init,
                firstDate: DateTime(2000),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setSheet(() {
                  if (isFrom) {
                    from = picked;
                  } else {
                    to = picked;
                  }
                });
              }
            }

            return SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: _borderColor,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      filterTitle,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 15,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Date Range',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 12,
                        color: _textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _dateBox(
                          label: 'From Date',
                          value: from,
                          onTap: () => pick(true),
                        ),
                        const SizedBox(width: 10),
                        _dateBox(
                          label: 'To Date',
                          value: to,
                          onTap: () => pick(false),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      statusTitle,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 12,
                        color: _textSecondary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: statusOptions.map((opt) {
                        final selected = status == opt;
                        return ChoiceChip(
                          label: Text(opt.isEmpty ? 'All' : opt),
                          selected: selected,
                          showCheckmark: false,
                          selectedColor:
                          AppColors.primary.withValues(alpha: 0.15),
                          backgroundColor: const Color(0xFFF5F7FC),
                          side: BorderSide(
                            color: selected ? AppColors.primary : _borderColor,
                          ),
                          labelStyle: TextStyle(
                            fontFamily: FontFamily.montserratBold,
                            fontSize: 11,
                            color:
                            selected ? AppColors.primary : _textPrimary,
                          ),
                          onSelected: (_) => setSheet(() => status = opt),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 22),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            style: OutlinedButton.styleFrom(
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              side: BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              Navigator.pop(ctx);
                              setState(() {
                                _fromDate[tab] = null;
                                _toDate[tab] = null;
                                _status[tab] = _defaultStatus[tab];
                              });
                              _applyFilters(tab);
                            },
                            child: Text(
                              'Reset',
                              style: TextStyle(
                                fontFamily: FontFamily.montserratBold,
                                fontSize: 12,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              elevation: 0,
                              padding:
                              const EdgeInsets.symmetric(vertical: 14),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: () {
                              // From > To ho to swap kar do
                              if (from != null &&
                                  to != null &&
                                  from!.isAfter(to!)) {
                                final t = from;
                                from = to;
                                to = t;
                              }
                              Navigator.pop(ctx);
                              setState(() {
                                _fromDate[tab] = from;
                                _toDate[tab] = to;
                                _status[tab] = status;
                              });
                              _applyFilters(tab);
                            },
                            child: const Text(
                              'Apply',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _dateBox({
    required String label,
    required DateTime? value,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: const Color(0xFFF5F7FC),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _borderColor),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 16, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  value == null ? label : _fmt(value),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: value == null
                        ? FontFamily.montserratMedium
                        : FontFamily.montserratBold,
                    fontSize: 11,
                    color: value == null ? _textSecondary : _textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // CATEGORY TABS
  // -------------------------------------------------------------------------

  Widget _buildCategoryTabs() {
    final modules = _visibleModules;
    if (modules.isEmpty) return const SizedBox.shrink();

    final selectedIndex = _selectedCategory.clamp(0, modules.length - 1);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(modules.length, (index) {
          final module = modules[index];
          final selected = selectedIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (_isSearchOpen) _closeSearch();
                final switching = _selectedCategory != index;
                if (switching) {
                  setState(() {
                    _selectedCategory = index;
                    selectedTab = 0;
                  });
                }
                // Jewellery/Mix/Rough first open is handled by their initState.
                // Stock, and any module tab revisit, reload here.
                if (!switching || module.id == AppPermissions.moduleStock) {
                  _reloadModuleTab(module.id);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
                        )
                      : null,
                  color: selected ? null : const Color(0xFFF5F7FC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? Colors.transparent : _borderColor,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      module.icon,
                      size: 17,
                      color: selected ? Colors.white : _textPrimary,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        module.label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          height: 1.1,
                          color: selected ? Colors.white : _textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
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
          parent: ClampingScrollPhysics(),
        ),
        addAutomaticKeepAlives: false,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: memoList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RepaintBoundary(child: _memoCard(memoList[i])),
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
            // SizedBox(
            //   width: 42,
            //   child: Icon(
            //     _iconFor(TransactionType.memo),
            //     color: color,
            //     size: 30,
            //   ),
            // ),
            // const SizedBox(width: 10),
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${memo.memoDate} • ${memo.totalPacketPcs} Pcs • ${memo.totalCarat.toStringAsFixed(3)} Cts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        color: _textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                '\$${memo.totalAmt.toStringAsFixed(2)}',
                maxLines: 1,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: _textPrimary,
                  fontSize: 11,
                ),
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
          parent: ClampingScrollPhysics(),
        ),
        addAutomaticKeepAlives: false,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: saleList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RepaintBoundary(child: _saleCard(saleList[i])),
      ),
    );
  }

  Widget _saleCard(AdminSaleInvoiceSummary sale) {
    final color = _colorFor(TransactionType.sale);
    final amount = '\$${sale.totalAmt.toStringAsFixed(2)}';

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
                saleSummary: sale,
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
            // SizedBox(
            //   width: 42,
            //   child: Icon(_iconFor(TransactionType.sale), color: color, size: 30),
            // ),
            // const SizedBox(width: 10),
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
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '${sale.invoiceDate} • ${sale.totalPacketPcs} Pcs • ${sale.totalCarat.toStringAsFixed(3)} Cts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        color: _textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: _textPrimary,
                  fontSize: 11,
                ),
              ),
            ),
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: _textSecondary, size: 22),
          ],
        ),
      ),
    );
  }

  Widget _buildHoldList(
      AdminTransactionProvider provider,
      List<AdminHoldSummary> holdList,
      ) {
    if (provider.isHoldLoading) return const SizedBox.shrink();
    if (provider.holdError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            provider.holdError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }
    if (holdList.isEmpty) return _buildEmpty();
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context
          .read<AdminTransactionProvider>()
          .loadHoldSummary(forceRefresh: true),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        addAutomaticKeepAlives: false,
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 115),
        itemCount: holdList.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => RepaintBoundary(child: _holdCard(holdList[i])),
      ),
    );
  }

  Widget _holdCard(AdminHoldSummary hold) {
    final color = _colorFor(TransactionType.hold);
    final amount = '\$${hold.totalAmt.toStringAsFixed(2)}';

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
                holdSummary: hold,
                item: TransactionItem(
                  type: TransactionType.hold,
                  code: hold.holdNo,
                  date: hold.holdDate,
                  party: hold.partyName,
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
            // SizedBox(
            //   width: 42,
            //   child: Icon(_iconFor(TransactionType.hold), color: color, size: 30),
            // ),
            // const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hold.partyName.isNotEmpty ? hold.partyName : '-',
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
                    '${hold.holdNo} • ${hold.status}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      color: _textPrimary,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 3),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      '${hold.holdDate} • ${hold.totalStone} Pcs • ${hold.totalCarat.toStringAsFixed(3)} Cts',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        color: _textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                amount,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: _textPrimary,
                  fontSize: 11,
                ),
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
    final tabs = _stockTabs;
    if (tabs.isEmpty) return const SizedBox.shrink();
    final safeIndex = selectedTab.clamp(0, tabs.length - 1);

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
          final segmentWidth = constraints.maxWidth / tabs.length;

          return SizedBox(
            height: 42,
            child: Stack(
              children: [
                // Sliding selected border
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
                      border: Border.all(
                        color: AppColors.primary,
                        width: 1,
                      ),
                    ),
                  ),
                ),

                // Tab labels
                Row(
                  children: List.generate(tabs.length, (i) {
                    final selected = safeIndex == i;
                    final tab = tabs[i];

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          setState(() => selectedTab = i);
                          final p = context.read<AdminTransactionProvider>();
                          if (tab.id == AppPermissions.tabSale) {
                            p.loadSaleSummary(forceRefresh: true);
                          } else if (tab.id == AppPermissions.tabMemo) {
                            p.loadMemoSummary(forceRefresh: true);
                          } else if (tab.id == AppPermissions.tabHold) {
                            p.loadHoldSummary(forceRefresh: true);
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
                  'Total ${_filterTabLabel} Amount',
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

  // CARD DECORATION

  BoxDecoration _cardDecoration({double radius = 18}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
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