import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/delivery_mix_invoice_model.dart';
import '../models/delivery_mix_memo_model.dart';
import '../models/delivery_rough_invoice_model.dart';
import '../models/delivery_rough_memo_model.dart';
import '../models/invoice.dart';
import '../models/memo.dart';
import '../providers/general_setting_provider.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import '../utills/send_email_signature.dart';
import 'delivery_info_dialog.dart';

class DeliveryDetailInfo {
  const DeliveryDetailInfo({
    required this.title,
    required this.transactionId,
    required this.transactionType,
    required this.isDelivered,
    this.billingCompanyName = '',
    this.billingName = '',
    this.billingAddress = '',
    this.shippingCompanyName = '',
    this.shippingAddress = '',
    this.cityName = '',
    this.stateName = '',
    this.deliverBy = '',
    this.deliverAssignBy = '',
    this.deliverDate = '',
    this.deliveredDate = '',
    this.mailTelephoneNo = '',
    this.shipTelephoneNo = '',
    this.receivePartyName = '',
    this.receivePartyMobileNo = '',
  });

  final String title;
  final int transactionId;
  final String transactionType;
  final bool isDelivered;
  final String billingCompanyName;
  final String billingName;
  final String billingAddress;
  final String shippingCompanyName;
  final String shippingAddress;
  final String cityName;
  final String stateName;
  final String deliverBy;
  final String deliverAssignBy;
  final String deliverDate;
  final String deliveredDate;
  final String mailTelephoneNo;
  final String shipTelephoneNo;
  final String receivePartyName;
  final String receivePartyMobileNo;

  factory DeliveryDetailInfo.fromMemo(
    Memo memo, {
    required String transactionType,
  }) {
    final raw = memo.memoStatusRaw.trim().toUpperCase();
    final isDelivered = raw.contains('DELIVERED')
        ? true
        : (raw.contains('PENDING')
            ? false
            : memo.status == MemoStatus.dispatched);
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${memo.id}',
      transactionId: memo.memoId,
      transactionType: transactionType,
      isDelivered: isDelivered,
      billingCompanyName: memo.billingCompanyName,
      billingName: memo.billingName,
      billingAddress: memo.billingAddress,
      shippingCompanyName: memo.shippingCompanyName,
      shippingAddress: memo.shippingAddress,
      cityName: memo.cityName,
      stateName: memo.stateName,
      deliverBy: memo.deliverBy,
      deliverAssignBy: memo.deliverAssignBy,
      deliverDate: memo.deliverDate,
      deliveredDate: memo.deliveredDate,
      mailTelephoneNo: memo.mailTelephoneNo,
      shipTelephoneNo: memo.shipTelephoneNo,
      receivePartyName: memo.receivePartyName,
      receivePartyMobileNo: memo.receivePartyMobileNo,
    );
  }

  factory DeliveryDetailInfo.fromInvoice(
    Invoice invoice, {
    required String transactionType,
  }) {
    final raw = invoice.orderStatusRaw.trim().toUpperCase();
    final isDelivered = raw.contains('DELIVERED')
        ? true
        : (raw.contains('PENDING')
            ? false
            : invoice.status == InvoiceStatus.paid);
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${invoice.id}',
      transactionId: invoice.invoiceId,
      transactionType: transactionType,
      isDelivered: isDelivered,
      billingCompanyName: invoice.billingCompanyName,
      billingName: invoice.billingName,
      billingAddress: invoice.billingAddress,
      shippingCompanyName: invoice.shippingCompanyName,
      shippingAddress: invoice.shippingAddress,
      cityName: invoice.cityName,
      stateName: invoice.stateName,
      deliverBy: invoice.deliverBy,
      deliverAssignBy: invoice.deliverAssignBy,
      deliverDate: invoice.deliverDate,
      deliveredDate: invoice.deliveredDate,
      mailTelephoneNo: invoice.mailTelephoneNo,
      shipTelephoneNo: invoice.shipTelephoneNo,
      receivePartyName: invoice.receivePartyName,
      receivePartyMobileNo: invoice.receivePartyMobileNo,
    );
  }

  factory DeliveryDetailInfo.fromMixMemo(
    MixMemoDeliveryItem item, {
    required String transactionType,
  }) {
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${item.memoNo}',
      transactionId: item.memoId,
      transactionType: transactionType,
      isDelivered: item.status.toUpperCase().contains('DELIVERED'),
      billingCompanyName: item.billingCompanyName,
      billingName: item.billingName,
      billingAddress: item.billingAddress,
      shippingCompanyName: item.shippingCompanyName,
      shippingAddress: item.shippingAddress,
      cityName: item.cityName,
      stateName: item.stateName,
      deliverBy: item.deliverBy,
      deliverAssignBy: item.deliverAssignBy,
      deliverDate: item.deliverDate,
      deliveredDate: item.deliveredDate,
      mailTelephoneNo: item.mailTelephoneNo,
      shipTelephoneNo: item.shipTelephoneNo,
      receivePartyName: item.receivePartyName,
      receivePartyMobileNo: item.receivePartyMobileNo,
    );
  }

  factory DeliveryDetailInfo.fromMixInvoice(
    MixInvoiceDeliveryItem item, {
    required String transactionType,
  }) {
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${item.saleInvoiceNo}',
      transactionId: item.mixSalesId,
      transactionType: transactionType,
      isDelivered: item.deliveredStatus.toUpperCase().contains('DELIVERED'),
      billingCompanyName: item.billingCompanyName,
      billingName: item.billingName,
      billingAddress: item.billingAddress,
      shippingCompanyName: item.shippingCompanyName,
      shippingAddress: item.shippingAddress,
      deliverBy: item.deliverBy,
      deliverAssignBy: item.deliverAssignBy,
      deliveredDate: item.deliveredDate,
      receivePartyName: item.receivePartyName,
      receivePartyMobileNo: item.receivePartyMobileNo,
      cityName: item.cityName,
      stateName: item.stateName,
      mailTelephoneNo: item.mailTelephoneNo,
      shipTelephoneNo: item.shipTelephoneNo,
      deliverDate: item.deliverDate
    );
  }

  factory DeliveryDetailInfo.fromRoughMemo(
    RoughMemoDeliveryItem item, {
    required String transactionType,
  }) {
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${item.memoNo}',
      transactionId: item.memoId,
      transactionType: transactionType,
      isDelivered: item.deliveredStatus.toUpperCase().contains('DELIVERED'),
      billingCompanyName: item.billingCompanyName,
      billingName: item.billingName,
      billingAddress: item.billingAddress,
      shippingCompanyName: item.shippingCompanyName,
      shippingAddress: item.shippingAddress,
      cityName: item.cityName,
      stateName: item.stateName,
      deliverBy: item.deliverBy,
      deliverAssignBy: item.deliverAssignBy,
      deliverDate: item.deliverDate,
      deliveredDate: item.deliveredDate,
      mailTelephoneNo: item.mailTelephoneNo,
      shipTelephoneNo: item.shipTelephoneNo,
      receivePartyName: item.receivePartyName,
      receivePartyMobileNo: item.receivePartyMobileNo,
    );
  }

  factory DeliveryDetailInfo.fromRoughInvoice(
    RoughInvoiceDeliveryItem item, {
    required String transactionType,
  }) {
    return DeliveryDetailInfo(
      title: 'Delivery Info · ${item.saleInvoiceNo}',
      transactionId: item.roughSalesId,
      transactionType: transactionType,
      isDelivered: item.deliveredStatus.toUpperCase().contains('DELIVERED'),
      billingCompanyName: item.billingCompanyName,
      billingName: item.billingName,
      billingAddress: item.billingAddress,
      shippingAddress: item.shippingAddress,
      cityName: item.cityName,
      stateName: item.stateName,
      deliverBy: item.deliverBy,
      deliverAssignBy: item.deliverAssignBy,
      deliverDate: item.deliverDate,
      deliveredDate: item.deliveredDate,
      receivePartyName: item.receivePartyName,
      receivePartyMobileNo: item.receivePartyMobileNo,
      mailTelephoneNo: item.mailTelephoneNo,
      shippingCompanyName: item.shippingCompanyName,
      shipTelephoneNo: item.receivePartyMobileNo
    );
  }
}

class DeliveryDetailActions extends StatelessWidget {
  const DeliveryDetailActions({super.key, required this.info});

  final DeliveryDetailInfo info;

  @override
  Widget build(BuildContext context) {
    return DeliveryInfoMailActions(
      transactionId: info.transactionId,
      transactionType: info.transactionType,
      showMail: info.isDelivered,
      onInfoTap: () => DeliveryInfoDialog.showForMemo(
        context: context,
        title: info.title,
        billingCompanyName: info.billingCompanyName,
        billingName: info.billingName,
        billingAddress: info.billingAddress,
        shippingCompanyName: info.shippingCompanyName,
        shippingAddress: info.shippingAddress,
        cityName: info.cityName,
        stateName: info.stateName,
        deliverBy: info.deliverBy,
        deliverAssignBy: info.deliverAssignBy,
        deliverDate: info.deliverDate,
        deliveredDate: info.deliveredDate,
        mailTelephoneNo: info.mailTelephoneNo,
        shipTelephoneNo: info.shipTelephoneNo,
      ),
    );
  }
}

class DeliveryDetailReceiveRow extends StatelessWidget {
  const DeliveryDetailReceiveRow({super.key, required this.info});

  final DeliveryDetailInfo info;

  @override
  Widget build(BuildContext context) {
    return ReceivePartyListRow(
      deliveredDate: info.deliveredDate,
      receivePartyName: info.receivePartyName,
      receivePartyMobileNo: info.receivePartyMobileNo,
    );
  }
}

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
    final mailEnabled =
        context.watch<GeneralSettingProvider>().isDiamxAppMailSend;
    return Column(
      children: [
        _CircleIconButton(
          icon: Icons.info_outline_rounded,
          tooltip: 'Delivery info',
          onTap: onInfoTap,
        ),
        if (showMail && mailEnabled) ...[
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

class DeliveryMailButton extends StatelessWidget {
  const DeliveryMailButton({
    super.key,
    required this.transactionId,
    required this.transactionType,
  });

  final int transactionId;
  final String transactionType;

  @override
  Widget build(BuildContext context) {
    return _CircleIconButton(
      icon: Icons.mail_outline_rounded,
      tooltip: 'Send email signature',
      onTap: () => _confirmAndSendEmail(
        context: context,
        transactionId: transactionId,
        transactionType: transactionType,
      ),
    );
  }
}

class ReceivePartyListRow extends StatelessWidget {
  const ReceivePartyListRow({
    super.key,
    required this.deliveredDate,
    required this.receivePartyName,
    required this.receivePartyMobileNo,
    this.receiveDate = '',
  });

  final String deliveredDate;
  final String receivePartyName;
  final String receivePartyMobileNo;
  final String receiveDate;

  static const Color _textColor = Color(0xFFBC8427);

  @override
  Widget build(BuildContext context) {
    final receive = receiveDate.trim();
    var date = deliveredDate.trim();
    if (receive.isNotEmpty) {
      date = receive;
    }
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
