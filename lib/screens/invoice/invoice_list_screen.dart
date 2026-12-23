import 'package:diamax_flutter/widgets/transaction_module_tabs.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/delivery_jewellery_invoice_model.dart';
import '../../models/delivery_mix_invoice_model.dart';
import '../../models/delivery_rough_invoice_model.dart';
import '../../models/invoice.dart';
import '../../providers/general_setting_provider.dart';
import '../../providers/invoice_print_provider.dart';
import '../../providers/invoice_provider.dart';
import '../../providers/permission_provider.dart';
import '../../routes/app_routes.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_images.dart';
import '../../utills/app_permissions.dart';
import '../../utills/app_toast.dart';
import '../../utills/send_email_signature.dart';
import '../../widgets/app_list_shimmer.dart';
import '../../widgets/app_loader.dart';
import '../../widgets/app_pdf_preview_dialog.dart';
import '../../widgets/delivery_info_dialog.dart';
import '../../widgets/delivery_list_mail_action.dart';
import '../../widgets/searchable_party_picker.dart';
import 'jewellery_invoice_delivery_detail_screen.dart';
import 'mix_invoice_delivery_detail_screen.dart';
import 'rough_invoice_delivery_detail_screen.dart';

class InvoiceListScreen extends StatefulWidget {
  const InvoiceListScreen({super.key});

  @override
  State<InvoiceListScreen> createState() => _InvoiceListScreenState();
}

class _InvoiceListScreenState extends State<InvoiceListScreen> {
  String? _downloadingInvoiceId;
  int _selectedCategory = 0;
  bool _didSyncModule = false;

  List<TransactionModuleInfo> _modulesFor(PermissionProvider permissions) =>
      TransactionModuleTabs.forSaleDelivery(permissions);

  void _syncActiveModule(List<TransactionModuleInfo> modules) {
    if (modules.isEmpty || !mounted) return;
    final provider = context.read<InvoiceProvider>();
    final idx = modules.indexWhere((m) => m.id == provider.activeModule);
    if (idx < 0) {
      setState(() => _selectedCategory = 0);
      provider.setActiveModule(modules.first.id);
      return;
    }
    if (_selectedCategory != idx) {
      setState(() => _selectedCategory = idx);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didSyncModule) return;
    _didSyncModule = true;
    context.read<GeneralSettingProvider>().load();
    final modules = _modulesFor(context.read<PermissionProvider>());
    if (modules.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncActiveModule(modules);
    });
  }

  bool _isDelivered(Invoice invoice) {
    final raw = invoice.orderStatusRaw.trim().toUpperCase();
    if (raw.contains('DELIVERED')) return true;
    if (raw.contains('PENDING')) return false;
    return invoice.status == InvoiceStatus.paid;
  }

  Future<void> _downloadDeliveredPdf(Invoice invoice) async {
    if (_downloadingInvoiceId != null) return;

    setState(() => _downloadingInvoiceId = invoice.id);
    final printProvider = InvoicePrintProvider(invoice, bootstrap: false);
    if (invoice.items.isNotEmpty) {
      printProvider.toggleSelectAll();
    }

    try {
      await printProvider.loadPrintList();
      if (!mounted) return;

      if (printProvider.printListError != null &&
          printProvider.printListError!.trim().isNotEmpty &&
          printProvider.printOptions.isEmpty) {
        Utils().showToast(
          context: context,
          title: 'Error',
          message: printProvider.printListError!,
          isSuccess: false,
        );
        return;
      }

      final success = await printProvider.generatePdf(autoDownload: false);
      if (!mounted) return;

      if (!success) {
        Utils().showToast(
          context: context,
          title: 'Error',
          message: printProvider.errorMessage?.trim().isNotEmpty == true
              ? printProvider.errorMessage!
              : 'Unable to generate PDF.',
          isSuccess: false,
        );
        return;
      }

      final url = printProvider.lastPdfUrl?.trim() ?? '';
      if (url.isEmpty) {
        Utils().showToast(
          context: context,
          title: 'Error',
          message: 'PDF url not found.',
          isSuccess: false,
        );
        return;
      }

      final safeId = invoice.id.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
      final fileName = 'Diamx_${safeId}_Invoice.pdf';
      if (!mounted) return;

      setState(() => _downloadingInvoiceId = null);

      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => AppPdfPreviewDialog(
          networkUrl: url,
          fileName: fileName,
          title: 'Invoice PDF · ${invoice.id}',
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() => _downloadingInvoiceId = null);
      Utils().showToast(
        context: context,
        title: 'Error',
        message: error.toString().replaceFirst('Exception: ', ''),
        isSuccess: false,
      );
    } finally {
      printProvider.dispose();
      if (mounted && _downloadingInvoiceId != null) {
        setState(() => _downloadingInvoiceId = null);
      }
    }
  }

  String? _listLoaderMessage(InvoiceProvider provider) {
    if (_downloadingInvoiceId != null) return 'Downloading PDF...';
    if (provider.isPartiesLoading) return 'Loading parties...';
    if (provider.isLoadingMore) return null;
    if (provider.isJewellery && provider.isJewelleryLoading) {
      return 'Loading jewellery invoices...';
    }
    if (provider.isMix && provider.isMixLoading) {
      return 'Loading mix invoices...';
    }
    if (provider.isRough && provider.isRoughLoading) {
      return 'Loading rough invoices...';
    }
    if (!provider.isJewellery &&
        !provider.isMix &&
        !provider.isRough &&
        provider.isInvoicesLoading) {
      return 'Loading invoices...';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final permissions = context.watch<PermissionProvider>();
    final modules = _modulesFor(permissions);
    final provider = context.watch<InvoiceProvider>();
    final loaderMessage = _listLoaderMessage(provider);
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
        centerTitle: false,
        elevation: 0,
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
              'Sale Invoices',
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
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          if (modules.isNotEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TransactionModuleTabs(
                modules: modules,
                selectedIndex:
                    _selectedCategory.clamp(0, modules.length - 1),
                onSelected: (index) {
                  setState(() => _selectedCategory = index);
                  context
                      .read<InvoiceProvider>()
                      .setActiveModule(modules[index].id);
                },
              ),
            ),
          Expanded(
            child: Consumer<InvoiceProvider>(
              builder: (context, provider, child) {
                final isJewellery = provider.isJewellery;
                final isMix = provider.isMix;
                final isRough = provider.isRough;
                final recordCount = isJewellery
                    ? provider.jewelleryInvoices.length
                    : isMix
                        ? provider.mixItems.length
                        : isRough
                            ? provider.roughItems.length
                            : provider.invoices.length;
                final listTitle = isJewellery
                    ? 'Jewellery Invoices'
                    : isMix
                        ? 'Mix Invoices'
                        : isRough
                            ? 'Rough Invoices'
                            : 'All Invoices';

                return Stack(
                  children: [
                    NotificationListener<ScrollNotification>(
                      onNotification: (notification) {
                        if (notification is! ScrollUpdateNotification) {
                          return false;
                        }
                        if (!provider.hasMore ||
                            provider.isLoadingMore ||
                            provider.isListLoading) {
                          return false;
                        }
                        final metrics = notification.metrics;
                        if (metrics.maxScrollExtent <= 0) return false;
                        if (metrics.pixels < metrics.maxScrollExtent - 240) {
                          return false;
                        }
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (!context.mounted) return;
                          final p = context.read<InvoiceProvider>();
                          if (p.hasMore &&
                              !p.isLoadingMore &&
                              !p.isListLoading) {
                            p.loadMoreActive();
                          }
                        });
                        return false;
                      },
                      child: RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () => context
                      .read<InvoiceProvider>()
                      .refreshActiveList(silent: true),
                  child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
                    sliver: SliverToBoxAdapter(
                      child: Column(
                        children: [
                          _SummarySection(provider: provider),
                          const SizedBox(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child:_DeliveredStatusDropdown(provider: provider),
                              ),
                              const SizedBox(width: 10),
                              SizedBox(
                                width: 150,
                                child: _InvoicePartyDropdown(provider: provider),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(17),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primaryDark.withValues(
                                    alpha: 0.07,
                                  ),
                                  blurRadius: 16,
                                  offset: const Offset(0, 7),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: provider.searchController,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratMedium,
                                color: AppColors.textPrimary,
                                fontSize: 13,
                              ),
                              decoration: InputDecoration(
                                hintText: isJewellery
                                    ? 'Search jewellery invoice'
                                    : isMix
                                        ? 'Search mix invoice'
                                        : isRough
                                            ? 'Search rough invoice'
                                            : 'Search invoice or customer',
                                hintStyle: TextStyle(
                                  fontFamily: FontFamily.montserratRegular,
                                  color: AppColors.textSecondary,
                                  fontSize: 11.5,
                                ),
                                prefixIcon: const Icon(
                                  Icons.search_rounded,
                                  color: AppColors.primary,
                                ),
                                filled: true,
                                fillColor: AppColors.surface,
                                contentPadding:
                                const EdgeInsets.symmetric(
                                  vertical: 16,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  borderSide: BorderSide(
                                    color: AppColors.secondary.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(17),
                                  borderSide: const BorderSide(
                                    color: AppColors.primary,
                                    width: 1.4,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  listTitle,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratBold,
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
                                  color: AppColors.primary.withValues(
                                    alpha: 0.09,
                                  ),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '$recordCount RECORDS',
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratSemiBold,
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
                  if (isRough) ...[
                    if (provider.isRoughLoading && !provider.isLoadingMore)
                      const AppListCardShimmer()
                    else if (provider.roughItems.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            provider.roughError ??
                                'No matching rough invoices found',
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
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList.separated(
                          itemCount: provider.roughItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = provider.roughItems[index];
                            return _RoughInvoiceCard(
                              item: item,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChangeNotifierProvider.value(
                                      value: context.read<InvoiceProvider>(),
                                      child:
                                          RoughInvoiceDeliveryDetailScreen(
                                        saleInvoiceNo: item.saleInvoiceNo,
                                        item: item,
                                      ),
                                    ),
                                  ),
                                );
                                if (!context.mounted) return;
                                await context
                                    .read<InvoiceProvider>()
                                    .loadRough(silent: true);
                              },
                            );
                          },
                        ),
                      ),
                    if (provider.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                      ),
                  ] else if (isMix) ...[
                    if (provider.isMixLoading && !provider.isLoadingMore)
                      const AppListCardShimmer()
                    else if (provider.mixItems.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            provider.mixError ??
                                'No matching mix invoices found',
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
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList.separated(
                          itemCount: provider.mixItems.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = provider.mixItems[index];
                            return _MixInvoiceCard(
                              item: item,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChangeNotifierProvider.value(
                                      value: context.read<InvoiceProvider>(),
                                      child: MixInvoiceDeliveryDetailScreen(
                                        saleInvoiceNo: item.saleInvoiceNo,
                                        item: item,
                                      ),
                                    ),
                                  ),
                                );
                                if (!context.mounted) return;
                                await context
                                    .read<InvoiceProvider>()
                                    .loadMix(silent: true);
                              },
                            );
                          },
                        ),
                      ),
                    if (provider.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                      ),
                  ] else if (isJewellery) ...[
                    if (provider.isJewelleryLoading && !provider.isLoadingMore)
                      const AppListCardShimmer()
                    else if (provider.jewelleryInvoices.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(
                            provider.jewelleryError ??
                                'No matching jewellery invoices found',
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
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        sliver: SliverList.separated(
                          itemCount: provider.jewelleryInvoices.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final invoice = provider.jewelleryInvoices[index];
                            return _InvoiceCard(
                              invoice: invoice,
                              isJewellery: true,
                              transactionType: deliveryEmailTransactionType(
                                moduleId: AppPermissions.moduleJewellery,
                                isMemo: false,
                              ),
                              isDelivered: _isDelivered(invoice),
                              isDownloading:
                                  _downloadingInvoiceId == invoice.id,
                              onDownload: () =>
                                  _downloadDeliveredPdf(invoice),
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ChangeNotifierProvider.value(
                                      value: context.read<InvoiceProvider>(),
                                      child:
                                          JewelleryInvoiceDeliveryDetailScreen(
                                        saleInvoiceNo: invoice.id,
                                        invoice: invoice,
                                      ),
                                    ),
                                  ),
                                );
                                if (!context.mounted) return;
                                await context
                                    .read<InvoiceProvider>()
                                    .loadJewellery(silent: true);
                              },
                            );
                          },
                        ),
                      ),
                    if (provider.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                      ),
                  ] else if (provider.isInvoicesLoading &&
                      !provider.isLoadingMore)
                    const AppListCardShimmer()
                  else if (provider.invoices.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Center(
                        child: Text(
                          provider.invoicesError ??
                              'No matching invoices found',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratMedium,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else ...[
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      sliver: SliverList.separated(
                        itemCount: provider.invoices.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final invoice = provider.invoices[index];
                          return _InvoiceCard(
                            invoice: invoice,
                            transactionType: deliveryEmailTransactionType(
                              moduleId: AppPermissions.moduleStock,
                              isMemo: false,
                            ),
                            isDelivered: _isDelivered(invoice),
                            isDownloading: _downloadingInvoiceId == invoice.id,
                            onDownload: () => _downloadDeliveredPdf(invoice),
                            onTap: () async {
                              final result = await Navigator.pushNamed(
                                context,
                                AppRoutes.invoiceDetail,
                                arguments: {
                                  'invoice': invoice,
                                  'deliveredStatus':
                                      provider.selectedDeliveredStatus,
                                },
                              );
                              if (!context.mounted) return;
                              if (result == true) {
                                await context
                                    .read<InvoiceProvider>()
                                    .loadInvoices(reset: true, silent: true);
                              }
                            },
                          );
                        },
                      ),
                    ),
                    if (provider.isLoadingMore)
                      const SliverToBoxAdapter(
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(16, 0, 16, 28),
                          child: Center(
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: CircularProgressIndicator(strokeWidth: 2.4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ],
              ),
                ),
              ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
        ),
        if (loaderMessage != null) FullScreenLoader(message: loaderMessage),
      ],
    );
  }
}

class _InvoicePartyDropdown extends StatelessWidget {
  const _InvoicePartyDropdown({required this.provider});

  final InvoiceProvider provider;

  @override
  Widget build(BuildContext context) {
    return SearchablePartyPicker(
      parties: provider.parties,
      selectedParty: provider.selectedParty,
      isLoading: provider.isPartiesLoading,
      errorText: provider.partiesError,
      hintText: 'Party',
      onChanged: provider.selectParty,
    );
  }
}

class _DeliveredStatusDropdown extends StatelessWidget {
  const _DeliveredStatusDropdown({required this.provider});

  final InvoiceProvider provider;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        key: ValueKey(provider.selectedDeliveredStatus),
        initialValue: provider.selectedDeliveredStatus,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.primary,
          size: 20,
        ),
        decoration: InputDecoration(
          hintText: 'Status',
          filled: true,
          fillColor: AppColors.surface,
          prefixIcon: const Icon(
            Icons.filter_list_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide(
              color: AppColors.secondary.withValues(alpha: 0.8),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
          ),
        ),
        items: InvoiceProvider.deliveredStatusOptions
            .map(
              (status) => DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: provider.isListLoading
            ? null
            : (status) {
                if (status == null) return;
                provider.selectDeliveredStatus(status);
              },
      ),
    );
  }
}

class _SummarySection extends StatelessWidget {
  const _SummarySection({required this.provider});

  final InvoiceProvider provider;

  @override
  Widget build(BuildContext context) {
    if (provider.isJewellery) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'Count',
                  value: provider.summaryCount.toString(),
                  color: AppColors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'Total Amt',
                  value: _formatNumber(provider.summaryAmt),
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
                  label: 'Total Metal Weight',
                  value: _formatNumber(provider.summaryMetalWeight),
                  color: AppColors.primaryDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'Total Stone Weight',
                  value: _formatNumber(provider.summaryStoneWeight),
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
        ],
      );
    }

    if (provider.isMix || provider.isRough) {
      return Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'Count',
                  value: provider.summaryCount.toString(),
                  color: AppColors.accentDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'Total CTC',
                  value: _formatNumber(provider.summaryCts),
                  color: AppColors.accent,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _SummaryChip(
                  label: 'Total Amt',
                  value: _formatNumber(provider.summaryAmt),
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _SummaryChip(
                  label: 'Price Per Cts',
                  value: _formatNumber(provider.summaryPricePerCts),
                  color: AppColors.primaryDark,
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
                label: 'Count',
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
                label: 'Total Amt',
                value: _formatNumber(provider.summaryAmt),
                color: AppColors.primaryDark,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _SummaryChip(
                label: 'Total CTC',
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
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(2);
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
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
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
                fontSize: 10,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _InvoiceCard extends StatelessWidget {
  const _InvoiceCard({
    required this.invoice,
    required this.transactionType,
    required this.onTap,
    required this.isDelivered,
    required this.isDownloading,
    required this.onDownload,
    this.isJewellery = false,
  });

  final Invoice invoice;
  final bool isJewellery;
  final String transactionType;
  final VoidCallback onTap;
  final bool isDelivered;
  final bool isDownloading;
  final VoidCallback onDownload;

  @override
  Widget build(BuildContext context) {
    final isPending = invoice.status == InvoiceStatus.pending;
    final statusColor = isPending ? AppColors.accentDark : AppColors.success;
    final pcsValue = invoice.totalPcs > 0
        ? _formatNumber(invoice.totalPcs)
        : invoice.diamondCount.toString();
    final rate = invoice.averageRate;
    final finalAmt = invoice.listGrandTotal != 0
        ? invoice.listGrandTotal
        : invoice.grandTotal;
    final showMail = isDelivered &&
        context.watch<GeneralSettingProvider>().isDiamxAppMailSend;

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 16, 15, 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: statusColor.withValues(alpha: 0.22)),
            boxShadow: [
              BoxShadow(
                color: AppColors.primaryDark.withValues(alpha: 0.05),
                blurRadius: 16,
                offset: const Offset(0, 7),
              ),
            ],
          ),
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
                        colors: [AppColors.primary, AppColors.primaryDark],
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
                          invoice.customerName.isNotEmpty
                              ? invoice.customerName
                              : invoice.title,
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
                            invoice.id,
                            if (invoice.dateLabel.isNotEmpty) invoice.dateLabel,
                          ].join(' · '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratRegular,
                            color: AppColors.textSecondary,
                            fontSize: 9.5,
                          ),
                        ),
                        if (invoice.entryBy.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Entry By: ${invoice.entryBy}',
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
                    ),
                    child: Text(
                      invoice.statusLabel,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        color: statusColor,
                        fontSize: 8.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  DeliveryInfoMailActions(
                    transactionId: invoice.invoiceId,
                    transactionType: transactionType,
                    showMail: showMail,
                    onInfoTap: () => DeliveryInfoDialog.showForMemo(
                      context: context,
                      title: 'Delivery Info · ${invoice.id}',
                      billingCompanyName: invoice.billingCompanyName,
                      billingName: invoice.billingName,
                      billingAddress: invoice.billingAddress,
                      shippingCompanyName: invoice.shippingCompanyName,
                      shippingAddress: invoice.shippingAddress,
                      cityName: invoice.cityName,
                      stateName: invoice.stateName,
                      deliverBy: invoice.deliverBy,
                      deliverAssignBy: invoice.deliverAssignBy,
                      deliverDate: invoice.deliverDate,
                      deliveredDate: invoice.deliveredDate,
                      mailTelephoneNo: invoice.mailTelephoneNo,
                      shipTelephoneNo: invoice.shipTelephoneNo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Divider(
                height: 1,
                color: AppColors.secondary.withValues(alpha: 0.9),
              ),
              const SizedBox(height: 13),
              Row(
                children: [
                  if (isJewellery) ...[
                    Expanded(
                      child: _InvoiceValue(label: 'Total Pcs', value: pcsValue),
                    ),
                    Expanded(
                      child: _InvoiceValue(
                        label: 'Total Metal Weight',
                        value: invoice.totalMetalWeight.toStringAsFixed(2),
                      ),
                    ),
                    Expanded(
                      child: _InvoiceValue(
                        label: 'Total Stone Weight',
                        value: invoice.totalCarat.toStringAsFixed(3),
                      ),
                    ),
                    Expanded(
                      child: _InvoiceValue(
                        label: 'Final Amt',
                        value: _money(finalAmt),
                        highlight: true,
                      ),
                    ),
                  ] else ...[
                  Expanded(
                    child: _InvoiceValue(
                      label: 'TotalCts',
                      value: invoice.totalCarat.toStringAsFixed(3),
                    ),
                  ),
                  Expanded(
                    child: _InvoiceValue(label: 'Total Pcs', value: pcsValue),
                  ),
                  Expanded(
                    child: _InvoiceValue(
                      label: 'Rate',
                      value: _formatNumber(rate),
                    ),
                  ),
                  Expanded(
                    child: _InvoiceValue(
                      label: 'Final Amt',
                      value: _money(finalAmt),
                      highlight: true,
                    ),
                  ),
                  ],
                  if (isDelivered) ...[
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
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.primary,
                  ),
                ],
              ),
              if (showMail)
                ReceivePartyListRow(
                  receivePartyName: invoice.receivePartyName,
                  receivePartyMobileNo: invoice.receivePartyMobileNo,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InvoiceValue extends StatelessWidget {
  const _InvoiceValue({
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
            fontSize: 8,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: highlight ? AppColors.primary : AppColors.textPrimary,
            fontSize: 9.5,
          ),
        ),
      ],
    );
  }
}

String _money(double value) => '\$${value.toStringAsFixed(2)}';

class _JewelleryInvoiceCard extends StatelessWidget {
  const _JewelleryInvoiceCard({
    required this.item,
    required this.onTap,
  });

  final JewelleryInvoiceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isPending ? AppColors.accentDark : AppColors.success;
    final meta = [
      item.saleInvoiceNo,
      if (item.jewelleryNo.isNotEmpty) item.jewelleryNo,
      if (item.location.isNotEmpty) item.location,
    ].join(' · ');
    final typeLine = [
      if (item.type.isNotEmpty) item.type,
      if (item.subType.isNotEmpty) item.subType,
      if (item.metal.isNotEmpty) item.metal,
    ].join(' · ');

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
                              borderRadius: BorderRadius.circular(13),
                              color: AppColors.primary.withValues(alpha: 0.1),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: item.imageUrl.isNotEmpty
                                ? Image.network(
                                    item.imageUrl,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => const Icon(
                                      Icons.diamond_outlined,
                                      color: AppColors.primary,
                                    ),
                                  )
                                : const Icon(
                                    Icons.diamond_outlined,
                                    color: AppColors.primary,
                                  ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.name.isNotEmpty
                                      ? item.name
                                      : item.jewelleryNo,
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
                                  meta,
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (typeLine.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    typeLine,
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
                              item.status.isNotEmpty
                                  ? item.status
                                  : item.stockStatus,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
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
                          _JewelleryStat(
                            label: 'Metal',
                            value: '${item.metalWeight.toStringAsFixed(2)} g',
                          ),
                          _JewelleryStat(
                            label: 'Stone',
                            value:
                                '${item.stonePcs} / ${item.stoneWeight.toStringAsFixed(3)}',
                          ),
                          _JewelleryStat(
                            label: 'Final Amt',
                            value: '\$${item.finalAmt.toStringAsFixed(2)}',
                            alignEnd: true,
                          ),
                          const SizedBox(width: 6),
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

class _JewelleryStat extends StatelessWidget {
  const _JewelleryStat({
    required this.label,
    required this.value,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        crossAxisAlignment:
            alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratRegular,
              color: AppColors.textSecondary,
              fontSize: 8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              color: AppColors.textPrimary,
              fontSize: 9.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _MixInvoiceCard extends StatelessWidget {
  const _MixInvoiceCard({
    required this.item,
    required this.onTap,
  });

  final MixInvoiceDeliveryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final statusColor =
        item.isPending ? AppColors.accentDark : AppColors.success;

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
                                  item.partyName.isNotEmpty
                                      ? item.partyName
                                      : item.packetName,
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
                                    item.saleInvoiceNo,
                                    if (item.saleInvoiceDate.isNotEmpty)
                                      item.saleInvoiceDate,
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
                              item.status,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratSemiBold,
                                color: statusColor,
                                fontSize: 8.5,
                              ),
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
                            child: _InvoiceValue(
                              label: 'T. Pcs',
                              value: item.pcs.toStringAsFixed(0),
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'T. CTC',
                              value: item.cts.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'Price/CTC',
                              value: _formatNumber(
                                item.pricePerCts != 0
                                    ? item.pricePerCts
                                    : item.displayRate,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'T. Amt',
                              value: '\$${item.finalAmt.toStringAsFixed(2)}',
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

class _RoughInvoiceCard extends StatelessWidget {
  const _RoughInvoiceCard({
    required this.item,
    required this.onTap,
  });

  final RoughInvoiceDeliveryItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final title = item.sellerName.isNotEmpty
        ? item.sellerName
        : (item.itemName.isNotEmpty ? item.itemName : item.displayLot);
    final metaLine = [
      if (item.displayLot.isNotEmpty) item.displayLot,
      if (item.categoryName.isNotEmpty) item.categoryName,
    ].join(' · ');

    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.secondary.withValues(alpha: 0.85),
            ),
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
                  child: Container(width: 4, color: AppColors.accentDark),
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
                                  title.isNotEmpty
                                      ? title
                                      : item.saleInvoiceNo,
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
                                    item.saleInvoiceNo,
                                    if (item.saleInvoiceDate.isNotEmpty)
                                      item.saleInvoiceDate,
                                  ].join(' · '),
                                  style: TextStyle(
                                    fontFamily: FontFamily.montserratMedium,
                                    color: AppColors.textSecondary,
                                    fontSize: 9.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (metaLine.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    metaLine,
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
                          if (item.rejectionOrLot.isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.accentDark.withValues(
                                  alpha: 0.11,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: AppColors.accentDark.withValues(
                                    alpha: 0.18,
                                  ),
                                ),
                              ),
                              child: Text(
                                item.rejectionOrLot,
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratSemiBold,
                                  color: AppColors.accentDark,
                                  fontSize: 8.5,
                                ),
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
                            child: _InvoiceValue(
                              label: 'T. Pcs',
                              value: '${item.pcs}',
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'T. CTC',
                              value: item.cts.toStringAsFixed(3),
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'Price/CTC',
                              value: _formatNumber(
                                item.pricePerCts != 0
                                    ? item.pricePerCts
                                    : item.displayRate,
                              ),
                            ),
                          ),
                          Expanded(
                            child: _InvoiceValue(
                              label: 'T. Amt',
                              value:
                                  '\$${item.displayAmt.toStringAsFixed(2)}',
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
