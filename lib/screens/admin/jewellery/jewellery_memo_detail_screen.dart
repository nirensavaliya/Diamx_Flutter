import 'package:diamax_flutter/models/jewellery_memo_model.dart';
import 'package:diamax_flutter/providers/jewellery_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/CommonScaffold.dart';

class JewelleryMemoDetailScreen extends StatefulWidget {
  final AdminJewelleryMemoSummary memo;

  const JewelleryMemoDetailScreen({super.key, required this.memo});

  @override
  State<JewelleryMemoDetailScreen> createState() =>
      _JewelleryMemoDetailScreenState();
}

class _JewelleryMemoDetailScreenState extends State<JewelleryMemoDetailScreen> {
  AdminJewelleryMemoSummary get memo => widget.memo;

  Color get _color => AppColors.primaryLight;

  String _dash(String v) => v.trim().isEmpty ? '-' : v.trim();
  String _money(double v) => '\$${v.toStringAsFixed(2)}';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JewelleryTransactionProvider>().loadMemoDetail(
            memoId: widget.memo.memoId,
            memoNo: widget.memo.memoNo,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JewelleryTransactionProvider>();
    final statusColor = jewelleryStatusColor(memo.status);

    return CommonScaffold(
      title: 'Memo Details',
      showBack: true,
      onBackTap: () => Navigator.pop(context),
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
              children: [
                _buildHeaderCard(statusColor),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.person_outline_rounded,
                  title: 'Party Details',
                  children: [
                    _row('Party Name', _dash(memo.partyName)),
                    _row('Memo No.', _dash(memo.memoNo)),
                    _row('Memo Date', _dash(memo.memoDate)),
                    _row('Status', _dash(memo.status)),
                  ],
                ),
                const SizedBox(height: 14),
                _buildDetailItemsSection(provider),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.scale_outlined,
                  title: 'Weight Summary',
                  children: [
                    _row('Total Qty', '${memo.totalQty}'),
                    _row(
                      'Metal Weight',
                      '${memo.totalMetalWeight.toStringAsFixed(3)} g',
                    ),
                    _row(
                      'Extra Metal Weight',
                      '${memo.totalExtraMetalWeight.toStringAsFixed(3)} g',
                    ),
                    _row(
                      'Stone Weight',
                      '${memo.totalStoneWeight.toStringAsFixed(3)} ct',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.receipt_long_outlined,
                  title: 'Payment Summary',
                  children: [
                    _row('Total Amount', _money(memo.totalAmt)),
                    _row('Gross Amount', _money(memo.grossAmt)),
                    Divider(height: 18, color: AppColors.secondary),
                    _row('Net Amount', _money(memo.netAmt), highlight: true),
                  ],
                ),
              ],
            ),
          ),
          if (provider.isMemoDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  Widget _buildDetailItemsSection(JewelleryTransactionProvider provider) {
    if (provider.isMemoDetailLoading) {
      return const SizedBox.shrink();
    }

    if (provider.memoDetailError != null) {
      return _section(
        icon: Icons.auto_awesome_outlined,
        title: 'Jewellery Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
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

    final items = provider.memoDetailList;
    if (items.isEmpty) {
      return _section(
        icon: Icons.auto_awesome_outlined,
        title: 'Jewellery Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No jewellery details found',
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
      children: List.generate(items.length, (index) {
        final item = items[index];
        final typeSubType = [
          if (item.type.trim().isNotEmpty) item.type.trim(),
          if (item.subType.trim().isNotEmpty) item.subType.trim(),
        ].join(' / ');

        return Padding(
          padding: EdgeInsets.only(bottom: index == items.length - 1 ? 0 : 12),
          child: _section(
            icon: Icons.auto_awesome_outlined,
            title: items.length > 1
                ? 'Jewellery Item #${index + 1}'
                : 'Jewellery Details',
            children: [
              _row('Jewellery No.', _dash(item.jewelleryNo)),
              _row('Jewellery Name', _dash(item.jewelleryName)),
              _row('Type / Sub Type', _dash(typeSubType)),
              _row('Metal', _dash(item.metal)),
              _row('Size', _dash(item.jewellerySize)),
              _row(
                'Metal Weight',
                '${item.metalWeight.toStringAsFixed(3)} g',
              ),
              _row(
                'Stone Pcs / Weight',
                '${item.stonePcs} / ${item.stoneWeight.toStringAsFixed(3)} ct',
              ),
              _row('Memo Amt', _money(item.memoAmt)),
              _row('Final Amt', _money(item.finalAmt), highlight: true),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildHeaderCard(Color statusColor) {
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
                child: Icon(Icons.auto_awesome_rounded, color: _color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Memo • ${memo.memoNo}',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      memo.memoDate,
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
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  memo.status,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.secondary),
          const SizedBox(height: 10),
          _row('Net Amount', _money(memo.netAmt), highlight: true),
        ],
      ),
    );
  }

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