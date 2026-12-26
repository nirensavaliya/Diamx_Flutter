import 'package:flutter/material.dart';

import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/send_email_signature.dart';

class DeliveryInfoMailActions extends StatelessWidget {
  const DeliveryInfoMailActions({
    super.key,
    required this.onInfoTap,
    required this.transactionId,
    required this.transactionType,
    this.showMail = false,
  });

  final VoidCallback onInfoTap;
  final int transactionId;
  final String transactionType;
  final bool showMail;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _CircleIconButton(
          icon: Icons.info_outline_rounded,
          tooltip: 'Delivery info',
          onTap: onInfoTap,
        ),
        if (showMail) ...[
          const SizedBox(height: 6),
          _CircleIconButton(
            icon: Icons.mail_outline_rounded,
            tooltip: 'Send email signature',
            onTap: () => _confirmAndSendEmail(
              context: context,
              transactionId: transactionId,
              transactionType: transactionType,
            ),
          ),
        ],
      ],
    );
  }
}

class ReceivePartyListRow extends StatelessWidget {
  const ReceivePartyListRow({
    super.key,
    required this.deliveredDate,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
  });

  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;

  static const Color _textColor = Color(0xFFBC8427);

  @override
  Widget build(BuildContext context) {
    final date = deliveredDate.trim();
    final name = receivePartyName.trim();
    final mobile = receivePartyMobileNo.trim();
    if (date.isEmpty && name.isEmpty && mobile.isEmpty) {
      return const SizedBox.shrink();
    }

    final parts = <Widget>[
      if (date.isNotEmpty) _valueText(date),
      if (name.isNotEmpty)
        Flexible(
          child: _valueText(name),
        ),
      if (mobile.isNotEmpty) _valueText(mobile),
    ];

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) const _ReceivePartyDivider(),
            parts[i],
          ],
        ],
      ),
    );
  }

  Widget _valueText(String value) {
    return Text(
      value,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontFamily: FontFamily.montserratBold,
        color: _textColor,
        fontSize: 10.5,
      ),
    );
  }
}

class _ReceivePartyDivider extends StatelessWidget {
  const _ReceivePartyDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 1,
      height: 12,
      margin: const EdgeInsets.symmetric(horizontal: 8),
      color: AppColors.primary,
    );
  }
}

Future<void> _confirmAndSendEmail({
  required BuildContext context,
  required int transactionId,
  required String transactionType,
}) async {
  final shouldSend = await showDialog<bool>(
    context: context,
    barrierDismissible: false,
    barrierColor: AppColors.primaryDark.withValues(alpha: 0.65),
    builder: (dialogContext) {
      return AlertDialog(
        backgroundColor: AppColors.surface,
        elevation: 0,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
          side: const BorderSide(color: AppColors.secondary),
        ),
        contentPadding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.mail_outline_rounded,
                color: AppColors.primary,
                size: 30,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Send Email',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: AppColors.textPrimary,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Are you sure you want to send this email?',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: FontFamily.montserratRegular,
                color: AppColors.textSecondary,
                fontSize: 13,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 26),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(dialogContext, false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.secondary),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'No',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(dialogContext, true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Text(
                      'Yes',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );

  if (shouldSend != true || !context.mounted) return;

  await sendEmailSignature(
    context: context,
    transactionId: transactionId,
    transactionType: transactionType,
  );
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary.withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              icon,
              size: 16,
              color: AppColors.primary,
            ),
          ),
        ),
      ),
    );
  }
}
