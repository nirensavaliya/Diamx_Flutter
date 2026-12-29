import 'package:diamax_flutter/models/admin_transaction_memo_model.dart';
import 'package:diamax_flutter/models/admin_transaction_sale_model.dart';
import 'package:diamax_flutter/providers/admin_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/admin_transaction_hold_model.dart';
import '../CommonScaffold.dart';
import 'transactions_screen.dart';

class TransactionDetailScreen extends StatefulWidget {
  final TransactionItem item;
  final AdminMemoSummary? memoSummary;
  final AdminHoldSummary? holdSummary;
  final AdminSaleInvoiceSummary? saleSummary;

  const TransactionDetailScreen({
    super.key,
    required this.item,
    this.memoSummary,
    this.holdSummary,
    this.saleSummary,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  TransactionItem get item => widget.item;
  AdminMemoSummary? get memoSummary => widget.memoSummary;
  AdminHoldSummary? get holdSummary => widget.holdSummary;
  AdminSaleInvoiceSummary? get saleSummary => widget.saleSummary;

  @override
  void initState() {
    super.initState();
    if (memoSummary != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AdminTransactionProvider>().loadMemoDetail(
          memoId: memoSummary!.memoId,
          memoNo: memoSummary!.memoNo,
        );
      });
    }
    if (holdSummary != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AdminTransactionProvider>().loadHoldDetail(
          holdId: holdSummary!.holdId,
          holdNo: holdSummary!.holdNo,
        );
      });
    }
    if (saleSummary != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        context.read<AdminTransactionProvider>().loadSaleDetail(
          invoiceId: saleSummary!.invoiceId,
          invoiceNo: saleSummary!.invoiceNo,
        );
      });
    }
  }

  String get _typeLabel {
    switch (item.type) {
      case TransactionType.sale:
        return 'Sale';
      case TransactionType.memo:
        return 'Memo';
      case TransactionType.hold:
        return 'Hold';
    }
  }

  String get _statusLabel {
    switch (item.type) {
      case TransactionType.sale:
        return 'Completed';
      case TransactionType.memo:
        return 'On Memo';
      case TransactionType.hold:
        return 'On Hold';
    }
  }

  IconData get _icon {
    switch (item.type) {
      case TransactionType.sale:
        return Icons.shopping_cart_rounded;
      case TransactionType.memo:
        return Icons.description_rounded;
      case TransactionType.hold:
        return Icons.hourglass_bottom_rounded;
    }
  }

  Color get _color {
    switch (item.type) {
      case TransactionType.sale:
        return AppColors.primary;
      case TransactionType.memo:
        return AppColors.primaryLight;
      case TransactionType.hold:
        return AppColors.accentDark;
    }
  }

  int get _total =>
      int.tryParse(item.amount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  int get _subTotal => (_total / 1.015).round();

  int get _gst => _total - _subTotal;

  // 245000 -> ₹2,45,000
  String _money(int value) {
    final s = value.toString();
    if (s.length <= 3) return '₹$s';
    final head = s.substring(0, s.length - 3).replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+$)'),
          (_) => ',',
    );
    return '₹$head,${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    final isMemoApi = memoSummary != null;
    final isHoldApi = holdSummary != null;
    final isSaleApi = saleSummary != null;
    final isApi = isMemoApi || isHoldApi || isSaleApi;
    final provider = isApi ? context.watch<AdminTransactionProvider>() : null;

    // Memo
    final stones = provider?.memoDetailStones ?? const <AdminMemoDetailStone>[];
    final firstStone = stones.isNotEmpty ? stones.first : null;
    final double totalMemoAmt = stones.fold(0.0, (s, e) => s + e.memoAmt);
    final double totalFinalAmt = stones.isNotEmpty
        ? stones.fold(0.0, (s, e) => s + e.finalAmt)
        : (memoSummary?.netAmt ?? 0.0);
    final double totalCts = stones.isNotEmpty
        ? stones.fold(0.0, (s, e) => s + e.cts)
        : (memoSummary?.totalCarat ?? 0.0);
    final int totalPcs = stones.isNotEmpty
        ? stones.fold(0, (s, e) => s + e.pcs)
        : (memoSummary?.totalPacketPcs ?? 0);

    // Hold
    final holdStones =
        provider?.holdDetailStones ?? const <AdminHoldDetailStone>[];
    final firstHold = holdStones.isNotEmpty ? holdStones.first : null;
    final double holdTotalAmt = holdStones.isNotEmpty
        ? holdStones.fold(0.0, (s, e) => s + e.holdAmt)
        : (holdSummary?.totalAmt ?? 0.0);
    final double holdFinalAmt = holdStones.isNotEmpty
        ? holdStones.fold(0.0, (s, e) => s + e.finalAmt)
        : (holdSummary?.totalAmt ?? 0.0);
    final double holdCts = holdStones.isNotEmpty
        ? holdStones.fold(0.0, (s, e) => s + e.cts)
        : (holdSummary?.totalCarat ?? 0.0);
    final int holdPcs = holdStones.isNotEmpty
        ? holdStones.fold(0, (s, e) => s + e.pcs)
        : (holdSummary?.totalStone ?? 0);

    // Sale
    final saleStones =
        provider?.saleDetailStones ?? const <AdminSaleDetailStone>[];
    final firstSale = saleStones.isNotEmpty ? saleStones.first : null;
    final double saleAmt = saleStones.isNotEmpty
        ? saleStones.fold(0.0, (s, e) => s + e.saleAmt)
        : (saleSummary?.totalAmt ?? 0.0);
    final double saleFinalAmt = saleStones.isNotEmpty
        ? saleStones.fold(0.0, (s, e) => s + e.finalAmt)
        : (saleSummary?.netAmt ?? 0.0);
    final double saleCts = saleStones.isNotEmpty
        ? saleStones.fold(0.0, (s, e) => s + e.cts)
        : (saleSummary?.totalCarat ?? 0.0);
    final int salePcs = saleStones.isNotEmpty
        ? saleStones.fold(0, (s, e) => s + e.pcs)
        : (saleSummary?.totalPacketPcs ?? 0);

    String statusText = _statusLabel;
    String amountText = item.amount;
    if (isMemoApi) {
      statusText = firstStone?.status.isNotEmpty == true
          ? firstStone!.status
          : (memoSummary!.status.isNotEmpty
          ? memoSummary!.status
          : _statusLabel);
      amountText = '\$${totalFinalAmt.toStringAsFixed(2)}';
    } else if (isHoldApi) {
      statusText = firstHold?.status.isNotEmpty == true
          ? firstHold!.status
          : (holdSummary!.status.isNotEmpty
          ? holdSummary!.status
          : _statusLabel);
      amountText = '\$${holdFinalAmt.toStringAsFixed(2)}';
    } else if (isSaleApi) {
      statusText = firstSale?.status.isNotEmpty == true
          ? firstSale!.status
          : (saleSummary!.status.isNotEmpty
          ? saleSummary!.status
          : _statusLabel);
      amountText = '\$${saleFinalAmt.toStringAsFixed(2)}';
    }

    final bool isLoading = (isMemoApi && provider!.isMemoDetailLoading) ||
        (isHoldApi && provider!.isHoldDetailLoading) ||
        (isSaleApi && provider!.isSaleDetailLoading);

    // Ye rows header card ke andar dikhengi (Payment Summary hata diya)
    final List<Widget> summaryRows = isMemoApi
        ? [
      _row('Total Pcs', '$totalPcs'),
      _row('Total Carat', '${totalCts.toStringAsFixed(3)} ct'),
      if (stones.isNotEmpty)
        _row('Memo Amount', '\$${totalMemoAmt.toStringAsFixed(2)}'),
    ]
        : isHoldApi
        ? [
      _row('Total Pcs', '$holdPcs'),
      _row('Total Carat', '${holdCts.toStringAsFixed(3)} ct'),
      if (holdStones.isNotEmpty)
        _row('Hold Amount', '\$${holdTotalAmt.toStringAsFixed(2)}'),
    ]
        : isSaleApi
        ? [
      _row('Total Pcs', '$salePcs'),
      _row('Total Carat', '${saleCts.toStringAsFixed(3)} ct'),
      _row('Sale Amount', '\$${saleAmt.toStringAsFixed(2)}'),
      _row('Paid',
          '\$${saleSummary!.paymentAmount.toStringAsFixed(2)}'),
      _row('Outstanding',
          '\$${saleSummary!.outstandingAmount.toStringAsFixed(2)}'),
    ]
        : [
      _row('Sub Total', _money(_subTotal)),
      _row('Discount', _money(0)),
      _row('GST (1.5%)', _money(_gst)),
    ];

    return CommonScaffold(
      title: 'Transaction Details',
      showBack: true,
      onBackTap: () => Navigator.pop(context),
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
              children: [
                _buildHeaderCard(
                  statusText: statusText,
                  amountText: amountText,
                  summaryRows: summaryRows,
                ),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.person_outline_rounded,
                  title: 'Party Details',
                  children: isMemoApi
                      ? [
                    _row(
                      'Party Name',
                      (firstStone?.partyName.isNotEmpty == true
                          ? firstStone!.partyName
                          : memoSummary!.partyName)
                          .ifEmpty('-'),
                    ),
                    _row('Memo No.', memoSummary!.memoNo.ifEmpty('-')),
                    _row('Memo Date', memoSummary!.memoDate.ifEmpty('-')),
                    _row(
                      'Status',
                      (firstStone?.status.isNotEmpty == true
                          ? firstStone!.status
                          : memoSummary!.status)
                          .ifEmpty('-'),
                    ),
                  ]
                      : isSaleApi
                      ? [
                    _row(
                      'Party Name',
                      (firstSale?.partyName.isNotEmpty == true
                          ? firstSale!.partyName
                          : saleSummary!.partyName)
                          .ifEmpty('-'),
                    ),
                    _row('Invoice No.',
                        saleSummary!.invoiceNo.ifEmpty('-')),
                    _row('Invoice Date',
                        saleSummary!.invoiceDate.ifEmpty('-')),
                    _row(
                      'Status',
                      (firstSale?.status.isNotEmpty == true
                          ? firstSale!.status
                          : saleSummary!.status)
                          .ifEmpty('-'),
                    ),
                  ]
                      : [
                    _row('Party Name', item.party),
                  ],
                ),
                const SizedBox(height: 14),
                if (isMemoApi)
                  _buildMemoStonesSection(provider!)
                else if (isHoldApi)
                  _buildHoldStonesSection(provider!)
                else if (isSaleApi)
                    _buildSaleStonesSection(provider!)
                  else
                    _buildStoneCard(),
              ],
            ),
          ),
          if (isLoading) const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  // ---------- Stone sections ----------

  Widget _messageCard(String text) {
    return _section(
      icon: Icons.diamond_outlined,
      title: 'Stone Details',
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(
            text,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMemoStonesSection(AdminTransactionProvider provider) {
    if (provider.isMemoDetailLoading) return const SizedBox.shrink();
    if (provider.memoDetailError != null) {
      return _messageCard(provider.memoDetailError!);
    }

    final stones = provider.memoDetailStones;
    if (stones.isEmpty) return _messageCard('No stone details found');

    return Column(
      children: List.generate(stones.length, (index) {
        final s = stones[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index == stones.length - 1 ? 0 : 10),
          child: _stoneTile(
            shape: s.shapeName,
            cts: s.cts,
            color: s.colorName,
            clarity: s.clarityName,
            stoneNo: s.stoneNo,
            cutPolSym: [s.cutName, s.polishName, s.symmName]
                .map((e) => e.ifEmpty('-'))
                .join(' '),
            cert: s.labReportNo,
            discount: s.memoDiscount,
            total: s.finalAmt,
            rate: s.memoRate,
          ),
        );
      }),
    );
  }

  Widget _buildHoldStonesSection(AdminTransactionProvider provider) {
    if (provider.isHoldDetailLoading) return const SizedBox.shrink();
    if (provider.holdDetailError != null) {
      return _messageCard(provider.holdDetailError!);
    }

    final stones = provider.holdDetailStones;
    if (stones.isEmpty) return _messageCard('No stone details found');

    return Column(
      children: List.generate(stones.length, (index) {
        final s = stones[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index == stones.length - 1 ? 0 : 10),
          child: _stoneTile(
            shape: s.shapeName,
            cts: s.cts,
            color: s.colorName,
            clarity: s.clarityName,
            stoneNo: s.stoneNo,
            cutPolSym: [s.cutName, s.polishName, s.symmName]
                .map((e) => e.ifEmpty('-'))
                .join(' '),
            cert: s.labReportNo,
            discount: s.holdDiscount,
            total: s.finalAmt,
            rate: s.holdRate,
          ),
        );
      }),
    );
  }

  Widget _buildSaleStonesSection(AdminTransactionProvider provider) {
    if (provider.isSaleDetailLoading) return const SizedBox.shrink();
    if (provider.saleDetailError != null) {
      return _messageCard(provider.saleDetailError!);
    }

    final stones = provider.saleDetailStones;
    if (stones.isEmpty) return _messageCard('No stone details found');

    return Column(
      children: List.generate(stones.length, (index) {
        final s = stones[index];
        return Padding(
          padding: EdgeInsets.only(bottom: index == stones.length - 1 ? 0 : 10),
          child: _stoneTile(
            shape: s.shapeName,
            cts: s.cts,
            color: s.colorName,
            clarity: s.clarityName,
            stoneNo: s.stoneNo,
            cutPolSym: [s.cutName, s.polishName, s.symmName]
                .map((e) => e.ifEmpty('-'))
                .join(' '),
            cert: s.labReportNo,
            discount: s.saleDiscount,
            total: s.finalAmt,
            rate: s.saleRate,
          ),
        );
      }),
    );
  }

  // 3-row stone card (title nahi)
  Widget _stoneTile({
    required String shape,
    required double cts,
    required String color,
    required String clarity,
    required String stoneNo,
    required String cutPolSym,
    required String cert,
    required double discount,
    required double total,
    required double rate,
  }) {
    final TextStyle bold = TextStyle(
      fontFamily: FontFamily.montserratBold,
      fontSize: 12,
      color: AppColors.textPrimary,
    );
    final TextStyle light = TextStyle(
      fontFamily: FontFamily.montserratMedium,
      fontSize: 12,
      color: AppColors.textSecondary,
    );

    Widget cell(String text, TextStyle style, Alignment align, int flex) {
      return Expanded(
        flex: flex,
        child: Align(
          alignment: align,
          child: Text(
            text,
            style: style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          // Row 1: Shape | Cts | Color | Clarity
          Row(
            children: [
              cell(shape.ifEmpty('-'), bold, Alignment.centerLeft, 3),
              cell('${cts.toStringAsFixed(3)} Cts', bold, Alignment.center, 3),
              cell(color.ifEmpty('-'), light, Alignment.center, 2),
              cell(clarity.ifEmpty('-'), light, Alignment.centerRight, 2),
            ],
          ),
          const SizedBox(height: 8),
          // Row 2: Stone No | Cut Polish Sym | Certificate
          Row(
            children: [
              cell(stoneNo.ifEmpty('-'), light, Alignment.centerLeft, 3),
              cell(cutPolSym, bold, Alignment.center, 3),
              cell(cert.ifEmpty('-'), light, Alignment.centerRight, 4),
            ],
          ),
          const SizedBox(height: 8),
          // Row 3: Discount | Total | $/CTS
          Row(
            children: [
              cell(discount.toStringAsFixed(2), light, Alignment.centerLeft, 3),
              cell('Total : \$${total.toStringAsFixed(2)}', bold,
                  Alignment.center, 4),
              cell('\$/CTS : \$${rate.toStringAsFixed(2)}', bold,
                  Alignment.centerRight, 4),
            ],
          ),
        ],
      ),
    );
  }

  // Non-API (dummy) stone card
  Widget _buildStoneCard() {
    return _stoneTile(
      shape: 'Round',
      cts: 1.00,
      color: 'D',
      clarity: 'VVS1',
      stoneNo: 'D1001',
      cutPolSym: 'EX EX EX',
      cert: '2141234567',
      discount: 0,
      total: _subTotal.toDouble(),
      rate: _subTotal.toDouble(),
    );
  }

  // ---------- Header ----------

  Widget _buildHeaderCard({
    String? statusText,
    String? amountText,
    List<Widget> summaryRows = const [],
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon, color: _color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_typeLabel • ${item.code}',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.date,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusText ?? _statusLabel,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10,
                    color: _color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.secondary),
          const SizedBox(height: 6),
          ...summaryRows,
          Divider(height: 18, color: AppColors.secondary),
          _row('Total Amount', amountText ?? item.amount, highlight: true),
        ],
      ),
    );
  }

  // ---------- Common widgets ----------

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.85)),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDark.withValues(alpha: 0.045),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: _color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColors.secondary),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: highlight
                  ? FontFamily.montserratBold
                  : FontFamily.montserratMedium,
              fontSize: highlight ? 14 : 12,
              color:
              highlight ? AppColors.textPrimary : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerRight,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: highlight ? 16 : 12,
                  color: highlight ? _color : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

extension _StringFallback on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : trim();
}