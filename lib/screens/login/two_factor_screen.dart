import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/login_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../widgets/app_loader.dart';
import 'login_screen.dart';

/// Authenticator style 6 digit code screen.
class TwoFactorScreen extends StatefulWidget {
  const TwoFactorScreen({super.key});

  @override
  State<TwoFactorScreen> createState() => _TwoFactorScreenState();
}

class _TwoFactorScreenState extends State<TwoFactorScreen> {
  static const int _length = 6;

  final _controller = TextEditingController();
  final _focusNode = FocusNode();
  bool _isOpeningHome = false;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final provider = context.read<LoginProvider>();
    if (_controller.text.length != _length ||
          provider.isVerifyingOtp ||
        _isOpeningHome) {
      return;
    }
    _focusNode.unfocus();

    final success = await provider.verifyOtp(_controller.text);
    if (!mounted) return;

    if (!success) {
      _controller.clear();
      setState(() {});
      _focusNode.requestFocus();
      return;
    }

    setState(() => _isOpeningHome = true);
    final opened = await openHomeAfterLogin(context);
    if (!opened && mounted) Navigator.pop(context);
  }

  void _onChanged(String value) {
    context.read<LoginProvider>().clearOtpError();
    setState(() {});
    if (value.length == _length) _verify();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<LoginProvider>();
    final busy = provider.isVerifyingOtp || _isOpeningHome;

    return PopScope(
      canPop: !busy,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) provider.cancelTwoFa();
      },
      child: Stack(
        fit: StackFit.expand,
        children: [
          Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.textPrimary,
              elevation: 0,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Icon(
                      Icons.shield_outlined,
                      size: 64,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Two-Step Verification',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 22,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Enter the 6-digit code from your authenticator app',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 30),
                    _buildCodeBoxes(provider.otpError != null, busy),
                    if (provider.otpError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        provider.otpError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.error,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    const SizedBox(height: 30),
                    SizedBox(
                      height: 54,
                      child: FilledButton(
                        onPressed:
                        !busy && _controller.text.length == _length
                            ? _verify
                            : null,
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          'VERIFY',
                          style: TextStyle(
                            fontFamily: FontFamily.montserratSemiBold,
                            fontSize: 15,
                            letterSpacing: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (busy) const FullScreenLoader(message: 'Verifying...'),
        ],
      ),
    );
  }

  /// Six boxes with one invisible TextField on top (supports paste).
  Widget _buildCodeBoxes(bool hasError, bool busy) {
    final code = _controller.text;

    return SizedBox(
      height: 56,
      child: Stack(
        children: [
          Row(
            children: List.generate(_length, (i) {
              final active = i == code.length;
              return Expanded(
                child: Container(
                  height: 56,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      width: active ? 1.8 : 1,
                      color: hasError
                          ? AppColors.error
                          : active
                          ? AppColors.primary
                          : AppColors.secondary,
                    ),
                  ),
                  child: Text(
                    i < code.length ? code[i] : '',
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      fontSize: 22,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              );
            }),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                readOnly: busy,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_length),
                ],
                onChanged: _onChanged,
              ),
            ),
          ),
        ],
      ),
    );
  }
}