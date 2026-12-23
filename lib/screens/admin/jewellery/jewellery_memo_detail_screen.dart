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
  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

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
                _buildJewelleryAndWeightSection(provider),
                const SizedBox(height: 14),
                // _section(
                //   icon: Icons.receipt_long_outlined,
                //   title: 'Payment Summary',
                //   children: [
                //     _row('Net Amount', _money(memo.netAmt), highlight: true),
                //   ],
                // ),
              ],
            ),
          ),
          if (provider.isMemoDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  Widget _buildJewelleryAndWeightSection(
    JewelleryTransactionProvider provider,
  ) {
    if (provider.isMemoDetailLoading) {
      return const SizedBox.shrink();
    }

    if (provider.memoDetailError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Text(
          provider.memoDetailError!,
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            color: _textSecondary,
          ),
        ),
      );
    }

    final items = provider.memoDetailList;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _weightSummaryStrip(),
          const SizedBox(height: 12),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'No jewellery details found',
                style: TextStyle(
                  fontFamily: FontFamily.montserratMedium,
                  fontSize: 12,
                  color: _textSecondary,
                ),
              ),
            )
          else
            ...List.generate(items.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == items.length - 1 ? 0 : 10,
                ),
                child: _buildJewelleryItemCard(items[index]),
              );
            }),
        ],
      ),
    );
  }

  Widget _weightSummaryStrip() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        children: [
          _weightValue('${memo.totalQty}'),
          _weightValue('${memo.totalMetalWeight.toStringAsFixed(2)} g'),
          _weightValue('${memo.totalExtraMetalWeight.toStringAsFixed(2)} g'),
          _weightValue(
            '${memo.totalStoneWeight.toStringAsFixed(2)} ct',
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _weightValue(String value, {bool isLast = false}) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.only(right: isLast ? 0 : 6),
        child: Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            fontSize: 11,
            color: _textPrimary,
          ),
        ),
      ),
    );
  }

  /// Screenshot-style compact 3-column jewellery + weight card.
  Widget _buildJewelleryItemCard(AdminJewelleryMemoDetailItem item) {
    final typeSubType = [
      if (item.type.trim().isNotEmpty) item.type.trim(),
      if (item.subType.trim().isNotEmpty) item.subType.trim(),
    ].join(' / ');
    final title = item.jewelleryName.trim().isNotEmpty
        ? item.jewelleryName.trim()
        : (typeSubType.isNotEmpty ? typeSubType : 'Jewellery');
    final cert = item.labReportNo.trim().isNotEmpty
        ? item.labReportNo.trim()
        : (item.lab.trim().isNotEmpty ? item.lab.trim() : '-');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Left
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 13,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _dash(item.jewelleryNo),
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        fontSize: 11,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${item.metalWeight.toStringAsFixed(2)} g',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        fontSize: 11,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // Middle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${item.stoneWeight.toStringAsFixed(3)} Cts',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 13,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _dash(
                        [
                          if (item.metal.trim().isNotEmpty) item.metal.trim(),
                          if (item.jewellerySize.trim().isNotEmpty)
                            item.jewellerySize.trim(),
                        ].join(' • '),
                      ),
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        fontSize: 11,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _money(item.finalAmt),
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 12,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
              // Right
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.stonePcs} Pcs',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 13,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      cert,
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        fontSize: 10,
                        color: _textSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _money(item.memoAmt),
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 12,
                        color: _textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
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
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      memo.memoDate,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        fontSize: 12,
                        color: _textSecondary,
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
          const SizedBox(height: 8),
          _row('Gross Amount', _money(memo.grossAmt)),
          _row('Net Amount', _money(memo.netAmt), highlight: true),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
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
                  color: _textPrimary,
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
              color: highlight ? _textPrimary : _textSecondary,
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
                color: highlight ? _color : _textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
