import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../providers/branch_session_provider.dart';
import '../../providers/general_setting_provider.dart';
import '../../providers/login_provider.dart';
import '../../providers/permission_provider.dart';
import '../../routes/app_routes.dart';
import '../../models/branch.dart';
import '../../services/get_stroage_data.dart';
import '../../utills/app_colors.dart';
import '../../utills/app_font.dart';
import '../../utills/app_images.dart';
import '../../widgets/app_loader.dart';
import 'two_factor_screen.dart';

/// Login / OTP success ke baad saved permissions se landing.
Future<bool> openHomeAfterLogin(BuildContext context) async {
  final isAdmin = GetStorageData.isAdminFromLoginData();
  if (isAdmin) {
    await GetStorageData.saveAdminLogin();
  } else {
    await GetStorageData.adminLogout();
  }

  if (!context.mounted) return false;

  context.read<PermissionProvider>().reloadFromStorage();
  context.read<BranchSessionProvider>().reloadFromStorage();
  await context.read<GeneralSettingProvider>().load();
  if (!context.mounted) return false;

  final landingRoute = PermissionProvider.resolveLandingRoute();
  if (landingRoute == null) {
    await GetStorageData.clearLoginSession();
    if (!context.mounted) return false;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('No access. Please contact your administrator.'),
      ),
    );
    return false;
  }

  Navigator.pushNamedAndRemoveUntil(
    context,
    landingRoute,
    (route) => false,
  );
  return true;
}

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
      child: Consumer<LoginProvider>(
        builder: (context, provider, child) {
          return Stack(
            fit: StackFit.expand,
            children: [
              Scaffold(
                  backgroundColor: AppColors.background,
                  body: SingleChildScrollView(
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    child: Column(
                      children: [
                        const _LoginHeader(),
                        Transform.translate(
                          offset: const Offset(0, -42),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: _LoginCard(provider: provider),
                          ),
                        ),
                      ],
                    ),
                  ),
              ),
              if (provider.isLoading)
                const FullScreenLoader(message: 'Signing you in...'),
              if (provider.isBranchesLoading && !provider.isLoading)
                const FullScreenLoader(message: 'Loading branches...'),
            ],
          );
        },
      ),
    );
  }
}

class _LoginHeader extends StatelessWidget {
  const _LoginHeader();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 320,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.primaryLight,
          ],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(42)),
      ),
      child: SafeArea(
        bottom: false,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              AppImages.appLogoTwo,
              width: 220,
              fit: BoxFit.contain,
            ),
            const SizedBox(height: 8),
            Text(
              'DIAMOND MANAGEMENT',
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                color: AppColors.secondary,
                fontSize: 10,
                letterSpacing: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({required this.provider});

  final LoginProvider provider;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 26),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.14),
            blurRadius: 35,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Welcome Back',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: AppColors.textPrimary,
              fontSize: 24,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign in to continue to your account',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: FontFamily.montserratRegular,
              color: AppColors.textSecondary,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 28),
          _LoginTextField(
            controller: provider.usernameController,
            label: 'Username',
            hint: 'Enter your username',
            icon: Icons.person_outline_rounded,
            errorText: provider.usernameError,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: 18),
          _LoginTextField(
            controller: provider.passwordController,
            label: 'Password',
            hint: 'Enter your password',
            icon: Icons.lock_outline_rounded,
            errorText: provider.passwordError,
            obscureText: !provider.isPasswordVisible,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              onPressed: provider.togglePasswordVisibility,
              icon: Icon(
                provider.isPasswordVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(height: 18),
          _BranchDropdown(provider: provider),
          const SizedBox(height: 26),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: provider.isLoading ? null : () => _submit(context),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
                disabledBackgroundColor: AppColors.primaryLight,
                foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 4,
                shadowColor: AppColors.primary.withValues(alpha: 0.35),
              ),
              child: Text(
                'LOGIN',
                style: TextStyle(
                  fontFamily: FontFamily.montserratSemiBold,
                  fontSize: 15,
                  letterSpacing: 1.4,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: provider.isLoading
                  ? null
                  : () async {
                      await provider.changeCompanyCode();
                      if (!context.mounted) return;
                      Navigator.pushReplacementNamed(
                        context,
                        AppRoutes.companyCode,
                      );
                    },
              child: Text(
                'Change Company Code',
                style: TextStyle(
                  fontFamily: FontFamily.montserratMedium,
                  fontSize: 13,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _submit(BuildContext context) async {
    FocusScope.of(context).unfocus();

    // Admin ho ya normal user, login API dono ke liye chalegi.
    final success = await provider.login();

    if (!context.mounted) return;

    if (!success) {
      final message = provider.loginError;
      if (message != null && message.isNotEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(message)),
        );
      }
      return;
    }

    if (provider.requiresTwoFa) {
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ChangeNotifierProvider.value(
            value: provider,
            child: const TwoFactorScreen(),
          ),
        ),
      );
      return;
    }

    await openHomeAfterLogin(context);
  }

  // Future<void> _submit(BuildContext context) async {
  //   FocusScope.of(context).unfocus();
  //
  //   // Check admin credentials first.
  //   final isAdmin = GetStorageData.verifyAdmin(
  //     provider.usernameController.text.trim(),
  //     provider.passwordController.text,
  //   );
  //
  //   if (isAdmin) {
  //     Navigator.pushNamedAndRemoveUntil(
  //       context,
  //       AppRoutes.adminDashboard,
  //           (route) => false,
  //     );
  //     return;
  //   }
  //   // Existing normal user login remains unchanged.
  //   final success = await provider.login();
  //
  //   if (!context.mounted) return;
  //
  //   if (!success) {
  //     final message = provider.loginError;
  //     if (message != null && message.isNotEmpty) {
  //       ScaffoldMessenger.of(context).showSnackBar(
  //         SnackBar(content: Text(message)),
  //       );
  //     }
  //     return;
  //   }
  //
  //   Navigator.pushNamedAndRemoveUntil(
  //     context,
  //     AppRoutes.main,
  //         (route) => false,
  //   );
  // }
}

class _BranchDropdown extends StatelessWidget {
  const _BranchDropdown({required this.provider});

  final LoginProvider provider;

  @override
  Widget build(BuildContext context) {
    final isLoading = provider.isBranchesLoading;
    final selected = provider.selectedBranch;
    final hasSelected = selected != null &&
        provider.branches.any((b) => b.ledgerId == selected.ledgerId);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Branch',
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<Branch>(
          key: ValueKey(
            '${provider.branches.length}-${selected?.ledgerId}',
          ),
          initialValue: hasSelected ? selected : null,
          isExpanded: true,
          dropdownColor: AppColors.surface,
          borderRadius: BorderRadius.circular(14),
          menuMaxHeight: 280,
          icon: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: Padding(
                    padding: EdgeInsets.only(right: 4),
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppColors.primary,
                  size: 22,
                ),
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          hint: Text(
            isLoading ? 'Loading branches...' : 'Select branch',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratRegular,
              color: AppColors.textSecondary.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
          selectedItemBuilder: (context) {
            return provider.branches.map((branch) {
              return Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  branch.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    color: AppColors.textPrimary,
                    fontSize: 14,
                  ),
                ),
              );
            }).toList();
          },
          decoration: InputDecoration(
            errorText: provider.branchError ?? provider.branchesError,
            prefixIcon: const Icon(
              Icons.apartment_outlined,
              color: AppColors.primary,
            ),
            filled: true,
            fillColor: AppColors.background,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.secondary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.6,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.error, width: 1.6),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: BorderSide(
                color: AppColors.secondary.withValues(alpha: 0.7),
              ),
            ),
          ),
          items: provider.branches.map((branch) {
            final isSelected = selected?.ledgerId == branch.ledgerId;
            return DropdownMenuItem<Branch>(
              value: branch,
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      branch.displayName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: isSelected
                            ? FontFamily.montserratSemiBold
                            : FontFamily.montserratMedium,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textPrimary,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  if (isSelected)
                    const Icon(
                      Icons.check_rounded,
                      size: 16,
                      color: AppColors.primary,
                    ),
                ],
              ),
            );
          }).toList(),
          onChanged: isLoading
              ? null
              : (branch) => provider.selectBranch(branch),
        ),
      ],
    );
  }
}

class _LoginTextField extends StatelessWidget {
  const _LoginTextField({
    required this.controller,
    required this.label,
    required this.hint,
    required this.icon,
    this.errorText,
    this.obscureText = false,
    this.textInputAction,
    this.suffixIcon,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final IconData icon;
  final String? errorText;
  final bool obscureText;
  final TextInputAction? textInputAction;
  final Widget? suffixIcon;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: AppColors.textPrimary,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          textInputAction: textInputAction,
          autofillHints: obscureText
              ? const [AutofillHints.password]
              : const [AutofillHints.username],
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            color: AppColors.textPrimary,
            fontSize: 14,
          ),
          decoration: InputDecoration(
            hintText: hint,
            errorText: errorText,
            prefixIcon: Icon(icon, color: AppColors.primary),
            suffixIcon: suffixIcon,
            filled: true,
            fillColor: AppColors.background,
            hintStyle: TextStyle(
              fontFamily: FontFamily.montserratRegular,
              color: AppColors.textSecondary.withValues(alpha: 0.65),
              fontSize: 13,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 17,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.secondary),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.6,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.error),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(15),
              borderSide: const BorderSide(color: AppColors.error, width: 1.6),
            ),
          ),
        ),
      ],
    );
  }
}
