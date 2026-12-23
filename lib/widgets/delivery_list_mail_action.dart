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
            onTap: () => sendEmailSignature(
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
    required this.receivePartyName,
    required this.receivePartyMobileNo,
  });

  final String receivePartyName;
  final String receivePartyMobileNo;

  @override
  Widget build(BuildContext context) {
    final name = receivePartyName.trim();
    final mobile = receivePartyMobileNo.trim();
    if (name.isEmpty && mobile.isEmpty) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                color: AppColors.navy,
                fontSize: 10.5,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            mobile,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: AppColors.navy,
              fontSize: 10.5,
            ),
          ),
        ],
      ),
    );
  }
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
