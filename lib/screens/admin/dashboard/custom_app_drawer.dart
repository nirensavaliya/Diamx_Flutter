
import 'package:flutter/material.dart';

import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/app_images.dart';

class CustomAppDrawer extends StatelessWidget {
  final ValueChanged<int> onItemSelected;
  final VoidCallback? onLogoutTap;

  const CustomAppDrawer({
    super.key,
    required this.onItemSelected,
    this.onLogoutTap,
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
      child: Column(
        children: [
          _buildHeader(),

          const SizedBox(height: 10),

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

          const SizedBox(height: 10),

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
              ],
            ),
          ),

          _buildFooter(context),
        ],
      ),
    );
  }

  // HEADER


  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      height: 96,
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
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Background diamond decoration
          Positioned(
            right: -18,
            top: -20,
            child: Icon(
              Icons.diamond_outlined,
              size: 120,
              color: AppColors.white.withValues(alpha: 0.08),
            ),
          ),

          // Header content
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 25, 20, 0),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.white.withValues(alpha: 0.14),
                    ),
                  ),
                  padding: const EdgeInsets.all(9),
                  child: Image.asset(
                    AppImages.imgDiamond,
                    fit: BoxFit.contain,
                  ),
                ),

                const SizedBox(width: 13),

                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DIAMAX',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          color: AppColors.white,
                          fontSize: 19,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'Diamond Management',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratRegular,
                          color: AppColors.white.withValues(alpha: 0.75),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }


  // MENU ITEM - SETTINGS TILE CARD DESIGN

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
        borderRadius: BorderRadius.circular(12),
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
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onItemSelected(index);
          },
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 42,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  Icon(
                    icon,
                    size: 17,
                    color: AppColors.primaryDark,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 11.5,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),

                  Icon(
                    Icons.chevron_right_rounded,
                    size: 19,
                    color: AppColors.primaryDark,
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
      padding: const EdgeInsets.fromLTRB(15, 12, 15, 10),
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
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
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
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            Navigator.pop(context);
            onLogoutTap?.call();
          },
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 11),
              child: Row(
                children: [
                  const Icon(
                    Icons.logout_rounded,
                    color: _logoutColor,
                    size: 17,
                  ),

                  const SizedBox(width: 10),

                  Expanded(
                    child: Text(
                      'Logout',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 11.5,
                        color: _logoutColor,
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
}
