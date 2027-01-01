import 'dart:convert';

import 'package:diamax_flutter/utills/app_images.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/branch.dart';
import '../../../models/dashboard_stock_model.dart';
import '../../../providers/branch_session_provider.dart';
import '../../../providers/dashboard_stock_provider.dart';
import '../../../services/api_service.dart';
import '../../../services/client_code_storage.dart';
import '../../../services/get_stroage_data.dart';
import '../../../widgets/app_loader.dart';
import 'CommonScaffold.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onViewAllTransactions;
  final VoidCallback? onMenuTap;

  const DashboardScreen({
    super.key,
    this.onViewAllTransactions,
    this.onMenuTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedClient = 'All Clients';

  final Color blue = AppColors.primary;
  final Color orange = AppColors.accentDark;
  final Color green = AppColors.success;
  final Color red = const Color(0xFFE65B54);
  final Color purple = AppColors.primaryLight;

  static const double _dropdownHeight = 52;
  Color get _textPrimary => AppColors.textPrimary;

  Color get _textSecondary => AppColors.textSecondary;

  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  List<Branch> _branches = [];
  int? _selectedBranchId;
  int? _lastSessionBranchId;
  bool _branchLoading = false;
  String? _branchError;
  String _selectedType = '';

  static const List<MapEntry<String, String>> _typeItems = [
    MapEntry('', 'All'),
    MapEntry('ROUGH', 'ROUGH'),
    MapEntry('JEWELLERY', 'JEWELLERY'),
    MapEntry('CERTI', 'CERTI'),
    MapEntry('MIX', 'MIX'),
  ];

  @override
  void initState() {
    super.initState();
    _loadBranches();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context
            .read<DashboardStockProvider>()
            .loadDashboardStock(branchId: _selectedBranchId);
      }
    });
  }

  Future<void> _loadBranches() async {
    setState(() {
      _branchLoading = true;
      _branchError = null;
    });

    try {
      final rawLogin = GetStorageData.readString(GetStorageData.loginData);
      Map<String, dynamic> loginJson = {};
      if (rawLogin is String && rawLogin.isNotEmpty) {
        loginJson = Map<String, dynamic>.from(jsonDecode(rawLogin));
      } else if (rawLogin is Map) {
        loginJson = Map<String, dynamic>.from(rawLogin);
      }

      final savedCode = await const ClientCodeStorage().getClientCode();
      final productId = (savedCode != null && savedCode.isNotEmpty)
          ? savedCode
          : (loginJson['Product_ID']?.toString() ?? '');

      final res = await ApiService.shared().getAllBranch(
        loginJson: loginJson,
        productId: productId,
      );

      if (!mounted) return;

      if (res.hasError) {
        setState(() => _branchError = res.error);
      } else {
        final loginMap = loginJson['login'] is Map
            ? Map<String, dynamic>.from(loginJson['login'] as Map)
            : loginJson;
        final loginBranchId = int.tryParse(
          loginMap['Branch_Id']?.toString() ?? '',
        );
        final hasLoginBranch = loginBranchId != null &&
            res.result.any((b) => b.ledgerId == loginBranchId);

        setState(() {
          _branches = res.result;
          _selectedBranchId ??= hasLoginBranch ? loginBranchId : 0;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _branchError = 'Unable to load branches');
    } finally {
      if (mounted) setState(() => _branchLoading = false);
    }
  }

  int _selectedCategory = 0;

  static const List<String> _categories = [
    'Polished Diamond',
    'Loose Diamond',
    'Jewellery',
    'Gems Stone',
    'Watch',
  ];

  static const List<IconData> _categoryIcons = [
    Icons.diamond_outlined,
    Icons.diamond_rounded,
    Icons.diamond,
    Icons.circle_outlined,
    Icons.watch_outlined,
  ];

  void _syncBranchFromSession(int branchId) {
    if (branchId <= 0) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted || _lastSessionBranchId == branchId) return;
      final previousBranchId = _lastSessionBranchId;
      _lastSessionBranchId = branchId;
      // First observation is the login branch already used by the dashboard filter.
      if (previousBranchId == null) return;

      setState(() => _selectedBranchId = branchId);
      final stockProvider = context.read<DashboardStockProvider>();
      while (stockProvider.isLoading && mounted) {
        await Future<void>.delayed(const Duration(milliseconds: 40));
      }
      if (!mounted) return;
      stockProvider.loadDashboardStock(branchId: branchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final dashboardProvider = context.watch<DashboardStockProvider>();
    _syncBranchFromSession(context.watch<BranchSessionProvider>().branchId);

    return CommonScaffold(
      title: 'Dashboard',
      // Open navigation drawer
      onMenuTap: widget.onMenuTap,
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: Row(
                    children: [
                      Expanded(child: _buildBranchDropdown()),
                      const SizedBox(width: 10),
                      Expanded(child: _buildTypeDropdown()),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    // physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 115),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeading(
                          'Overview',
                          'Your business performance at a glance',
                        ),
                        const SizedBox(height: 14),
                        _buildSummaryCards(dashboardProvider),
                        const SizedBox(height: 26),
                        _buildSalesChart(dashboardProvider),
                        const SizedBox(height: 20),
                        _buildRecentTransactions(dashboardProvider),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (dashboardProvider.isLoading)
            const FullScreenLoader(message: 'Loading dashboard...'),
        ],
      ),
    );
  }

  // SECTION HEADING

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            color: _textPrimary,
            fontSize: 18,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            color: _textSecondary,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }

  // COMMON CARD DECORATION

  BoxDecoration _cardDecoration({double radius = 20}) {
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

  // BRANCH DROPDOWN
  Widget _buildBranchDropdown() {
    final items = <MapEntry<int, String>>[
      const MapEntry(0, 'All Branches'),
      ..._branches.map((b) => MapEntry(b.ledgerId, b.displayName)),
    ];

    final selectedItem = items.where((e) => e.key == _selectedBranchId);

    final selectedName = selectedItem.isNotEmpty
        ? selectedItem.first.value
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Branch',
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        SizedBox(
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final menuWidth = constraints.maxWidth;

              return MenuAnchor(
                alignmentOffset: Offset.zero,
                style: MenuStyle(
                  minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
                  maximumSize: WidgetStatePropertyAll(Size(menuWidth, 280)),
                  backgroundColor: const WidgetStatePropertyAll(
                    AppColors.surface,
                  ),
                  elevation: const WidgetStatePropertyAll(6),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 6),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                menuChildren: items.map((e) {
                  final isSelected = _selectedBranchId == e.key;

                  return SizedBox(
                    width: menuWidth,
                    child: MenuItemButton(
                      onPressed: () {
                        setState(() {
                          _selectedBranchId = e.key;
                        });
                        context
                            .read<DashboardStockProvider>()
                            .loadDashboardStock(branchId: e.key);
                      },
                      style: ButtonStyle(
                        minimumSize: const WidgetStatePropertyAll(
                          Size(double.infinity, 46),
                        ),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: isSelected
                                    ? FontFamily.montserratSemiBold
                                    : FontFamily.montserratMedium,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                builder: (context, controller, child) {
                  return InkWell(
                    onTap: _branchLoading
                        ? null
                        : () {
                            if (controller.isOpen) {
                              controller.close();
                            } else {
                              controller.open();
                            }
                          },
                    borderRadius: BorderRadius.circular(15),
                    child: InputDecorator(
                      isEmpty: selectedName == null,
                      decoration: InputDecoration(
                        // prefixIcon: const Icon(
                        //   Icons.apartment_outlined,
                        //   color: AppColors.primary,
                        // ),
                        suffixIcon: _branchLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.secondary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                      child: Text(
                        _branchLoading
                            ? 'Loading branches...'
                            : selectedName ?? (_branchError ?? 'Select Branch'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratMedium,
                          color: selectedName == null
                              ? AppColors.textSecondary.withValues(alpha: 0.65)
                              : AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTypeDropdown() {
    final selectedItem = _typeItems.where((e) => e.key == _selectedType);
    final selectedName =
        selectedItem.isNotEmpty ? selectedItem.first.value : 'All';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Type',
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final menuWidth = constraints.maxWidth;

              return MenuAnchor(
                alignmentOffset: Offset.zero,
                style: MenuStyle(
                  minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
                  maximumSize: WidgetStatePropertyAll(Size(menuWidth, 280)),
                  backgroundColor: const WidgetStatePropertyAll(
                    AppColors.surface,
                  ),
                  elevation: const WidgetStatePropertyAll(6),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 6),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                menuChildren: _typeItems.map((e) {
                  final isSelected = _selectedType == e.key;

                  return SizedBox(
                    width: menuWidth,
                    child: MenuItemButton(
                      onPressed: () {
                        setState(() => _selectedType = e.key);
                        context.read<DashboardStockProvider>().loadDashboardStock(
                              branchId: _selectedBranchId,
                              type: e.key,
                            );
                      },
                      style: ButtonStyle(
                        minimumSize: const WidgetStatePropertyAll(
                          Size(double.infinity, 46),
                        ),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: isSelected
                                    ? FontFamily.montserratSemiBold
                                    : FontFamily.montserratMedium,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                builder: (context, controller, child) {
                  return InkWell(
                    onTap: () {
                      if (controller.isOpen) {
                        controller.close();
                      } else {
                        controller.open();
                      }
                    },
                    borderRadius: BorderRadius.circular(15),
                    child: InputDecorator(
                      decoration: InputDecoration(
                        // prefixIcon: const Icon(
                        //   Icons.category_outlined,
                        //   color: AppColors.primary,
                        // ),
                        suffixIcon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.primary,
                          size: 22,
                        ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.secondary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                      child: Text(
                        selectedName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratMedium,
                          color: AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // SUMMARY CARDS

  String _fmtAmt(double v) {
    final fixed = v.toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0].replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]},',
    );
    return '$intPart.${parts[1]}';
  }

  String _fmtCts(double v) => v.toStringAsFixed(2);

  String _fmtDate(DateTime? d) {
    if (d == null) return '-';
    final dd = d.day.toString().padLeft(2, '0');
    final mm = d.month.toString().padLeft(2, '0');
    return '$dd/$mm/${d.year}';
  }

  Widget _buildSummaryCards(DashboardStockProvider p) {
    final polish = p.polishDiamond;
    final jewellery = p.jewelleryStock;
    final loose = p.looseDiamond;

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.12,
      // slightly taller for the ct line
      padding: EdgeInsets.zero,
      children: [
        _summaryCard(
          title: 'Polish Diamond',
          value: _fmtAmt(polish?.amount ?? 0),
          ct: _fmtCts(polish?.cts ?? 0),
          assetIcon: AppImages.polishDiamond,
          iconColor: blue,
          positive: true,
          pcs: '${polish?.pcs ?? 0}',
        ),
        _summaryCard(
          title: 'Jewellery',
          value: _fmtAmt(jewellery?.amount ?? 0),
          ct: _fmtCts(jewellery?.cts ?? 0),
          assetIcon: AppImages.jewellery,
          iconColor: orange,
          positive: true,
          pcs: '${jewellery?.pcs ?? 0}',
        ),
        _summaryCard(
          title: 'Loose Diamond',
          value: _fmtAmt(loose?.amount ?? 0),
          ct: _fmtCts(loose?.cts ?? 0),
          pcs: '${loose?.pcs ?? 0}',
          assetIcon: AppImages.looseDiamond,
          iconColor: purple,
          positive: false,
        ),
        _summaryCard(
          title: 'Total Sales',
          value: _fmtAmt(p.totalSalesAmount),
          ct: _fmtCts(p.totalSalesCts),
          pcs: '${p.totalSalesPcs}',
          assetIcon: AppImages.totalSales,
          iconColor: green,
          positive: true,
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String ct,
    String? assetIcon,
    IconData? icon,
    required Color iconColor,
    required bool positive,
    required String pcs,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(radius: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 37,
                height: 37,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: assetIcon != null
                    ? Image.asset(
                        assetIcon,
                        fit: BoxFit.contain,
                        color: iconColor,
                        colorBlendMode: BlendMode.srcIn,
                      )
                    : Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: _textPrimary,
                fontSize: 17,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$pcs PCS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    color: _textPrimary,
                    fontSize: 10,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '$ct CT',
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    color: iconColor,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SALES CHART

  Widget _buildSalesChart(DashboardStockProvider p) {
    final chartPoints = p.chartLast7;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 13),
      decoration: _cardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sales Trend',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        color: _textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Last ${chartPoints.length} available dates',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        color: _textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              _legend(blue, 'Sales'),
              const SizedBox(width: 12),
              _legend(orange, 'Memo'),
            ],
          ),
          const SizedBox(height: 21),
          SizedBox(
            height: 155,
            width: double.infinity,
            child: chartPoints.isEmpty
                ? Center(
                    child: Text(
                      'No chart data available',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        color: _textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  )
                : CustomPaint(
                    painter: SalesChartPainter(
                      salesColor: blue,
                      memoColor: orange,
                      points: chartPoints,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: _textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  // RECENT TRANSACTIONS

  // -------------------------------------------------------------------------
  // RECENT TRANSACTIONS
  // -------------------------------------------------------------------------

  IconData _transactionIcon(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('sale')) return Icons.diamond_outlined;
    if (lower.contains('memo')) return Icons.description_outlined;
    if (lower.contains('hold')) return Icons.hourglass_bottom_rounded;
    return Icons.receipt_long_outlined;
  }

  Color _transactionColor(String type) {
    final lower = type.toLowerCase();
    if (lower.contains('sale')) return blue;
    if (lower.contains('memo')) return purple;
    if (lower.contains('hold')) return orange;
    return green;
  }

  Widget _buildRecentTransactions(DashboardStockProvider p) {
    final transactions = p.transactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: _textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                widget.onViewAllTransactions?.call();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: blue,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Category UI only - no filtering
        // _buildCategoryTabs(),

        const SizedBox(height: 12),

        // Transaction List
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
          decoration: _cardDecoration(radius: 19),
          child: transactions.isEmpty
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Text(
                      p.error ?? 'No recent transactions',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        color: _textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ),
                )
              : Column(
                  children: List.generate(transactions.length, (index) {
                    final t = transactions[index];

                    return Column(
                      children: [
                        _transactionRow(
                          icon: _transactionIcon(t.type),
                          iconColor: _transactionColor(t.type),
                          type: t.type,
                          code: t.invoiceNo.isNotEmpty ? t.invoiceNo : '-',
                          date: _fmtDate(t.date),
                          amount: _fmtAmt(t.amount),
                        ),
                        if (index != transactions.length - 1)
                          _transactionDivider(),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }

  Widget _transactionDivider() {
    return Divider(height: 1, thickness: 0.8, color: _borderColor);
  }

  Widget _transactionRow({
    required IconData icon,
    required Color iconColor,
    required String type,
    required String code,
    required String date,
    required String amount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: iconColor,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  code,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    color: _textPrimary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  date,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratRegular,
                    color: _textSecondary,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            amount,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: _textPrimary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // CATEGORY TABS
  // -------------------------------------------------------------------------

  Widget _buildCategoryTabs() {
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
        children: List.generate(_categories.length, (index) {
          final selected = _selectedCategory == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = index;
                });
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
                      _categoryIcons[index],
                      size: 17,
                      color: selected ? Colors.white : _textPrimary,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        _categories[index],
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
}

// CUSTOM SALES CHART

class SalesChartPainter extends CustomPainter {
  final Color salesColor;
  final Color memoColor;
  final List<DashboardSaleMemo> points;

  SalesChartPainter({
    required this.salesColor,
    required this.memoColor,
    required this.points,
  });

  String _formatAxis(double v) {
    if (v <= 0) return '0';
    if (v >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (v >= 1000) return '${(v / 1000).toStringAsFixed(0)}k';
    return v.toStringAsFixed(0);
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (points.isEmpty) return;

    const left = 38.0;
    const right = 12.0;
    const top = 8.0;
    const bottom = 23.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final sales = points.map((e) => e.saleAmount).toList();
    final memo = points.map((e) => e.memoAmount).toList();

    double maxVal = 0;
    for (final v in sales) {
      if (v > maxVal) maxVal = v;
    }
    for (final v in memo) {
      if (v > maxVal) maxVal = v;
    }
    if (maxVal <= 0) maxVal = 1;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF3)
      ..strokeWidth = 0.9;

    final axisPaint = Paint()
      ..color = const Color(0xFFD4DCE7)
      ..strokeWidth = 1;

    const labelStyle = TextStyle(
      color: Color(0xFF8995A8),
      fontSize: 9,
      fontWeight: FontWeight.w600,
    );

    for (int i = 0; i <= 3; i++) {
      final y = top + chartHeight * i / 3;
      final labelVal = maxVal * (3 - i) / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      _drawText(
        canvas,
        _formatAxis(labelVal),
        Offset(0, y - 5),
        labelStyle,
      );
    }

    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + chartHeight),
      axisPaint,
    );

    canvas.drawLine(
      Offset(left, top + chartHeight),
      Offset(size.width - right, top + chartHeight),
      axisPaint,
    );

    final count = points.length;
    for (int i = 0; i < count; i++) {
      final x = count == 1
          ? left + chartWidth / 2
          : left + chartWidth * i / (count - 1);
      final d = points[i].date;
      final label = d != null ? '${d.day}/${d.month}' : '${i + 1}';

      final textPainter = TextPainter(
        text: TextSpan(text: label, style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 14),
      );
    }

    _drawLine(
      canvas,
      sales,
      salesColor,
      left,
      top,
      chartWidth,
      chartHeight,
      maxVal,
    );
    _drawLine(
      canvas,
      memo,
      memoColor,
      left,
      top,
      chartWidth,
      chartHeight,
      maxVal,
    );
  }

  void _drawLine(
    Canvas canvas,
    List<double> values,
    Color color,
    double left,
    double top,
    double width,
    double height,
    double maxVal,
  ) {
    final path = Path();
    final dotPoints = <Offset>[];
    final count = values.length;

    for (int i = 0; i < count; i++) {
      final x = count == 1 ? left + width / 2 : left + width * i / (count - 1);
      final y = top + height - (values[i] / maxVal) * height;

      final point = Offset(x, y);
      dotPoints.add(point);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (count > 1) {
      canvas.drawPath(path, linePaint);
    }

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final point in dotPoints) {
      canvas.drawCircle(point, 4, dotPaint);
      canvas.drawCircle(point, 2.2, innerPaint);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant SalesChartPainter oldDelegate) {
    return oldDelegate.salesColor != salesColor ||
        oldDelegate.memoColor != memoColor ||
        oldDelegate.points != points;
  }
}
