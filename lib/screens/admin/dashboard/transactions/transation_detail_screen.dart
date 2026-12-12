import 'package:diamax_flutter/models/admin_transaction_memo_model.dart';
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


  const TransactionDetailScreen({
    super.key,
    required this.item,
    this.memoSummary,
    this.holdSummary,
  });

  @override
  State<TransactionDetailScreen> createState() =>
      _TransactionDetailScreenState();
}

class _TransactionDetailScreenState extends State<TransactionDetailScreen> {
  TransactionItem get item => widget.item;
  AdminMemoSummary? get memoSummary => widget.memoSummary;
  AdminHoldSummary? get holdSummary => widget.holdSummary;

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
    final isApi = isMemoApi || isHoldApi;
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

    String statusText = _statusLabel;
    String amountText = item.amount;
    if (isMemoApi) {
      statusText = firstStone?.status.isNotEmpty == true
          ? firstStone!.status
          : (memoSummary!.status.isNotEmpty ? memoSummary!.status : _statusLabel);
      amountText = '\$${totalFinalAmt.toStringAsFixed(2)}';
    } else if (isHoldApi) {
      statusText = firstHold?.status.isNotEmpty == true
          ? firstHold!.status
          : (holdSummary!.status.isNotEmpty ? holdSummary!.status : _statusLabel);
      amountText = '\$${holdFinalAmt.toStringAsFixed(2)}';
    }

    final bool isLoading = (isMemoApi && provider!.isMemoDetailLoading) ||
        (isHoldApi && provider!.isHoldDetailLoading);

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
                  statusText: firstStone?.status.isNotEmpty == true
                      ? firstStone!.status
                      : (memoSummary?.status.isNotEmpty == true
                          ? memoSummary!.status
                          : _statusLabel),
                  amountText: isMemoApi
                      ? '\$${totalFinalAmt.toStringAsFixed(2)}'
                      : item.amount,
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
                      : [
                          _row('Party Name', item.party),
                          // _row('Contact No.', '+91 90000 00000'),
                          // _row('Email', 'accounts@example.com'),
                          // _row('GSTIN', 'SAMPLE-GSTIN'),
                        ],
                ),
                // const SizedBox(height: 14),
                // _buildShippingCard(),
                const SizedBox(height: 14),
                if (isMemoApi)
                  _buildMemoStonesSection(provider!)
                else if (isHoldApi)
                  _buildHoldStonesSection(provider!)
                else
                  _buildStoneCard(),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.receipt_long_outlined,
                  title: 'Payment Summary',
                  children: isMemoApi
                      ? [
                    _row('Total Pcs', '$totalPcs'),
                    _row('Total Carat',
                        '${totalCts.toStringAsFixed(3)} ct'),
                    if (stones.isNotEmpty)
                      _row('Memo Amount',
                          '\$${totalMemoAmt.toStringAsFixed(2)}'),
                    Divider(height: 18, color: AppColors.secondary),
                    _row('Final Amount',
                        '\$${totalFinalAmt.toStringAsFixed(2)}',
                        highlight: true),
                  ]
                      : isHoldApi
                      ? [
                    _row('Total Pcs', '$holdPcs'),
                    _row('Total Carat',
                        '${holdCts.toStringAsFixed(3)} ct'),
                    if (holdStones.isNotEmpty)
                      _row('Hold Amount',
                          '\$${holdTotalAmt.toStringAsFixed(2)}'),
                    Divider(height: 18, color: AppColors.secondary),
                    _row('Final Amount',
                        '\$${holdFinalAmt.toStringAsFixed(2)}',
                        highlight: true),
                  ]
                      : [
                    _row('Sub Total', _money(_subTotal)),
                    _row('Discount', _money(0)),
                    _row('GST (1.5%)', _money(_gst)),
                    Divider(height: 18, color: AppColors.secondary),
                    _row('Total Amount', _money(_total),
                        highlight: true),
                  ],
                ),
              ],
            ),
          ),
          if (isLoading) const FullScreenLoader(message: 'Loading details...'),

        ],
      ),
    );
  }

  Widget _buildMemoStonesSection(AdminTransactionProvider provider) {
    if (provider.isMemoDetailLoading) {
      return const SizedBox.shrink();
    }

    if (provider.memoDetailError != null) {
      return _section(
        icon: Icons.diamond_outlined,
        title: 'Stone Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              provider.memoDetailError!,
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

    final stones = provider.memoDetailStones;
    if (stones.isEmpty) {
      return _section(
        icon: Icons.diamond_outlined,
        title: 'Stone Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No stone details found',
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

    return Column(
      children: List.generate(stones.length, (index) {
        final s = stones[index];
        final cutPolSym = [
          s.cutName.ifEmpty('-'),
          s.polishName.ifEmpty('-'),
          s.symmName.ifEmpty('-'),
        ].join(' / ');
        final labCert = [
          if (s.labName.isNotEmpty) s.labName,
          if (s.labReportNo.isNotEmpty) s.labReportNo,
        ].join(' • ');

        return Padding(
          padding: EdgeInsets.only(bottom: index == stones.length - 1 ? 0 : 12),
          child: _section(
            icon: Icons.diamond_outlined,
            title: stones.length > 1
                ? 'Stone Details #${index + 1}'
                : 'Stone Details',
            children: [
              _row('Stone No.', s.stoneNo.ifEmpty('-')),
              _row('Certificate', labCert.ifEmpty('-')),
              _row('Shape', s.shapeName.ifEmpty('-')),
              _row('Location', s.locationId.ifEmpty('-')),
              _row('Pcs / Carat', '${s.pcs} / ${s.cts.toStringAsFixed(3)} ct'),
              _row(
                'Color / Clarity',
                '${s.colorName.ifEmpty('-')} / ${s.clarityName.ifEmpty('-')}',
              ),
              _row('Cut / Polish / Sym', cutPolSym),
              _row('Rate', '\$${s.memoRate.toStringAsFixed(2)}'),
              _row('Discount', '${s.memoDiscount.toStringAsFixed(2)}%'),
              _row('Memo Amt', '\$${s.memoAmt.toStringAsFixed(2)}'),
              _row('Final Amt', '\$${s.finalAmt.toStringAsFixed(2)}'),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHoldStonesSection(AdminTransactionProvider provider) {
    if (provider.isHoldDetailLoading) return const SizedBox.shrink();

    Widget message(String text) => _section(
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

    if (provider.holdDetailError != null) {
      return message(provider.holdDetailError!);
    }

    final stones = provider.holdDetailStones;
    if (stones.isEmpty) return message('No stone details found');

    return Column(
      children: List.generate(stones.length, (index) {
        final s = stones[index];
        final cutPolSym = [
          s.cutName.ifEmpty('-'),
          s.polishName.ifEmpty('-'),
          s.symmName.ifEmpty('-'),
        ].join(' / ');
        final labCert = [
          if (s.labName.isNotEmpty) s.labName,
          if (s.labReportNo.isNotEmpty) s.labReportNo,
        ].join(' • ');
        final flr = [
          s.flrIntensName.ifEmpty('-'),
          s.flrColorName.ifEmpty('-'),
        ].join(' / ');

        return Padding(
          padding: EdgeInsets.only(bottom: index == stones.length - 1 ? 0 : 12),
          child: _section(
            icon: Icons.diamond_outlined,
            title: stones.length > 1
                ? 'Stone Details #${index + 1}'
                : 'Stone Details',
            children: [
              _row('Stone No.', s.stoneNo.ifEmpty('-')),
              _row('Certificate', labCert.ifEmpty('-')),
              _row('Shape', s.shapeName.ifEmpty('-')),
              _row('Location', s.locationId.ifEmpty('-')),
              _row('Pcs / Carat', '${s.pcs} / ${s.cts.toStringAsFixed(3)} ct'),
              _row('Color / Clarity',
                  '${s.colorName.ifEmpty('-')} / ${s.clarityName.ifEmpty('-')}'),
              _row('Cut / Polish / Sym', cutPolSym),
              _row('Fluorescence', flr),
              if (s.measurement.isNotEmpty) _row('Measurement', s.measurement),
              _row('Live Rap', '\$${s.liveRap.toStringAsFixed(2)}'),
              _row('Rap Amount', '\$${s.liveRapAmount.toStringAsFixed(2)}'),
              _row('Rate', '\$${s.holdRate.toStringAsFixed(2)}'),
              _row('Discount', '${s.holdDiscount.toStringAsFixed(2)}%'),
              _row('Hold Amt', '\$${s.holdAmt.toStringAsFixed(2)}'),
              _row('Final Amt', '\$${s.finalAmt.toStringAsFixed(2)}'),
            ],
          ),
        );
      }),
    );
  }

  // ---------- Header ----------

  Widget _buildHeaderCard({String? statusText, String? amountText}) {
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
          const SizedBox(height: 10),
          _row('Total Amount', amountText ?? item.amount, highlight: true),
        ],
      ),
    );
  }

  // ---------- Shipping Address ----------

  Widget _buildShippingCard() {
    return _section(
      icon: Icons.local_shipping_outlined,
      title: 'Shipping Address',
      children: [
        Text(
          item.party,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '101, Diamond Plaza, Sample Road,\n'
              'Surat, Gujarat - 395000, India',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.call_outlined, size: 16, color: _color),
            const SizedBox(width: 6),
            Text(
              '+91 90000 00000',
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- Stone Details ----------

  Widget _buildStoneCard() {
    return _section(
      icon: Icons.diamond_outlined,
      title: 'Stone Details',
      children: [
        _row('Stone ID', 'D1001'),
        _row('Certificate No.', '2141234567'),
        _row('Shape', 'Round'),
        _row('Carat', '1.00 ct'),
        _row('Color / Clarity', 'D / VVS1'),
        _row('Cut / Polish / Sym', 'EX / EX / EX'),
        _row('Amount', _money(_subTotal)),
      ],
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
              color: highlight
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
        ],
      ),
    );
  }
}

extension _StringFallback on String {
  String ifEmpty(String fallback) => trim().isEmpty ? fallback : trim();
}