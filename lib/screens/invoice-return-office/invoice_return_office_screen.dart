import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../constant/memo_return_transaction_types..dart';
import '../../models/invoice_return_office_models/invoice_return_office_jewellery_model.dart';
import '../../models/invoice_return_office_models/invoice_return_office_mix_model.dart';
import '../../models/invoice_return_office_models/invoice_return_office_rough_model.dart';
import '../../models/invoice_return_office_models/invoice_return_office_stock_model.dart';
import '../../providers/invoice_return_office_provider.dart';
import '../../providers/permission_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_images.dart';
import '../../widgets/app_list_shimmer.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/delivery_fit_text.dart';
import '../../widgets/delivery_info_dialog.dart';
import '../../widgets/delivery_list_filter.dart';
import '../../widgets/delivery_list_mail_action.dart';
import '../../widgets/delivery_module_print.dart';
import '../../widgets/transaction_module_tabs.dart';
import 'invoice_return_office_jewellery_detail_screen.dart';
import 'invoice_return_office_mix_detail_screen.dart';
import 'invoice_return_office_rough_detail_screen.dart';
import 'invoice_return_office_stock_detail_screen.dart';

class InvoiceReturnOfficeScreen extends StatefulWidget {
  const InvoiceReturnOfficeScreen({super.key});

  @override
  State<InvoiceReturnOfficeScreen> createState() =>
      _InvoiceReturnOfficeScreenState();
}

class _InvoiceReturnOfficeScreenState extends State<InvoiceReturnOfficeScreen> {
  int? _downloadingId;
  int _selectedTab = 0;
  bool _didSyncModule = false;

  List<TransactionModuleInfo> _modulesFor(PermissionProvider permissions) =>
      TransactionModuleTabs.forSaleReturnOffice(permissions);

  void _syncActiveModule(List<TransactionModuleInfo> modules) {
    if (modules.isEmpty || !mounted) return;
    final provider = context.read<InvoiceReturnOfficeProvider>();
    final idx = modules.indexWhere((m) => m.id == provider.activeModule);
    if (idx < 0) {
      setState(() => _selectedTab = 0);
      provider.setActiveModule(modules.first.id);
      return;
    }
    if (_selectedTab != idx) {
      setState(() => _selectedTab = idx);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didSyncModule) return;
    _didSyncModule = true;
    final modules = _modulesFor(context.read<PermissionProvider>());
    if (modules.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncActiveModule(modules);
    });
  }

  Future<void> _openFilters(InvoiceReturnOfficeProvider provider) {
    return showDeliveryListFilterSheet(
      context: context,
      listenable: provider,
      selectedStatus: provider.selectedDeliveredStatus,
      statusOptions: InvoiceReturnOfficeProvider.deliveredStatusOptions,
      selectedParty: provider.selectedParty,
      parties: () => provider.parties,
      isPartiesLoading: () => provider.isPartiesLoading,
      partiesError: () => provider.partiesError,
      searchText: provider.searchController.text,
      searchHint: 'Search sale return by name or number',
      onApply: ({required status, required party, required search}) {
        return applyDeliveryListFilters(
          searchController: provider.searchController,
          currentParty: provider.selectedParty,
          currentStatus: provider.selectedDeliveredStatus,
          status: status,
          party: party,
          search: search,
          selectParty: provider.selectParty,
          selectStatus: provider.selectDeliveredStatus,
        );
      },
      onReset: () {
        return applyDeliveryListFilters(
          searchController: provider.searchController,
          currentParty: provider.selectedParty,
          currentStatus: provider.selectedDeliveredStatus,
          status: 'PENDING',
          party: null,
          search: '',
          selectParty: provider.selectParty,
          selectStatus: provider.selectDeliveredStatus,
        );
      },
    );
  }

  Future<void> _openDetail(InvoiceReturnOfficeStockItem item) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<InvoiceReturnOfficeProvider>(),
          child: InvoiceReturnOfficeStockDetailScreen(item: item),
        ),
      ),
    );
    if (!mounted || result != true) return;
    await context.read<InvoiceReturnOfficeProvider>().loadStock(silent: true);
  }

  Future<void> _openJewelleryDetail(
    InvoiceReturnOfficeJewelleryItem item,
  ) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<InvoiceReturnOfficeProvider>(),
          child: InvoiceReturnOfficeJewelleryDetailScreen(item: item),
        ),
      ),
    );
    if (!mounted || result != true) return;
    await context
        .read<InvoiceReturnOfficeProvider>()
        .loadJewellery(silent: true);
  }

  Future<void> _openMixDetail(InvoiceReturnOfficeMixItem item) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<InvoiceReturnOfficeProvider>(),
          child: InvoiceReturnOfficeMixDetailScreen(item: item),
        ),
      ),
    );
    if (!mounted || result != true) return;
    await context.read<InvoiceReturnOfficeProvider>().loadMix(silent: true);
  }

  Future<void> _openRoughDetail(InvoiceReturnOffceRoughItem item) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: context.read<InvoiceReturnOfficeProvider>(),
          child: InvoiceReturnOfficeRoughDetailScreen(item: item),
        ),
      ),
    );
    if (!mounted || result != true) return;
    await context.read<InvoiceReturnOfficeProvider>().loadRough(silent: true);
  }

  Future<void> _downloadPdf(InvoiceReturnOfficeStockItem item) async {
    if (_downloadingId != null) return;
    setState(() => _downloadingId = item.saleReturnInvoiceId);
    try {
      await runDeliveryModulePrint(
        context: context,
        formType: MemoReturnTransactionTypes.sales,
        transactionType: MemoReturnTransactionTypes.sales,
        tranId: item.saleReturnInvoiceId,
        transactionNo: item.saleReturnInvoiceNo,
        isMemo: false,
        showSignatureAction: false,
        onBusy: (_, _) {},
      );
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  Future<void> _downloadJewelleryPdf(
    InvoiceReturnOfficeJewelleryItem item,
  ) async {
    if (_downloadingId != null) return;
    setState(() => _downloadingId = item.saleReturnInvoiceId);
    try {
      await runDeliveryModulePrint(
        context: context,
        formType: MemoReturnTransactionTypes.jewellerySales,
        transactionType: MemoReturnTransactionTypes.jewellerySales,
        tranId: item.saleReturnInvoiceId,
        transactionNo: item.saleReturnInvoiceNo,
        isMemo: false,
        showSignatureAction: false,
        onBusy: (_, _) {},
      );
    } finally {
      if (mounted) setState(() => _downloadingId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionProvider>();
    final modules = _modulesFor(permissions);
    final provider = context.watch<InvoiceReturnOfficeProvider>();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncActiveModule(modules);
    });

    return Stack(
      fit: StackFit.expand,
      children: [
        Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            toolbarHeight: 96,
            backgroundColor: AppColors.primaryDark,
            surfaceTintColor: Colors.transparent,
            foregroundColor: AppColors.white,
            elevation: 0,
            centerTitle: false,
            flexibleSpace: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primaryDark,
                    AppColors.primary,
                    AppColors.primaryLight,
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    right: -24,
                    top: -20,
                    child: Icon(
                      Icons.receipt_long_outlined,
                      size: 125,
                      color: AppColors.white.withValues(alpha: 0.08),
                    ),
                  ),
                ],
              ),
            ),
            leading: Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Center(
                child: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.12),
                    ),
                  ),
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    padding: EdgeInsets.zero,
                    icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  ),
                ),
              ),
            ),
            titleSpacing: 12,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Invoice Office Return',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.white,
                    fontSize: 20,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Track billing and deliveries',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratRegular,
                    color: AppColors.white.withValues(alpha: 0.72),
                    fontSize: 10.5,
                    letterSpacing: 0.2,
                  ),
                ),
              ],
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 12),
                child: DeliveryListFilterAppBarButton(
                  badge: deliveryListFilterBadge(
                    selectedStatus: provider.selectedDeliveredStatus,
                    selectedParty: provider.selectedParty,
                    searchText: provider.searchController.text,
                  ),
                  onTap: () => _openFilters(provider),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              if (modules.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: TransactionModuleTabs(
                    modules: modules,
                    selectedIndex:
                        _selectedTab.clamp(0, modules.length - 1),
                    onSelected: (index) {
                      setState(() => _selectedTab = index);
                      context
                          .read<InvoiceReturnOfficeProvider>()
                          .setActiveModule(modules[index].id);
                    },
                  ),
                ),
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is! ScrollUpdateNotification) {
                          return false;
                        }
                        final p = context.read<InvoiceReturnOfficeProvider>();
                        if (!p.activeHasMore ||
                            p.isActiveLoadingMore ||
                            p.isActiveLoading) {
                          return false;
                        }
                        final m = notification.metrics;
                        if (m.maxScrollExtent <= 0) return false;
                        if (m.pixels < m.maxScrollExtent - 240) return false;
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (context.mounted) {
                            context
                                .read<InvoiceReturnOfficeProvider>()
                                .loadMoreActive();
                          }
                        });
                        return false;
                      },
                      child: RefreshIndicator(
                        color: AppColors.primary,
                        onRefresh: () => context
                            .read<InvoiceReturnOfficeProvider>()
                            .refreshActive(silent: true),
                        child: CustomScrollView(
                          physics: const AlwaysScrollableScrollPhysics(
                            parent: BouncingScrollPhysics(),
                          ),
                          slivers: [
                            SliverPadding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 20, 16, 16),
                              sliver: SliverToBoxAdapter(
                                child: Column(
                                  children: [
                                    _SummarySection(provider: provider),
                                    const SizedBox(height: 24),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            provider.isRough
                                                ? 'Rough Sale Returns'
                                                : provider.isMix
                                                    ? 'Mix Sale Returns'
                                                    : provider.isJewellery
                                                        ? 'Jewellery Sale Returns'
                                                        : 'All Sale Returns',
                                            style: TextStyle(
                                              fontFamily:
                                                  FontFamily.montserratBold,
                                              color: AppColors.textPrimary,
                                              fontSize: 18,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 11,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.primary
                                                .withValues(alpha: 0.09),
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            '${provider.activeCount} RECORDS',
                                            style: TextStyle(
                                              fontFamily:
                                                  FontFamily.montserratSemiBold,
                                              color: AppColors.primary,
                                              fontSize: 8.5,
                                              letterSpacing: 0.7,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (provider.isRough) ...[
                              if (provider.isRoughLoading)
                                const AppListCardShimmer()
                              else if (provider.roughItems.isEmpty)
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Center(
                                    child: Text(
                                      provider.roughError ??
                                          'No matching rough sale returns found',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: FontFamily.montserratMedium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SliverPadding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  sliver: SliverList.separated(
                                    itemCount: provider.roughItems.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) {
                                      final item = provider.roughItems[index];
                                      return _RoughSaleReturnCard(
                                        item: item,
                                        onTap: () => _openRoughDetail(item),
                                      );
                                    },
                                  ),
                                ),
                            ] else if (provider.isMix) ...[
                              if (provider.isMixLoading)
                                const AppListCardShimmer()
                              else if (provider.mixItems.isEmpty)
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Center(
                                    child: Text(
                                      provider.mixError ??
                                          'No matching mix sale returns found',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: FontFamily.montserratMedium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SliverPadding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  sliver: SliverList.separated(
                                    itemCount: provider.mixItems.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) {
                                      final item = provider.mixItems[index];
                                      return _MixSaleReturnCard(
                                        item: item,
                                        onTap: () => _openMixDetail(item),
                                      );
                                    },
                                  ),
                                ),
                            ] else if (provider.isJewellery) ...[
                              if (provider.isJewelleryLoading)
                                const AppListCardShimmer()
                              else if (provider.jewelleryItems.isEmpty)
                                SliverFillRemaining(
                                  hasScrollBody: false,
                                  child: Center(
                                    child: Text(
                                      provider.jewelleryError ??
                                          'No matching jewellery sale returns found',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontFamily: FontFamily.montserratMedium,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ),
                                )
                              else
                                SliverPadding(
                                  padding:
                                      const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                  sliver: SliverList.separated(
                                    itemCount: provider.jewelleryItems.length,
                                    separatorBuilder: (_, _) =>
                                        const SizedBox(height: 14),
                                    itemBuilder: (context, index) {
                                      final item =
                                          provider.jewelleryItems[index];
                                      return _JewellerySaleReturnCard(
                                        item: item,
                                        isDownloading: _downloadingId ==
                                            item.saleReturnInvoiceId,
                                        onDownload: () =>
                                            _downloadJewelleryPdf(item),
                                        onTap: () =>
                                            _openJewelleryDetail(item),
                                      );
                                    },
                                  ),
                                ),
                            ] else if (provider.isLoading)
                              const AppListCardShimmer()
                            else if (provider.items.isEmpty)
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Center(
                                  child: Text(
                                    provider.error ??
                                        'No matching sale returns found',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontFamily: FontFamily.montserratMedium,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              )
                            else
                              SliverPadding(
                                padding:
                                    const EdgeInsets.fromLTRB(16, 0, 16, 24),
                                sliver: SliverList.separated(
                                  itemCount: provider.items.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 14),
                                  itemBuilder: (context, index) {
                                    final item = provider.items[index];
                                    return _SaleReturnCard(
                                      item: item,
                                      isDownloading: _downloadingId ==
                                          item.saleReturnInvoiceId,
                                      onDownload: () => _downloadPdf(item),
                                      onTap: () => _openDetail(item),
                                    );
                                  },
                                ),
                              ),
                            if (provider.isActiveLoadingMore)
                              const SliverToBoxAdapter(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                                  child: Center(
                                    child: SizedBox(
                                      width: 28,
                                      height: 28,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (provider.isPartiesLoading)
          const FullScreenLoader(message: 'Loading parties...')
        else if (provider.isActiveLoading)
          const FullScreenLoader(message: 'Loading...'),
      ],
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.provider});

  final InvoiceReturnOfficeProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isMix || provider.isRough) {
      final totalPcs =
          provider.isRough ? provider.roughTotalPcs : provider.mixTotalPcs;
      final totalCts =
          provider.isRough ? provider.roughTotalCts : provider.mixTotalCts;
      final pricePerCts = provider.isRough
          ? provider.roughPricePerCts
          : provider.mixPricePerCts;
      final totalAmt =
          provider.isRough ? provider.roughTotalAmt : provider.mixTotalAmt;
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'Sales',
                  value: provider.activeCount.toString(),
                  color: AppColors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'T. CTS',
                  value: totalCts.toStringAsFixed(3),
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'T. Pcs',
                  value: totalPcs.toStringAsFixed(0),
                  color: AppColors.blue,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'PPC',
                  value: _formatNumber(pricePerCts),
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'T. Amt',
                  value: _formatNumber(totalAmt),
                  color: AppColors.success,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (provider.isJewellery) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'Sales',
                  value: provider.activeCount.toString(),
                  color: AppColors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'T. Amt',
                  value: _formatNumber(provider.jewelleryTotalAmt),
                  color: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'M. Weight',
                  value: _formatNumber(provider.jewelleryMetalWeight),
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'S. Weight',
                  value: _formatNumber(provider.jewelleryStoneWeight),
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _SummaryChip(
                label: 'Sales',
                value: provider.summaryCount.toString(),
                color: AppColors.accentDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryChip(
                label: 'AvgRate',
                value: _formatNumber(provider.summaryAvgRate),
                color: AppColors.success,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SummaryChip(
                label: 'T. Amt',
                value: _formatNumber(provider.summaryAmt),
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryChip(
                label: 'T. CTC',
                value: _formatNumber(provider.summaryCts),
                color: AppColors.accent,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

String _formatNumber(double value) {
  if (value == value.roundToDouble()) return value.toStringAsFixed(0);
  return value.toStringAsFixed(2);
}

String _phone(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty || trimmed == '0') return '';
  return trimmed;
}

class _SummaryChip extends StatelessWidget {
  const _SummaryChip({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: AppColors.textPrimary,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                color: AppColors.textSecondary,
                fontSize: 9,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SaleReturnCard extends StatelessWidget {
  const _SaleReturnCard({
    required this.item,
    required this.onTap,
    required this.onDownload,
    required this.isDownloading,
  });

  final InvoiceReturnOfficeStockItem item;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isDelivered ? AppColors.success : AppColors.accentDark;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.055),
                blurRadius: 17,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: statusColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryDark,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              color: AppColors.secondary,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.partyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratSemiBold,
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  [
                                    item.saleReturnInvoiceNo,
                                    if (item.saleReturnDate.isNotEmpty)
                                      item.saleReturnDate,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (item.entryBy.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Entry By: ${item.entryBy}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: FontFamily.montserratRegular,
                                      color: AppColors.textSecondary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              item.statusLabel,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          DeliveryInfoMailActions(
                            transactionId: item.saleReturnInvoiceId,
                            transactionType: MemoReturnTransactionTypes.sales,
                            showMail: item.isDelivered,
                            onInfoTap: () => DeliveryInfoDialog.showForMemo(
                              context: context,
                              title:
                                  'Delivery Info · ${item.saleReturnInvoiceNo}',
                              billingCompanyName: item.billingCompanyName,
                              billingName: item.billingName,
                              billingAddress: item.billingAddress,
                              shippingCompanyName: item.shippingCompanyName,
                              shippingAddress: item.shippingAddress,
                              cityName: item.cityName,
                              stateName: item.stateName,
                              deliverBy: item.deliverBy,
                              deliverAssignBy: item.deliverAssignBy,
                              deliverDate: item.deliverDate,
                              deliveredDate: item.deliveredDate,
                              mailTelephoneNo: _phone(item.mailTelephoneNo),
                              shipTelephoneNo: _phone(item.shipTelephoneNo),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: AppColors.secondary.withValues(alpha: 0.85),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _PriceColumn(
                              label: 'TotalCts',
                              value: item.totalCarat.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Total Pcs',
                              value: item.totalStone.toString(),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Rate',
                              value: _formatNumber(item.pricePerCts),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Final Amt',
                              value:
                                  '\$${item.totalAmt.toStringAsFixed(2)}',
                              highlight: true,
                            ),
                          ),
                          if (item.isDelivered) ...[
                            Material(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: isDownloading ? null : onDownload,
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: Center(
                                    child: isDownloading
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.primary,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.download_rounded,
                                            color: AppColors.primary,
                                            size: 16,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      ReceivePartyListRow(
                        deliveredDate: item.deliveredDate,
                        receiveDate: item.receiveDate,
                        receivePartyName: item.receivePartyName,
                        receivePartyMobileNo:
                            _phone(item.receivePartyMobileNo),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _JewellerySaleReturnCard extends StatelessWidget {
  const _JewellerySaleReturnCard({
    required this.item,
    required this.onTap,
    required this.onDownload,
    required this.isDownloading,
  });

  final InvoiceReturnOfficeJewelleryItem item;
  final VoidCallback onTap;
  final VoidCallback onDownload;
  final bool isDownloading;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isDelivered ? AppColors.success : AppColors.accentDark;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.055),
                blurRadius: 17,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: statusColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryDark,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: const Icon(
                              Icons.receipt_long_outlined,
                              color: AppColors.secondary,
                              size: 21,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.partyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratSemiBold,
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  [
                                    item.saleReturnInvoiceNo,
                                    if (item.saleReturnDate.isNotEmpty)
                                      item.saleReturnDate,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (item.entryBy.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Entry By: ${item.entryBy}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: FontFamily.montserratRegular,
                                      color: AppColors.textSecondary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              item.statusLabel,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          DeliveryInfoMailActions(
                            transactionId: item.saleReturnInvoiceId,
                            transactionType:
                                MemoReturnTransactionTypes.jewellerySales,
                            showMail: item.isDelivered,
                            onInfoTap: () => DeliveryInfoDialog.showForMemo(
                              context: context,
                              title:
                                  'Delivery Info · ${item.saleReturnInvoiceNo}',
                              billingCompanyName: '',
                              billingName: '',
                              billingAddress: '',
                              shippingCompanyName: '',
                              shippingAddress: '',
                              cityName: '',
                              stateName: '',
                              deliverBy: item.deliverBy,
                              deliverAssignBy: item.deliverAssignBy,
                              deliverDate: item.deliverDate,
                              deliveredDate: item.deliveredDate,
                              mailTelephoneNo: '',
                              shipTelephoneNo: '',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: AppColors.secondary.withValues(alpha: 0.85),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. Pcs',
                              value: item.totalQty.toString(),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. M. Weight',
                              value: item.totalMetalWeight.toStringAsFixed(2),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. S. Weight',
                              value: item.totalStoneWeight.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Final Amt',
                              value:
                                  '\$${item.totalAmt.toStringAsFixed(2)}',
                              highlight: true,
                            ),
                          ),
                          if (item.isDelivered) ...[
                            Material(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: const CircleBorder(),
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: isDownloading ? null : onDownload,
                                child: SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: Center(
                                    child: isDownloading
                                        ? const SizedBox(
                                            width: 14,
                                            height: 14,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: AppColors.primary,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.download_rounded,
                                            color: AppColors.primary,
                                            size: 16,
                                          ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      ReceivePartyListRow(
                        deliveredDate: item.deliveredDate,
                        receiveDate: item.receiveDate,
                        receivePartyName: item.receivePartyName,
                        receivePartyMobileNo:
                            _phone(item.receivePartyMobileNo),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MixSaleReturnCard extends StatelessWidget {
  const _MixSaleReturnCard({required this.item, required this.onTap});

  final InvoiceReturnOfficeMixItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isDelivered ? AppColors.success : AppColors.accentDark;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.055),
                blurRadius: 17,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: statusColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryDark,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: Image.asset(
                                AppImages.imgDiamond,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.partyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratSemiBold,
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  [
                                    item.invoiceNo,
                                    if (item.returnDate.isNotEmpty)
                                      item.returnDate,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (item.entryBy.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Entry By: ${item.entryBy}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: FontFamily.montserratRegular,
                                      color: AppColors.textSecondary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              item.statusLabel,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          DeliveryInfoMailActions(
                            transactionId: item.returnId,
                            transactionType:
                                MemoReturnTransactionTypes.mixSales,
                            showMail: item.isDelivered,
                            onInfoTap: () => DeliveryInfoDialog.showForMemo(
                              context: context,
                              title: 'Delivery Info · ${item.invoiceNo}',
                              billingCompanyName: item.billingCompanyName,
                              billingName: item.billingName,
                              billingAddress: item.billingAddress,
                              shippingCompanyName: item.shippingCompanyName,
                              shippingAddress: item.shippingAddress,
                              cityName: item.billingCity,
                              stateName: item.billingState,
                              deliverBy: item.deliverBy,
                              deliverAssignBy: item.deliverAssignBy,
                              deliverDate: item.deliverDate,
                              deliveredDate: item.deliveredDate,
                              mailTelephoneNo: _phone(item.mailTelephoneNo),
                              shipTelephoneNo: _phone(item.shippingTelephoneNo),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: AppColors.secondary.withValues(alpha: 0.85),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. Pcs',
                              value: item.totalPcs.toString(),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. CTS',
                              value: item.totalCts.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Price/CTC',
                              value: _formatNumber(item.pricePerCts),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. Amt',
                              value:
                                  '\$${item.totalAmt.toStringAsFixed(2)}',
                              highlight: true,
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      ReceivePartyListRow(
                        deliveredDate: item.deliveredDate,
                        receiveDate: item.receiveDate,
                        receivePartyName: item.receivePartyName,
                        receivePartyMobileNo:
                            _phone(item.receivePartyMobileNo),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RoughSaleReturnCard extends StatelessWidget {
  const _RoughSaleReturnCard({required this.item, required this.onTap});

  final InvoiceReturnOffceRoughItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isDelivered ? AppColors.success : AppColors.accentDark;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.055),
                blurRadius: 17,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(19),
            child: Stack(
              children: [
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(width: 4, color: statusColor),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 17, 16, 17),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  AppColors.primary,
                                  AppColors.primaryDark,
                                ],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(9),
                              child: Image.asset(
                                AppImages.imgDiamond,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.partyName,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratSemiBold,
                                    color: AppColors.textPrimary,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  [
                                    item.salesReturnNo,
                                    if (item.salesReturnDate.isNotEmpty)
                                      item.salesReturnDate,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (item.entryBy.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    'Entry By: ${item.entryBy}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontFamily: FontFamily.montserratRegular,
                                      color: AppColors.textSecondary,
                                      fontSize: 9.5,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.11),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(
                                color: statusColor.withValues(alpha: 0.18),
                              ),
                            ),
                            child: Text(
                              item.statusLabel,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          DeliveryInfoMailActions(
                            transactionId: item.salesReturnId,
                            transactionType:
                                MemoReturnTransactionTypes.roughSales,
                            showMail: item.isDelivered,
                            onInfoTap: () => DeliveryInfoDialog.showForMemo(
                              context: context,
                              title: 'Delivery Info · ${item.salesReturnNo}',
                              billingCompanyName: '',
                              billingName: '',
                              billingAddress: item.billingAddress,
                              shippingCompanyName: '',
                              shippingAddress: item.shippingAddress,
                              cityName: item.cityName,
                              stateName: item.stateName,
                              deliverBy: item.deliverBy,
                              deliverAssignBy: item.deliverAssignBy,
                              deliverDate: item.deliverDate,
                              deliveredDate: item.deliveredDate,
                              mailTelephoneNo: '',
                              shipTelephoneNo: '',
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Divider(
                        height: 1,
                        color: AppColors.secondary.withValues(alpha: 0.85),
                      ),
                      const SizedBox(height: 13),
                      Row(
                        children: [
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. Pcs',
                              value: '${item.totalPcs}',
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. CTS',
                              value: item.totalCts.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'Price/CTC',
                              value: _formatNumber(item.pricePerCts),
                            ),
                          ),
                          Expanded(
                            child: _PriceColumn(
                              label: 'T. Amt',
                              value:
                                  '\$${item.totalPrice.toStringAsFixed(2)}',
                              highlight: true,
                            ),
                          ),
                          Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right_rounded,
                              color: AppColors.primary,
                              size: 20,
                            ),
                          ),
                        ],
                      ),
                      ReceivePartyListRow(
                        deliveredDate: item.deliveredDate,
                        receiveDate: item.receiveDate,
                        receivePartyName: item.receivePartyName,
                        receivePartyMobileNo:
                            _phone(item.receivePartyMobileNo),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PriceColumn extends StatelessWidget {
  const _PriceColumn({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            color: AppColors.textSecondary,
            fontSize: 8.5,
          ),
        ),
        const SizedBox(height: 4),
        highlight
            ? DeliveryFitText(
                value,
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  color: AppColors.primary,
                  fontSize: 10.5,
                ),
              )
            : Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  color: AppColors.textPrimary,
                  fontSize: 10.5,
                ),
              ),
      ],
    );
  }
}
