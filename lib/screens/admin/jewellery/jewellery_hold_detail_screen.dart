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
                _buildDetailItemsSection(provider),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.scale_outlined,
                  title: 'Weight Summary',
                  children: [
                    _row('Total Pcs', '${hold.totalPcs}'),
                    _row(
                      'Metal Weight',
                      '${hold.metalWeight.toStringAsFixed(3)} g',
                    ),
                    _row(
                      'Other Metal Weight',
                      '${hold.otherMetalWeight.toStringAsFixed(3)} g',
                    ),
                    _row(
                      'Stone Weight',
                      '${hold.stoneWeight.toStringAsFixed(3)} ct',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _section(
                  icon: Icons.receipt_long_outlined,
                  title: 'Amount Summary',
                  children: [
                    _row('Metal Amount', _money(hold.totalMetalAmt)),
                    _row('Other Metal Amt', _money(hold.totalOtherMetalAmt)),
                    Divider(height: 18, color: AppColors.secondary),
                    _row(
                      'Total Amount',
                      _money(hold.totalAmt),
                      highlight: true,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (provider.isHoldDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  Widget _buildDetailItemsSection(JewelleryTransactionProvider provider) {
    if (provider.isHoldDetailLoading) {
      return const SizedBox.shrink();
    }

    if (provider.holdDetailError != null) {
      return _section(
        icon: Icons.hourglass_bottom_rounded,
        title: 'Jewellery Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              provider.holdDetailError!,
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

    final items = provider.holdDetailList;
    if (items.isEmpty) {
      return _section(
        icon: Icons.hourglass_bottom_rounded,
        title: 'Jewellery Details',
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(
              'No hold details found',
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
        final labCert = [
          if (item.lab.trim().isNotEmpty) item.lab.trim(),
          if (item.labReportNo.trim().isNotEmpty) item.labReportNo.trim(),
        ].join(' • ');
        final diamondInfo = [
          if (item.shape.trim().isNotEmpty) item.shape.trim(),
          if (item.color.trim().isNotEmpty) item.color.trim(),
          if (item.clarity.trim().isNotEmpty) item.clarity.trim(),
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
              if (labCert.isNotEmpty) _row('Certificate', labCert),
              _row('Location', _dash(item.location)),
              _row('Metal', _dash(item.metal)),
              if (item.otherMetal.trim().isNotEmpty)
                _row('Other Metal', _dash(item.otherMetal)),
              _row('Size', _dash(item.jewellerySize)),
              _row(
                'Metal Weight',
                '${item.metalWeight.toStringAsFixed(3)} g',
              ),
              _row(
                'Stone Pcs / Weight',
                '${item.stonePcs} / ${item.stoneWeight.toStringAsFixed(3)} ct',
              ),
              if (diamondInfo.isNotEmpty) _row('Diamond', diamondInfo),
              _row('Hold Amt', _money(item.holdAmt)),
              _row('Final Cost', _money(item.finalCost), highlight: true),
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
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      hold.holdDate,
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
          const SizedBox(height: 10),
          _row('Total Amount', _money(hold.totalAmt), highlight: true),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.85)),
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
