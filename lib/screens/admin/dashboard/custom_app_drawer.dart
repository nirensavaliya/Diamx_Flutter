import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/branch.dart';
import '../../../models/login.dart';
import '../../../providers/branch_session_provider.dart';
import '../../../providers/permission_provider.dart';
import '../../../services/get_stroage_data.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/app_images.dart';
import '../../../utills/app_permissions.dart';
import '../../../utills/app_toast.dart';
import '../../../widgets/app_loader.dart';

class CustomAppDrawer extends StatelessWidget {
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onLogoutTap;

  /// Optional overrides — agar null/empty ho to login data se read hoga.
  final String? adminName;
  final String? adminEmail;

  /// Main/delivery side drawer: Dashboard, Transactions, Stock, Profile.
  /// Admin drawer ka menu is flag ke bina pehle jaisa rehta hai.
  final bool mainMenuOnly;

  const CustomAppDrawer({
    super.key,
    required this.onItemSelected,
    this.onLogoutTap,
    this.adminName,
    this.adminEmail,
    this.mainMenuOnly = false,
  });

  static const Color _logoutColor = Color(0xFFE65B54);

  LoginUser? _readLoginUser() {
    try {
      final raw = GetStorageData.readString(GetStorageData.loginData);
      if (raw == null || raw.toString().isEmpty) return null;
      final decoded = raw is String ? jsonDecode(raw) : raw;
      if (decoded is! Map) return null;
      return LoginResult.fromJson(Map<String, dynamic>.from(decoded)).login;
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final loginUser = _readLoginUser();
    final permissions = context.watch<PermissionProvider>();


    final displayName = (adminName != null && adminName!.trim().isNotEmpty)
        ? adminName!.trim()
        : (loginUser?.fullName.trim().isNotEmpty == true
            ? loginUser!.fullName.trim()
            : (loginUser?.loginName.trim().isNotEmpty == true
                ? loginUser!.loginName.trim()
                : 'Admin'));

    final branchSession = context.watch<BranchSessionProvider>();
    final branchName = branchSession.branchName.isNotEmpty
        ? branchSession.branchName
        : (loginUser?.branchName.trim() ?? '');
    final departmentName = branchSession.departmentName.isNotEmpty
        ? branchSession.departmentName
        : (loginUser?.departmentName.trim() ?? '');
    final yearName = branchSession.yearName.isNotEmpty
        ? branchSession.yearName
        : (loginUser?.yearName.trim() ?? '');
    final companyName = loginUser?.companyName.trim() ?? '';

    final fallbackLine = (adminEmail != null && adminEmail!.trim().isNotEmpty)
        ? adminEmail!.trim()
        : (companyName.isNotEmpty ? companyName : '');

    return Drawer(
      width: (width * 0.82).clamp(280.0, 360.0),
      backgroundColor: AppColors.background,
      elevation: 12,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(
          right: Radius.circular(25),
        ),
      ),
      child: MediaQuery.removePadding(
        context: context,
        removeTop: true,
        child: Column(
          children: [
            _buildHeader(
              context,
              displayName: displayName,
              branchName: branchName,
              departmentName: departmentName,
              yearName: yearName,
              fallbackLine: fallbackLine,
            ),

            const SizedBox(height: 15),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'MAIN MENU',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10,
                    letterSpacing: 1.3,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Scrollable menu section
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                children: [
                  _menuItem(
                    context,
                    index: 8,
                    title: 'Dashboard',
                    icon: Icons.dashboard_outlined,
                  ),
                  if (AppPermissions.hasAnyTransactionModule)
                    _menuItem(
                      context,
                      index: 7,
                      title: 'Transactions',
                      icon: Icons.receipt_long_outlined,
                    ),
                  if (mainMenuOnly) ...[
                    _menuItem(
                      context,
                      index: 13,
                      title: 'Stock',
                      icon: Icons.inventory_2_outlined,
                    ),
                    _menuItem(
                      context,
                      index: 14,
                      title: 'Profile',
                      icon: Icons.person_outline_rounded,
                    ),
                  ],

                  if (!mainMenuOnly && permissions.canAccessMemoDeliveryScreen)
                    _menuItem(
                      context,
                      index: 0,
                      title: 'Memo Delivery',
                      icon: Icons.description_outlined,
                    ),

                  if (!mainMenuOnly && permissions.canAccessSaleDeliveryScreen)
                    _menuItem(
                      context,
                      index: 1,
                      title: 'Invoice Delivery',
                      icon: Icons.receipt_long_outlined,
                    ),

                  if (!mainMenuOnly && permissions.canAccessMemoOfficeDeliveryScreen)
                    _menuItem(
                      context,
                      index: 2,
                      title: 'Memo Office Delivery',
                      icon: Icons.business_center_outlined,
                    ),

                  if (!mainMenuOnly && permissions.canAccessSaleOfficeDeliveryScreen)
                    _menuItem(
                      context,
                      index: 3,
                      title: 'Invoice Office Delivery',
                      icon: Icons.apartment_outlined,
                    ),

                  if (!mainMenuOnly && permissions.hasAnyReturnScreen) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(6, 5, 6, 12),
                      child: Text(
                        'RETURN',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 10,
                          letterSpacing: 1.3,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),

                  if (permissions.canAccessMemoReturnScreen)
                    _menuItem(
                      context,
                      index: 9,
                      title: 'Memo Return Delivery',
                      icon: Icons.assignment_return_outlined,
                    ),

                  if (permissions.canAccessSaleReturnScreen)
                    _menuItem(
                      context,
                      index: 10,
                      title: 'Invoice Return Delivery',
                      icon: Icons.keyboard_return_rounded,
                    ),

                  if (permissions.canAccessMemoReturnOfficeScreen)
                    _menuItem(
                      context,
                      index: 11,
                      title: 'Memo Office Return Delivery',
                      icon: Icons.settings_backup_restore_rounded,
                    ),

                  if (permissions.canAccessSaleReturnOfficeScreen)
                    _menuItem(
                      context,
                      index: 12,
                      title: 'Invoice Office Return Delivery',
                      icon: Icons.restore_page_outlined,
                    ),


                  // if (AppPermissions.jewellery)
                  //   _menuItem(
                  //     context,
                  //     index: 4,
                  //     title: 'Jewellery',
                  //     icon: Icons.diamond_outlined,
                  //   ),
                  //
                  // if (AppPermissions.mix)
                  //   _menuItem(
                  //     context,
                  //     index: 5,
                  //     title: 'Mix Memo',
                  //     icon: Icons.layers_outlined,
                  //   ),

                  // if (AppPermissions.rough)
                  //   _menuItem(
                  //     context,
                  //     index: 6,
                  //     title: 'Rough Memo',
                  //     icon: Icons.grain,
                  //   ),
                  ],
                ],
              ),
            ),

            // Fixed bottom logout section
            _buildFooter(context),
          ],
        ),
      ),
    );
  }

  // HEADER

  Widget _buildHeader(
    BuildContext context, {
    required String displayName,
    required String branchName,
    required String departmentName,
    required String yearName,
    required String fallbackLine,
  }) {
    final showFallback = departmentName.isEmpty &&
        yearName.isEmpty &&
        fallbackLine.isNotEmpty;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        18,
        MediaQuery.of(context).padding.top + 15,
        18,
        22,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primaryDark,
            AppColors.primary,
            AppColors.primaryLight,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(22),
          bottomRight: Radius.circular(22),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // App Logo
          Container(
            height: 58,
            width: 58,
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Image.asset(
              AppImages.imgDiamond,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(width: 14),

          // Admin + login branch / dept / year
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        'ADMIN',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                _branchSelector(
                  context,
                  branchName: branchName.isNotEmpty
                      ? branchName
                      : 'Select Branch',
                ),

                const SizedBox(height: 4),

                _departmentSelector(
                  context,
                  departmentName: departmentName.isNotEmpty
                      ? departmentName
                      : 'Select Department',
                ),

                const SizedBox(height: 4),

                _yearSelector(
                  context,
                  yearName: yearName.isNotEmpty ? yearName : 'Select Year',
                ),

                if (showFallback) ...[
                  const SizedBox(height: 4),
                  Text(
                    fallbackLine,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratRegular,
                      fontSize: 10,
                      color: Colors.white.withValues(alpha: 0.78),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _branchSelector(
    BuildContext context, {
    required String branchName,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openBranchPicker(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(
                Icons.apartment_outlined,
                size: 12,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  branchName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _departmentSelector(
    BuildContext context, {
    required String departmentName,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openDepartmentPicker(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(
                Icons.business_center_outlined,
                size: 12,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  departmentName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _yearSelector(
    BuildContext context, {
    required String yearName,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _openYearPicker(context),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 12,
                color: Colors.white.withValues(alpha: 0.85),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  yearName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.88),
                  ),
                ),
              ),
              Icon(
                Icons.keyboard_arrow_down_rounded,
                size: 16,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openYearPicker(BuildContext context) async {
    final session = context.read<BranchSessionProvider>();
    session.reloadFromStorage();
    final years = session.yearsForPicker();
    if (years.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'No years found',
        isSuccess: false,
      );
      return;
    }

    final selected = await showModalBottomSheet<LoginYear>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Year (${years.length})',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: years.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final year = years[index];
                      final isSelected = year.id == session.yearId;
                      final range = [
                        year.fromDate.trim(),
                        year.toDate.trim(),
                      ].where((v) => v.isNotEmpty).join(' - ');
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          year.yearName.trim().isNotEmpty
                              ? year.yearName.trim()
                              : '${year.id}',
                          style: TextStyle(
                            fontFamily: isSelected
                                ? FontFamily.montserratSemiBold
                                : FontFamily.montserratMedium,
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: range.isEmpty
                            ? null
                            : Text(
                                range,
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratRegular,
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () => Navigator.pop(sheetContext, year),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !context.mounted) return;
    if (selected.id == session.yearId) return;

    final changed = await session.changeYear(selected);
    if (!context.mounted) return;
    Utils().showToast(
      context: context,
      title: changed ? 'Success' : 'Error',
      message: changed
          ? 'Year changed to ${selected.yearName}'
          : 'Unable to change year',
      isSuccess: changed,
    );
  }

  Future<void> _openDepartmentPicker(BuildContext context) async {
    final session = context.read<BranchSessionProvider>();
    session.reloadFromStorage();
    final departments = session.departmentsForPicker();
    if (departments.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: 'No departments found',
        isSuccess: false,
      );
      return;
    }

    final selected = await showModalBottomSheet<LoginDepartment>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Department (${departments.length})',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.7,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: departments.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final department = departments[index];
                      final isSelected =
                          department.departmentId == session.departmentId;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          department.departmentName.trim().isNotEmpty
                              ? department.departmentName.trim()
                              : department.deptCode,
                          style: TextStyle(
                            fontFamily: isSelected
                                ? FontFamily.montserratSemiBold
                                : FontFamily.montserratMedium,
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        subtitle: department.deptCode.trim().isEmpty
                            ? null
                            : Text(
                                department.deptCode,
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratRegular,
                                  color: AppColors.textSecondary,
                                  fontSize: 11,
                                ),
                              ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () => Navigator.pop(sheetContext, department),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !context.mounted) return;
    if (selected.departmentId == session.departmentId) return;

    final changed = await session.changeDepartment(selected);
    if (!context.mounted) return;
    Utils().showToast(
      context: context,
      title: changed ? 'Success' : 'Error',
      message: changed
          ? 'Department changed to ${selected.departmentName}'
          : 'Unable to change department',
      isSuccess: changed,
    );
  }

  Future<void> _openBranchPicker(BuildContext context) async {
    final session = context.read<BranchSessionProvider>();
    AppLoader.show(context, message: 'Loading branches...');
    try {
      await session.loadBranches();
    } finally {
      AppLoader.hide();
    }
    if (!context.mounted) return;

    if (session.branches.isEmpty) {
      Utils().showToast(
        context: context,
        title: 'Error',
        message: session.error ?? 'No branches found',
        isSuccess: false,
      );
      return;
    }

    final selected = await showModalBottomSheet<Branch>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Select Branch',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 10),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.of(sheetContext).size.height * 0.5,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: session.branches.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (_, index) {
                      final branch = session.branches[index];
                      final isSelected = branch.ledgerId == session.branchId;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          branch.displayName,
                          style: TextStyle(
                            fontFamily: isSelected
                                ? FontFamily.montserratSemiBold
                                : FontFamily.montserratMedium,
                            color: AppColors.textPrimary,
                            fontSize: 13,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () => Navigator.pop(sheetContext, branch),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );

    if (selected == null || !context.mounted) return;
    if (selected.ledgerId == session.branchId) return;

    var password = session.savedPassword;
    if (password.isEmpty) {
      password = await showDialog<String>(
            context: context,
            builder: (_) => const _BranchPasswordDialog(),
          ) ??
          '';
      if (password.isEmpty || !context.mounted) return;
    }

    final permissions = context.read<PermissionProvider>();
    AppLoader.show(context, message: 'Changing branch...');
    String? error;
    try {
      error = await session.changeBranch(selected, password: password);
      if (error == null) permissions.reloadFromStorage();
    } finally {
      AppLoader.hide();
    }
    if (!context.mounted) return;
    Utils().showToast(
      context: context,
      title: error == null ? 'Success' : 'Error',
      message: error ?? 'Branch changed to ${selected.displayName}',
      isSuccess: error == null,
    );
  }

  // MENU ITEM

  Widget _menuItem(
    BuildContext context, {
    required int index,
    required String title,
    required IconData icon,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppColors.secondary.withValues(alpha: 0.65),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.035),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onItemSelected(index);
          },
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 19,
                    color: AppColors.primaryDark,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 12,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // FOOTER

  Widget _buildFooter(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: AppColors.secondary.withValues(alpha: 0.7),
          ),
        ),
      ),
      child: _logoutTile(context),
    );
  }

  // LOGOUT

  Widget _logoutTile(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: _logoutColor.withValues(alpha: 0.35),
          width: 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.035),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(13),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            onLogoutTap?.call();
          },
          borderRadius: BorderRadius.circular(13),
          child: SizedBox(
            height: 50,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Row(
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    color: _logoutColor,
                    size: 19,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 12,
                        color: _logoutColor,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: _logoutColor,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Asks for the password once when it was not saved at login.
class _BranchPasswordDialog extends StatefulWidget {
  const _BranchPasswordDialog();

  @override
  State<_BranchPasswordDialog> createState() => _BranchPasswordDialogState();
}

class _BranchPasswordDialogState extends State<_BranchPasswordDialog> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (_controller.text.isEmpty) return;
    Navigator.pop(context, _controller.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        'Enter Password',
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          color: AppColors.textPrimary,
          fontSize: 16,
        ),
      ),
      content: TextField(
        controller: _controller,
        obscureText: true,
        autofocus: true,
        onSubmitted: (_) => _submit(),
        decoration: const InputDecoration(
          hintText: 'Your login password',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Continue'),
        ),
      ],
    );
  }
}
