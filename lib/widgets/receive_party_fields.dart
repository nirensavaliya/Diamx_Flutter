import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utills/app_colors.dart';
import '../utills/app_font.dart';

String? receivePartyValidationError({
  required String receivePartyName,
  required String receivePartyMobileNo,
}) {
  if (receivePartyName.trim().isEmpty) {
    return 'Please enter receive party name.';
  }
  // if (receivePartyMobileNo.trim().isEmpty) {
  //   return 'Please enter receive party mobile no.';
  // }
  return null;
}

class ReceivePartyFields extends StatelessWidget {
  const ReceivePartyFields({
    super.key,
    required this.nameController,
    required this.mobileController,
    this.enabled = true,
  });

  final TextEditingController nameController;
  final TextEditingController mobileController;
  final bool enabled;

  InputDecoration _decoration(String hint) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.secondary.withValues(alpha: 0.8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.4),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.secondary.withValues(alpha: 0.5),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Receive Party Name',
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: nameController,
          enabled: enabled,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.next,
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
          decoration: _decoration('Enter receive party name'),
        ),
        const SizedBox(height: 12),
        Text(
          'Receive Party Mobile No',
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: mobileController,
          enabled: enabled,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
          ],
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            color: AppColors.textPrimary,
          ),
          decoration: _decoration('Enter receive party mobile no'),
        ),
      ],
    );
  }
}
