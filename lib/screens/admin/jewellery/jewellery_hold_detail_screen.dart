import 'package:diamax_flutter/models/jewellery_memo_model.dart';
import 'package:diamax_flutter/providers/jewellery_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../dashboard/CommonScaffold.dart';

class JewelleryHoldDetailScreen extends StatefulWidget {
  final AdminJewelleryHoldSummary hold;

  const JewelleryHoldDetailScreen({super.key, required this.hold});

  @override
  State<JewelleryHoldDetailScreen> createState() =>
      _JewelleryHoldDetailScreenState();
}

class _JewelleryHoldDetailScreenState extends State<JewelleryHoldDetailScreen> {
  AdminJewelleryHoldSummary get hold => widget.hold;

  Color get _color => AppColors.accentDark;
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
      context.read<JewelleryTransactionProvider>().loadHoldDetail(
            holdId: widget.hold.holdId,
          );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JewelleryTransactionProvider>();
    final statusColor = jewelleryStatusColor(hold.status);

    return CommonScaffold(
      title: 'Hold Details',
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
                    _row('Party Name', _dash(hold.partyName)),
                    _row('Hold No.', _dash(hold.holdTransactionNo)),
                    _row('Hold Date', _dash(hold.holdDate)),
                    _row('Status', _dash(hold.status)),
                  ],
                ),
                const SizedBox(height: 14),
                _buildJewelleryAndWeightSection(provider),
                const SizedBox(height: 14),
              ],
            ),
          ),
          if (provider.isHoldDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  Widget _buildJewelleryAndWeightSection(
    JewelleryTransactionProvider provider,
  ) {
    if (provider.isHoldDetailLoading) {
      return const SizedBox.shrink();
    }

    if (provider.holdDetailError != null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(),
        child: Text(
          provider.holdDetailError!,
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            color: _textSecondary,
          ),
        ),
      );
    }

    final items = provider.holdDetailList;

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
                'No hold details found',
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
          _weightValue('${hold.totalPcs}'),
          _weightValue('${hold.metalWeight.toStringAsFixed(2)} g'),
          _weightValue('${hold.otherMetalWeight.toStringAsFixed(2)} g'),
          _weightValue(
            '${hold.stoneWeight.toStringAsFixed(2)} ct',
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
  Widget _buildJewelleryItemCard(AdminJewelleryHoldDetailItem item) {
    final typeSubType = [
      if (item.type.trim().isNotEmpty) item.type.trim(),
      if (item.subType.trim().isNotEmpty) item.subType.trim(),
    ].join(' / ');
    final title = item.jewelleryName.trim().isNotEmpty
        ? item.jewelleryName.trim()
        : (item.shape.trim().isNotEmpty
            ? item.shape.trim()
            : (typeSubType.isNotEmpty ? typeSubType : 'Jewellery'));
    final grades = [
      if (item.color.trim().isNotEmpty) item.color.trim(),
      if (item.clarity.trim().isNotEmpty) item.clarity.trim(),
    ].join('  ');
    final cert = item.labReportNo.trim().isNotEmpty
        ? item.labReportNo.trim()
        : (item.lab.trim().isNotEmpty ? item.lab.trim() : '-');
    final metalLine = [
      if (item.metal.trim().isNotEmpty) item.metal.trim(),
      if (item.jewellerySize.trim().isNotEmpty) item.jewellerySize.trim(),
    ].join(' • ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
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
                  _dash(metalLine.isNotEmpty ? metalLine : grades),
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 11,
                    color: _textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _money(item.totalAmt),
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
                  grades.isNotEmpty ? grades : '${item.stonePcs} Pcs',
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
                  _money(item.holdAmt),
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
                child: Icon(
                  Icons.hourglass_bottom_rounded,
                  color: _color,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hold • #${hold.holdTransactionNo}',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 15,
                        color: _textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hold.holdDate,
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
                  hold.status,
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
          _row('Metal Amount', _money(hold.totalMetalAmt)),
          _row('Other Metal Amt', _money(hold.totalOtherMetalAmt)),
          _row('Amount', _money(hold.totalAmt), highlight: true),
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
