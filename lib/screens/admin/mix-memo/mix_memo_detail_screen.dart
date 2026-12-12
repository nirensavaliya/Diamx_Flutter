import 'package:diamax_flutter/models/jewellery_memo_model.dart'; // jewelleryStatusColor
import 'package:diamax_flutter/models/mix_memo_model.dart';
import 'package:diamax_flutter/providers/mix_transaction_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/widgets/app_loader.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../widgets/mix_packet_card.dart';
import '../dashboard/CommonScaffold.dart';

class MixMemoDetailScreen extends StatefulWidget {
  const MixMemoDetailScreen({super.key, required this.memo});

  final AdminMixMemoSummary memo;

  @override
  State<MixMemoDetailScreen> createState() => _MixMemoDetailScreenState();
}

class _MixMemoDetailScreenState extends State<MixMemoDetailScreen> {
  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<MixTransactionProvider>().loadMemoDetail(
        memoId: widget.memo.memoId,
        memoNo: widget.memo.memoNo,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MixTransactionProvider>();

    return CommonScaffold(
      title: 'Memo ${widget.memo.memoNo}',
      showBack: true,
      onBackTap: () => Navigator.pop(context),
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
                  child: _buildHeader(),
                ),
                Expanded(child: _buildBody(provider)),
              ],
            ),
          ),
          if (provider.isMemoDetailLoading)
            const FullScreenLoader(message: 'Loading details...'),
        ],
      ),
    );
  }

  // ---------- Header ----------
  Widget _buildHeader() {
    final m = widget.memo;
    final statusColor = jewelleryStatusColor(m.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  m.partyName.trim().isNotEmpty ? m.partyName : '-',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 13,
                    color: _textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  m.status,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 9,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${m.memoNo} • ${m.memoDate}',
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 10,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _headerStat('Stones', '${m.totalStone}'),
              _headerStat('Carat', m.totalCarat.toStringAsFixed(2)),
              _headerStat('Total', '\$${m.netAmt.toStringAsFixed(2)}',
                  highlight: true),
            ],
          ),
        ],
      ),
    );
  }

  Widget _headerStat(String label, String value, {bool highlight = false}) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 10,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontFamily: highlight
                  ? FontFamily.montserratExtraBold
                  : FontFamily.montserratBold,
              fontSize: highlight ? 15 : 13,
              color: highlight ? AppColors.primary : _textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ---------- Body ----------
  Widget _buildBody(MixTransactionProvider provider) {
    if (provider.isMemoDetailLoading) return const SizedBox.shrink();

    if (provider.memoDetailError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Text(
            provider.memoDetailError!,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
            ),
          ),
        ),
      );
    }

    final list = provider.memoDetailList;
    if (list.isEmpty) {
      return Center(
        child: Text(
          'No packets found',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: _textSecondary,
            fontSize: 12,
          ),
        ),
      );
    }

    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () => context.read<MixTransactionProvider>().loadMemoDetail(
        memoId: widget.memo.memoId,
        memoNo: widget.memo.memoNo,
      ),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(
          parent: ClampingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 40),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (_, i) => MixPacketCard.fromMemo(list[i]),
      ),
    );
  }

}

class _FullImageView extends StatelessWidget {
  const _FullImageView({required this.url, required this.title});

  final String url;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(title, style: const TextStyle(fontSize: 14)),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1,
          maxScale: 5,
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Icon(
              Icons.broken_image_outlined,
              color: Colors.white54,
              size: 48,
            ),
          ),
        ),
      ),
    );
  }
}