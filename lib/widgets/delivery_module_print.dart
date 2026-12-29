import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:provider/provider.dart';

import '../models/invoice.dart';
import '../models/memo.dart';
import '../models/print_template.dart';
import '../providers/delivery_print_provider.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/app_toast.dart';
import 'app_loader.dart';
import 'app_pdf_preview_dialog.dart';
import 'receive_party_fields.dart';

class DeliveryPrintBottomBar extends StatelessWidget {
  const DeliveryPrintBottomBar({
    super.key,
    required this.label,
    required this.enabled,
    required this.onPressed,
  });

  final String label;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
        decoration: BoxDecoration(
          color: AppColors.surface,
          border: Border(
            top: BorderSide(
              color: AppColors.secondary.withValues(alpha: 0.8),
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.1),
              blurRadius: 22,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SizedBox(
          height: 54,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primary, AppColors.primaryDark],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.2),
                  blurRadius: 14,
                  offset: const Offset(0, 7),
                ),
              ],
            ),
            child: FilledButton.icon(
              onPressed: enabled ? onPressed : null,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.transparent,
                disabledBackgroundColor: AppColors.primaryLight,
                shadowColor: Colors.transparent,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              icon: const Icon(Icons.print_outlined, size: 20),
              label: Text(
                label,
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  fontSize: 12,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Delivered records print without signature, matching Stock detail screens.
bool memoPrintNeedsSignature(Memo memo) {
  final raw = memo.memoStatusRaw.trim().toUpperCase();
  if (raw.contains('DELIVERED')) return false;
  if (raw.contains('PENDING')) return true;
  return memo.status == MemoStatus.pending;
}

/// Delivered records print without signature, matching Stock detail screens.
bool invoicePrintNeedsSignature(Invoice invoice) {
  final raw = invoice.orderStatusRaw.trim().toUpperCase();
  if (raw.contains('DELIVERED')) return false;
  if (raw.contains('PENDING')) return true;
  return invoice.status == InvoiceStatus.pending;
}

/// Fallback when only item/list status is available.
bool statusPrintNeedsSignature({
  String status = '',
  bool? isPending,
  String deliveredStatusFilter = '',
}) {
  final raw = status.trim().toUpperCase();
  if (raw.contains('DELIVERED')) return false;
  if (raw.contains('PENDING')) return true;

  final filter = deliveredStatusFilter.trim().toUpperCase();
  if (filter.contains('DELIVERED')) return false;
  if (filter.contains('PENDING')) return true;

  if (isPending != null) return isPending;
  return true;
}

/// Runs the same print flow as Stock detail screens.
Future<bool> runDeliveryModulePrint({
  required BuildContext context,
  required String formType,
  required String transactionType,
  required int tranId,
  required String transactionNo,
  required bool isMemo,
  required bool showSignatureAction,
  required void Function(bool busy, String message) onBusy,
}) async {
  if (tranId <= 0) {
    Utils().showToast(
      context: context,
      title: 'Error',
      message: 'Transaction id not found for print.',
      isSuccess: false,
    );
    return false;
  }
  if (transactionNo.trim().isEmpty) {
    Utils().showToast(
      context: context,
      title: 'Error',
      message: 'Transaction number not found for print.',
      isSuccess: false,
    );
    return false;
  }

  final printProvider = DeliveryPrintProvider(
    formType: formType,
    transactionType: transactionType,
    tranId: tranId,
    transactionNo: transactionNo.trim(),
  );

  onBusy(true, 'Loading print options...');

  try {
    await printProvider.loadPrintList();
    if (!context.mounted) return false;

    if (printProvider.printListError != null &&
        printProvider.printListError!.trim().isNotEmpty &&
        printProvider.printOptions.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: printProvider.printListError!,
        isSuccess: false,
      );
      return false;
    }

    onBusy(false, '');

    final shouldPrint = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => ChangeNotifierProvider<DeliveryPrintProvider>.value(
        value: printProvider,
        child: _DeliveryPrintFormatDialog(
          isMemo: isMemo,
          showSignatureAction: showSignatureAction,
        ),
      ),
    );
    if (!context.mounted || shouldPrint != true) return false;

    onBusy(true, 'Generating PDF...');

    final success = await printProvider.generatePdf();
    if (!context.mounted) return false;

    if (!success) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: printProvider.errorMessage?.trim().isNotEmpty == true
            ? printProvider.errorMessage!
            : 'Unable to generate PDF. Please try again.',
        isSuccess: false,
      );
      return printProvider.pdfUrlMissing;
    }

    final url = printProvider.lastPdfUrl;
    if (url == null || url.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'PDF url not found.',
        isSuccess: false,
      );
      return true;
    }

    onBusy(false, '');

    final safeNo = transactionNo.replaceAll(RegExp(r'[\\/:*?"<>|]'), '_');
    await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => AppPdfPreviewDialog(
        networkUrl: url,
        fileName: isMemo ? 'Diamx_${safeNo}_Memo.pdf' : 'Diamx_${safeNo}_Invoice.pdf',
        title: isMemo ? 'Memo PDF · $transactionNo' : 'Invoice PDF · $transactionNo',
      ),
    );
    return true;
  } finally {
    printProvider.dispose();
    onBusy(false, '');
  }
}

class _DeliveryPrintFormatDialog extends StatefulWidget {
  const _DeliveryPrintFormatDialog({
    required this.isMemo,
    required this.showSignatureAction,
  });

  final bool isMemo;
  final bool showSignatureAction;

  @override
  State<_DeliveryPrintFormatDialog> createState() =>
      _DeliveryPrintFormatDialogState();
}

class _DeliveryPrintFormatDialogState extends State<_DeliveryPrintFormatDialog> {
  final _receivePartyNameController = TextEditingController();
  final _receivePartyMobileController = TextEditingController();

  bool get isMemo => widget.isMemo;
  bool get showSignatureAction => widget.showSignatureAction;

  @override
  void dispose() {
    _receivePartyNameController.dispose();
    _receivePartyMobileController.dispose();
    super.dispose();
  }

  String? _receivePartyError() {
    if (!showSignatureAction) return null;
    return receivePartyValidationError(
      receivePartyName: _receivePartyNameController.text,
      receivePartyMobileNo: _receivePartyMobileController.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width - 48;

    return Consumer<DeliveryPrintProvider>(
      builder: (context, provider, _) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            isMemo ? 'Print Memo' : 'Print Invoice',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: AppColors.textPrimary,
              fontSize: 18,
            ),
          ),
          content: SizedBox(
            width: maxWidth.clamp(280, 380),
            child: SingleChildScrollView(
              child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Print Format',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<PrintTemplate>(
                  key: ValueKey(
                    '${provider.printOptions.length}-${provider.selectedPrint?.printId}',
                  ),
                  initialValue: provider.selectedPrint,
                  isExpanded: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  decoration: InputDecoration(
                    hintText: provider.isLoadingPrintList
                        ? 'Loading...'
                        : 'Select print format',
                    errorText: provider.printListError,
                    filled: true,
                    fillColor: AppColors.white,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide(
                        color: AppColors.secondary.withValues(alpha: 0.8),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(
                        color: AppColors.primary,
                        width: 1.4,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.error),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: const BorderSide(color: AppColors.error),
                    ),
                  ),
                  items: provider.printOptions
                      .map(
                        (option) => DropdownMenuItem<PrintTemplate>(
                          value: option,
                          child: Text(
                            option.printName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: FontFamily.montserratMedium,
                              fontSize: 12,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: provider.isBusy
                      ? null
                      : (value) => provider.selectPrint(value),
                ),
                if (showSignatureAction) ...[
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          provider.hasSignature
                              ? 'Signature added'
                              : 'Add signature',
                          style: TextStyle(
                            fontFamily: FontFamily.montserratMedium,
                            color: provider.hasSignature
                                ? AppColors.success
                                : AppColors.textSecondary,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: provider.isBusy
                            ? null
                            : () => _openSignature(context, provider),
                        tooltip: 'Signature',
                        style: IconButton.styleFrom(
                          backgroundColor: AppColors.primary.withValues(
                            alpha: 0.1,
                          ),
                          foregroundColor: AppColors.primary,
                        ),
                        icon: provider.isUploadingSignature
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.primary,
                                ),
                              )
                            : Icon(
                                provider.hasSignature
                                    ? Icons.draw_rounded
                                    : Icons.gesture_rounded,
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  ReceivePartyFields(
                    nameController: _receivePartyNameController,
                    mobileController: _receivePartyMobileController,
                    enabled: !provider.isBusy,
                  ),
                ],
              ],
            ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: provider.isBusy
                  ? null
                  : () => Navigator.pop(context, false),
              child: Text(
                'Cancel',
                style: TextStyle(fontFamily: FontFamily.montserratMedium),
              ),
            ),
            FilledButton(
              onPressed: provider.isBusy
                  ? null
                  : () => _onPrintPressed(context, provider),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              child: Text(
                'Print',
                style: TextStyle(fontFamily: FontFamily.montserratSemiBold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openSignature(
    BuildContext context,
    DeliveryPrintProvider provider,
  ) async {
    final receiveError = _receivePartyError();
    if (receiveError != null) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: receiveError,
        isSuccess: false,
      );
      return;
    }

    final signature = await showDialog<Uint8List>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const _DeliverySignatureDialog(),
    );
    if (signature == null || !context.mounted) return;

    final uploaded = await provider.uploadSignature(
      signatureBytes: signature,
      fileName: 'signature.png',
      receivePartyName: _receivePartyNameController.text,
      receivePartyMobileNo: _receivePartyMobileController.text,
    );
    if (!context.mounted) return;

    if (!uploaded) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: provider.signatureMessage?.trim().isNotEmpty == true
            ? provider.signatureMessage!
            : 'Signature upload failed.',
        isSuccess: false,
      );
      return;
    }

    final okMessage = provider.signatureMessage?.trim();
    Utils().showToast(
      context: context,
      title: 'Success',
      message: (okMessage != null && okMessage.isNotEmpty)
          ? okMessage
          : 'Signature uploaded.',
      isSuccess: true,
    );

    if (provider.selectedPrint == null) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'Please select a print format.',
        isSuccess: false,
      );
      return;
    }
    if (!context.mounted) return;
    Navigator.pop(context, true);
  }

  void _onPrintPressed(BuildContext context, DeliveryPrintProvider provider) {
    if (provider.selectedPrint == null) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'Please select a print format.',
        isSuccess: false,
      );
      return;
    }
    if (showSignatureAction && !provider.hasSignature) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'Please add signature before printing.',
        isSuccess: false,
      );
      return;
    }
    final receiveError = _receivePartyError();
    if (receiveError != null) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: receiveError,
        isSuccess: false,
      );
      return;
    }
    Navigator.pop(context, true);
  }
}

class _DeliverySignatureDialog extends StatefulWidget {
  const _DeliverySignatureDialog();

  @override
  State<_DeliverySignatureDialog> createState() =>
      _DeliverySignatureDialogState();
}

class _DeliverySignatureDialogState extends State<_DeliverySignatureDialog> {
  final GlobalKey _signatureKey = GlobalKey();
  final List<Offset?> _points = [];
  bool _isSaving = false;

  @override
  Widget build(BuildContext context) {
    final maxWidth = MediaQuery.sizeOf(context).width - 48;

    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(
        'Draw Signature',
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.textPrimary,
          fontSize: 18,
        ),
      ),
      content: SizedBox(
        width: maxWidth.clamp(280, 360),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Use your finger to sign inside the box.',
                style: TextStyle(
                  fontFamily: FontFamily.montserratRegular,
                  color: AppColors.textSecondary,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                height: 150,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7F3EC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.primaryLight),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const ColoredBox(color: Color(0xFFF7F3EC)),
                      Positioned.fill(
                        child: RepaintBoundary(
                          key: _signatureKey,
                          child: ColoredBox(
                            color: Colors.transparent,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onPanStart: (details) {
                                setState(
                                  () => _points.add(details.localPosition),
                                );
                              },
                              onPanUpdate: (details) {
                                setState(
                                  () => _points.add(details.localPosition),
                                );
                              },
                              onPanEnd: (_) {
                                setState(() => _points.add(null));
                              },
                              child: CustomPaint(
                                painter: _DeliverySignaturePainter(_points),
                                child: const SizedBox.expand(),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            TextButton(
              onPressed: _isSaving ? null : () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(fontFamily: FontFamily.montserratMedium),
              ),
            ),
            TextButton(
              onPressed: _isSaving || _points.isEmpty
                  ? null
                  : () => setState(() => _points.clear()),
              child: Text(
                'Clear',
                style: TextStyle(fontFamily: FontFamily.montserratMedium),
              ),
            ),
            FilledButton(
              onPressed: _isSaving || _points.isEmpty ? null : _saveSignature,
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: AppColors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      'Save',
                      style: TextStyle(fontFamily: FontFamily.montserratSemiBold),
                    ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _saveSignature() async {
    setState(() => _isSaving = true);
    await WidgetsBinding.instance.endOfFrame;

    final boundary =
        _signatureKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    final image = await boundary?.toImage(pixelRatio: 3);
    final data = await image?.toByteData(format: ui.ImageByteFormat.png);

    if (!mounted) return;
    Navigator.pop(context, data?.buffer.asUint8List());
  }
}

class _DeliverySignaturePainter extends CustomPainter {
  const _DeliverySignaturePainter(this.points);

  final List<Offset?> points;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.black
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var index = 0; index < points.length - 1; index++) {
      final current = points[index];
      final next = points[index + 1];
      if (current != null && next != null) {
        canvas.drawLine(current, next, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DeliverySignaturePainter oldDelegate) => true;
}

class DeliveryPrintBusyOverlay extends StatelessWidget {
  const DeliveryPrintBusyOverlay({
    super.key,
    required this.busy,
    required this.message,
  });

  final bool busy;
  final String message;

  @override
  Widget build(BuildContext context) {
    if (!busy) return const SizedBox.shrink();
    return FullScreenLoader(
      message: message.isNotEmpty ? message : 'Please wait...',
    );
  }
}
