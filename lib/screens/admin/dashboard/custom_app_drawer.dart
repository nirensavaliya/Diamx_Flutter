
import 'package:flutter/material.dart';

import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/app_images.dart';

class CustomAppDrawer extends StatelessWidget {
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onLogoutTap;

  final String adminName;
  final String adminEmail;

  const CustomAppDrawer({
    super.key,
    required this.onItemSelected,
    this.onLogoutTap,
    this.adminName = 'Admin',
    this.adminEmail = 'admin@example.com',
  });

  static const Color _logoutColor = Color(0xFFE65B54);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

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
            _buildHeader(context),

            const SizedBox(height: 20),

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
                    index: 0,
                    title: 'Memo Delivery',
                    icon: Icons.description_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 1,
                    title: 'Invoice Delivery',
                    icon: Icons.receipt_long_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 2,
                    title: 'Memo Office Delivery',
                    icon: Icons.business_center_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 3,
                    title: 'Invoice Office Delivery',
                    icon: Icons.apartment_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 4,
                    title: 'Jewellery',
                    icon: Icons.diamond_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 5,
                    title: 'Mix Memo',
                    icon: Icons.layers_outlined,
                  ),

                  _menuItem(
                    context,
                    index: 6,
                    title: 'Rough Memo',
                    icon: Icons.grain,
                  ),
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

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding:  EdgeInsets.fromLTRB(18,   MediaQuery.of(context).padding.top + 15, 18, 22),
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

          // Admin Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        adminName,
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

                const SizedBox(height: 7),

                Text(
                  adminEmail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratRegular,
                    fontSize: 10,
                    color: Colors.white.withValues(alpha: 0.78),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
      margin: const EdgeInsets.only(bottom: 10),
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
            height: 50,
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

                  Icon(
                    Icons.chevron_right_rounded,
                    size: 20,
                    color: AppColors.primaryDark.withValues(alpha: 0.65),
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
            // Navigator.pop(context);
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
