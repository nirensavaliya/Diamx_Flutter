import 'package:diamax_flutter/models/mix_memo_model.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/mix_sale_invoice_model.dart';

class MixPacketCard extends StatelessWidget {
  const MixPacketCard({
    super.key,
    required this.packetName,
    required this.pcs,
    required this.cts,
    required this.rate,
    required this.amount,
    required this.finalAmt,
    required this.attributes,
    this.image = '',
    this.video = '',
  });

  factory MixPacketCard.fromMemo(AdminMixMemoDetailItem i) => MixPacketCard(
    packetName: i.packetName,
    pcs: i.pcs,
    cts: i.cts,
    rate: i.rate,
    amount: i.amount,
    finalAmt: i.finalAmt,
    image: i.image,
    video: i.video,
    attributes: [
      MapEntry('Shape', i.shape),
      MapEntry('Size', i.size),
      MapEntry('Color', i.color),
      MapEntry('Clarity', i.clarity),
      MapEntry('Shade', i.shade),
      MapEntry('Cut', i.cut),
      MapEntry('Category', i.category),
      MapEntry('D. Type', i.diamondType),
      MapEntry('G. Type', i.growthType),
      MapEntry('Location', i.location),
    ],
  );

  factory MixPacketCard.fromSale(AdminMixSaleDetailItem i) => MixPacketCard(
    packetName: i.packetName,
    pcs: i.pcs,
    cts: i.cts,
    rate: i.rate,
    amount: i.amount,
    finalAmt: i.finalAmt,
    image: i.image,
    video: i.video,
    attributes: [
      MapEntry('Shape', i.shape),
      MapEntry('Size', i.size),
      MapEntry('Color', i.color),
      MapEntry('Clarity', i.clarity),
      MapEntry('Shade', i.shade),
      MapEntry('Cut', i.cut),
      MapEntry('Category', i.category),
      MapEntry('D. Type', i.diamondType),
      MapEntry('G. Type', i.growthType),
      MapEntry('Location', i.location),
    ],
  );

  final String packetName;
  final int pcs;
  final double cts;
  final double rate;
  final double amount;
  final double finalAmt;
  final String image;
  final String video;
  final List<MapEntry<String, String>> attributes;

  bool get _hasImage => image.trim().isNotEmpty;
  bool get _hasVideo => video.trim().isNotEmpty;

  Color get _textPrimary => AppColors.textPrimary;
  Color get _textSecondary => AppColors.textSecondary;
  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  @override
  Widget build(BuildContext context) {
    final chips = attributes
        .where((e) =>
            e.key == 'D. Type' ||
            e.key == 'G. Type' ||
            e.value.trim().isNotEmpty)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Media: sirf tab dikhega jab image / video aaye
          if (_hasImage)
            _imageSection(context)
          else if (_hasVideo)
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
              child: _videoButton(context),
            ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.diamond_outlined,
                          size: 18, color: AppColors.primary),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        packetName.isNotEmpty ? packetName : '-',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 12,
                          color: _textPrimary,
                        ),
                      ),
                    ),
                    Text(
                      '\$${finalAmt.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratExtraBold,
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                if (chips.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: chips.map((e) => _chip(e.key, e.value)).toList(),
                  ),
                ],
                const SizedBox(height: 12),
                Divider(height: 1, color: _borderColor.withValues(alpha: 0.5)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _stat('Pcs', '$pcs'),
                    _stat('Cts', cts.toStringAsFixed(2)),
                    _stat('Rate', '\$${rate.toStringAsFixed(2)}'),
                    _stat('Amount', '\$${amount.toStringAsFixed(2)}'),
                  ],
                ),
                if (_hasImage && _hasVideo) ...[
                  const SizedBox(height: 12),
                  _videoButton(context),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imageSection(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => _FullImageView(url: image, title: packetName),
        ),
      ),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              image,
              fit: BoxFit.cover,
              loadingBuilder: (_, child, progress) => progress == null
                  ? child
                  : Container(
                color: AppColors.primary.withValues(alpha: 0.05),
                child: const Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              errorBuilder: (_, _, _) => Container(
                color: AppColors.primary.withValues(alpha: 0.05),
                child: Icon(Icons.broken_image_outlined,
                    color: _textSecondary, size: 32),
              ),
            ),
            if (_hasVideo)
              Positioned(
                right: 10,
                bottom: 10,
                child: GestureDetector(
                  onTap: () => _openVideo(context),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: const BoxDecoration(
                      color: Colors.black54,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 24),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _videoButton(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: () => _openVideo(context),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.play_circle_outline_rounded,
                size: 18, color: AppColors.primary),
            const SizedBox(width: 6),
            Text(
              'Watch video',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 11,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openVideo(BuildContext context) async {
    final uri = Uri.tryParse(video.trim());
    final ok = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to open video')),
      );
    }
  }

  Widget _chip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.secondary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: '$label: ',
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                fontSize: 9,
                color: _textSecondary,
              ),
            ),
            TextSpan(
              text: value,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 10,
                color: _textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 9,
              color: _textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 11,
              color: _textPrimary,
            ),
          ),
        ],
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