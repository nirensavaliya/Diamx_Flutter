import 'package:diamax_flutter/screens/admin/dashboard/CommonScaffold.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../models/jewellery_stock_model.dart';
import '../../../../providers/jewellery_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';
import '../../../../widgets/app_loader.dart';
import '../../../../widgets/app_pdf_preview_dialog.dart';
import '../stone_detail_screen.dart';

class JewelleryStockDetailScreen extends StatefulWidget {
  final int stockId;
  final JewelleryStockItem item;

  const JewelleryStockDetailScreen({
    super.key,
    required this.stockId,
    required this.item,
  });

  @override
  State<JewelleryStockDetailScreen> createState() =>
      _JewelleryStockDetailScreenState();
}

class _JewelleryStockDetailScreenState extends State<JewelleryStockDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<JewelleryStockProvider>().loadJewelleryDetail(widget.stockId);
    });
  }

  String _money(double v) => v > 0 ? '\$${v.toStringAsFixed(2)}' : '';
  String _g(double v) => v > 0 ? '${v.toStringAsFixed(2)} g' : '';
  String _ct(double v) => v > 0 ? '${v.toStringAsFixed(2)} ct' : '';
  String _text(String v) => v.trim();

  String _mediaUrl(dynamic item) {
    if (item is String) return item.trim();
    return '';
  }

  String _descriptionText(dynamic item) {
    if (item is String) return item.trim();
    return '';
  }

  VoidCallback? _certificateTap(String url) {
    if (url.trim().isEmpty) return null;
    return () => _openUrl(url, title: 'Certificate');
  }

  Future<void> _openUrl(String url, {required String title}) async {
    final trimmed = url.trim();
    if (trimmed.isEmpty) return;

    if (trimmed.toLowerCase().contains('.pdf')) {
      await showDialog<void>(
        context: context,
        builder: (_) => AppPdfPreviewDialog(
          networkUrl: trimmed,
          fileName: 'certificate.pdf',
          title: title,
        ),
      );
      return;
    }

    final uri = Uri.tryParse(trimmed);
    final opened = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Unable to open $title')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<JewelleryStockProvider>();
    final detail = provider.jewelleryDetail?.jewelleryDetail.stockId ==
            widget.stockId
        ? provider.jewelleryDetail
        : null;
    final jewellery = detail?.jewelleryDetail;
    final title = jewellery?.jewelleryNo.trim().isNotEmpty == true
        ? jewellery!.jewelleryNo
        : 'Jewellery Detail';

    return CommonScaffold(
      title: title,
      showBack: true,
      actions: [
        AppBarAction(
          icon: Icons.share_rounded,
          onTap: (){},
        ),
      ],
      bottomNavigationBar: buildBottomActions(),
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: jewellery == null
                ? Center(
                    child: provider.jewelleryDetailError == null
                        ? const SizedBox.shrink()
                        : Padding(
                            padding: const EdgeInsets.all(24),
                            child: Text(
                              provider.jewelleryDetailError!,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: FontFamily.montserratMedium,
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 30),
                    children: [
                      _mediaCard(detail!),
                      const SizedBox(height: 10),
                      _titleCard(jewellery),
                      _linkActions(),
                      const SizedBox(height: 16),
                      Text(
                        'Jewellery Details',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          color: AppColors.textPrimary,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _JewelleryDetailCard(jewellery: jewellery),
                      _section(
                        'Metal',
                        Icons.circle_outlined,
                        [
                          _Row('Metal', _text(jewellery.metalPurityColor)),
                          _Row('Purity', _text(jewellery.metalPurity)),
                          _Row('Color', _text(jewellery.metalColor)),
                          _Row('Metal Weight', _g(jewellery.totalMetalWeight)),
                          _Row(
                            'Extra Metal Weight',
                            _g(jewellery.totalExtraMetalWeight),
                          ),
                          _Row('Gross Weight', _g(jewellery.grossWeight)),
                          _Row(
                            'Stone Weight',
                            _ct(jewellery.totalStoneWeight),
                          ),
                        ],
                      ),
                      _section(
                        'Price',
                        Icons.payments_outlined,
                        [
                          _Row('Cost Rate', _money(jewellery.costRate)),
                          _Row('Sale Rate', _money(jewellery.saleRate)),
                          _Row('Setting Rate', _money(jewellery.settingRate)),
                          _Row('Price Rate', _money(jewellery.priceRate)),
                          _Row('Price2 Rate', _money(jewellery.price2Rate)),
                          _Row('Price3 Rate', _money(jewellery.price3Rate)),
                        ],
                        highlightLast: true,
                      ),
                      if (detail.diamondDetail.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Text(
                              'Diamond Details',
                              style: TextStyle(
                                fontFamily: FontFamily.montserratBold,
                                color: AppColors.textPrimary,
                                fontSize: 16,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.09),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color:
                                      AppColors.primary.withValues(alpha: 0.12),
                                ),
                              ),
                              child: Text(
                                '${detail.diamondDetail.length} Diamonds',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratSemiBold,
                                  color: AppColors.primaryDark,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        for (final diamond in detail.diamondDetail)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: _JewelleryDiamondCard(
                              diamond: diamond,
                              onCertificateTap:
                                  _certificateTap(diamond.certificateFileUrl),
                            ),
                          ),
                      ],
                      if (detail.descriptions
                          .map(_descriptionText)
                          .any((e) => e.isNotEmpty))
                        _section(
                          'Descriptions',
                          Icons.notes_rounded,
                          [
                            for (final item in detail.descriptions)
                              if (_descriptionText(item).isNotEmpty)
                                _Row('Description', _descriptionText(item)),
                          ],
                        ),
                    ],
                  ),
          ),
          if (provider.isJewelleryDetailLoading)
            const FullScreenLoader(message: 'Loading jewellery details...'),
        ],
      ),
    );
  }

  Widget buildBottomActions() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(
            color: Color(0xFFE8EBF2),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: BottomAction(
              icon: Icons.share_rounded,
              label: 'Share Details',
              background: AppColors.primary,
              foreground: Colors.white,
              onTap: (){},
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BottomAction(
              icon: Icons.file_download_outlined,
              label: 'Export Excel',
              background: AppColors.gold,
              foreground: Colors.white,
              onTap: (){},
            ),
          ),
        ],
      ),
    );
  }


  Widget _mediaCard(JewelleryStockDetailResult detail) {
    final urls = detail.imagesAndVideos
        .map(_mediaUrl)
        .where((e) => e.isNotEmpty)
        .toList();
    final imageUrl = urls.isEmpty ? '' : urls.first;

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 16 / 10,
        child: imageUrl.isEmpty
            ? _placeholder()
            : Image.network(
                imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _placeholder(),
              ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.navy.withValues(alpha: 0.08),
            const Color(0xFFDDAE55).withValues(alpha: 0.18),
          ],
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.auto_awesome_rounded,
              size: 44, color: AppColors.navy),
          const SizedBox(height: 8),
          Text(
            'No image available',
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _titleCard(JewelleryStockDetail jewellery) {
    final statusColor = jewelleryStockStatusColor(jewellery.stockStatus);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  jewellery.jewelleryName,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 14,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  jewellery.jewelleryNo,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    fontSize: 11,
                    color: AppColors.blue,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.circle, size: 7, color: statusColor),
                      const SizedBox(width: 4),
                      Text(
                        jewellery.stockStatus,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 9.5,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (jewellery.saleRate > 0)
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'SALE RATE',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 9,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '\$${jewellery.saleRate.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratExtraBold,
                    fontSize: 18,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _linkActions() {
    final labLink = widget.item.labLink.trim();
    final certificate = widget.item.jewelleryCertificateFileUrl.trim();
    if (labLink.isEmpty && certificate.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          if (labLink.isNotEmpty)
            Expanded(
              child: _LinkButton(
                icon: Icons.open_in_new_rounded,
                label: 'View Lab',
                onTap: () => _openUrl(labLink, title: 'Lab'),
              ),
            ),
          if (labLink.isNotEmpty && certificate.isNotEmpty)
            const SizedBox(width: 8),
          if (certificate.isNotEmpty)
            Expanded(
              child: _LinkButton(
                icon: Icons.description_outlined,
                label: 'View Certificate',
                onTap: () => _openUrl(certificate, title: 'Certificate'),
              ),
            ),
        ],
      ),
    );
  }

  Widget _section(
    String title,
    IconData icon,
    List<_Row> rows, {
    bool highlightLast = false,
  }) {
    final visible = rows.where((r) => r.value.trim().isNotEmpty).toList();
    if (visible.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
        decoration: _cardDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: AppColors.navy),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 12.5,
                    color: AppColors.navy,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(height: 0.7, color: AppColors.border),
            const SizedBox(height: 4),
            for (var i = 0; i < visible.length; i++)
              _kv(visible[i], highlight: highlightLast && i == visible.length - 1),
          ],
        ),
      ),
    );
  }

  Widget _kv(_Row r, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              r.label,
              style: TextStyle(
                fontFamily: highlight
                    ? FontFamily.montserratBold
                    : FontFamily.montserratMedium,
                fontSize: 11,
                color: highlight ? AppColors.text : AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 5,
            child: Text(
              r.value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontFamily: highlight
                    ? FontFamily.montserratExtraBold
                    : FontFamily.montserratBold,
                fontSize: highlight ? 13 : 11.5,
                color: highlight ? AppColors.primary : AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }

  BoxDecoration _cardDecoration() => BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      );
}

class _Row {
  const _Row(this.label, this.value);
  final String label;
  final String value;
}

class _LinkButton extends StatelessWidget {
  const _LinkButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 16, color: AppColors.navy),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 11,
                  color: AppColors.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JewelleryDetailCard extends StatelessWidget {
  const _JewelleryDetailCard({required this.jewellery});

  final JewelleryStockDetail jewellery;

  String _text(String value) {
    final text = value.trim();
    if (text.isEmpty) return '-';
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final fields = <MapEntry<String, String>>[
      MapEntry('Jewellery No', _text(jewellery.jewelleryNo)),
      MapEntry('Style No', _text(jewellery.styleNo)),
      MapEntry('Status', _text(jewellery.stockStatus)),
      MapEntry('Size', _text(jewellery.jewellerySize)),
      MapEntry('Product Type', _text(jewellery.productType)),
      MapEntry('Category', _text(jewellery.category)),
      MapEntry('Type', _text(jewellery.type)),
      MapEntry('Sub Type', _text(jewellery.subType)),
      MapEntry('Lab', _text(jewellery.lab)),
      MapEntry('Lab Report No', _text(jewellery.labReportNo)),
      MapEntry('Vendor', _text(jewellery.vendor)),
      MapEntry('Brand', _text(jewellery.brand)),
      MapEntry('Jewellery For', _text(jewellery.jewelleryFor)),
      MapEntry('Vendor Stock', _text(jewellery.vendorStock)),
      MapEntry('Appraisal', _text(jewellery.appraisal)),
      MapEntry('Reference', _text(jewellery.reference)),
      MapEntry('Location', _text(jewellery.location)),
      MapEntry('Remark', _text(jewellery.remark)),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          for (var i = 0; i < fields.length; i += 2) ...[
            if (i > 0) const SizedBox(height: 8),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _cell(fields[i].key, fields[i].value)),
                const SizedBox(width: 10),
                Expanded(
                  child: i + 1 < fields.length
                      ? _cell(fields[i + 1].key, fields[i + 1].value)
                      : const SizedBox.shrink(),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _cell(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: AppColors.textSecondary,
            fontSize: 9,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 11.5,
          ),
        ),
      ],
    );
  }
}

class _JewelleryDiamondCard extends StatelessWidget {
  const _JewelleryDiamondCard({
    required this.diamond,
    this.onCertificateTap,
  });

  final JewelleryDiamondDetail diamond;
  final VoidCallback? onCertificateTap;

  String _text(String value) {
    final text = value.trim();
    if (text.isEmpty) return '-';
    return text;
  }

  String _money(double value) {
    if (value == 0) return '-';
    return '\$${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final labLabel = diamond.labReportNo.trim().isNotEmpty
        ? diamond.labReportNo.trim()
        : _text(diamond.lab);
    final cts = diamond.weight > 0
        ? '${diamond.weight.toStringAsFixed(3)} Cts'
        : '-';

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.secondary.withValues(alpha: 0.9)),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.045),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _bold(_text(diamond.shape), 12),
              _bold(cts, 11.5),
              _semi(_text(diamond.color)),
              _semi(_text(diamond.clarity)),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _semi(_text(diamond.diamondType)),
              _semi(diamond.pcs > 0 ? '${diamond.pcs} Pcs' : '-'),
              Flexible(
                child: Text(
                  labLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    color: AppColors.textSecondary,
                    fontSize: 10.5,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _primary('Total : ${_money(diamond.amount)}'),
              _primary('\$/CTS : ${_money(diamond.rate)}'),
            ],
          ),
          if (onCertificateTap != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: onCertificateTap,
                child: Text(
                  'View Certificate',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.primary,
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _bold(String text, double size) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.textPrimary,
          fontSize: size,
        ),
      );

  Widget _semi(String text) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratSemiBold,
          color: AppColors.textPrimary,
          fontSize: 11,
        ),
      );

  Widget _primary(String text) => Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.primaryDark,
          fontSize: 12.5,
        ),
      );
}
