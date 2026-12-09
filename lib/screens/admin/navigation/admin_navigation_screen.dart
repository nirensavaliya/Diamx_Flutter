
import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:diamax_flutter/screens/admin/dashboard/transactions/transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/reports/reports_screen.dart';
import 'package:diamax_flutter/screens/admin/stock/stock_screen.dart';

import '../../../providers/admin_bottom_navigation_proivder.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/global.dart';
import '../dashboard/custom_app_drawer.dart';
import '../dashboard/dashboard_screen.dart';

class AdminNavigationScreen extends StatefulWidget {
  const AdminNavigationScreen({super.key});

  @override
  State<AdminNavigationScreen> createState() =>
      _AdminNavigationScreenState();
}

class _AdminNavigationScreenState extends State<AdminNavigationScreen> {
  late final List<Widget> screens;

  @override
  void initState() {
    super.initState();

    screens = [
      DashboardScreen(
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
        onViewAllTransactions: () {
          context.read<AdminNavigationProvider>().goToTransactions();
        },
      ),
      TransactionsScreen(
        onBackTap: () {
          context.read<AdminNavigationProvider>().goToDashboard();
        },
        onMenuTap:  () =>  _scaffoldKey.currentState?.openDrawer(),
      ),
      StockScreen(
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
      ),
      ReportsScreen(
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
      ),
    ];
  }

  final GlobalKey<ScaffoldState> _scaffoldKey =
  GlobalKey<ScaffoldState>();

  final NotchBottomBarController _notchController =
  NotchBottomBarController(index: 0);

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminNavigationProvider>(
      builder: (context, provider, child) {
        if (_notchController.index != provider.currentIndex) {
          _notchController.jumpTo(provider.currentIndex);
        }

        return Scaffold(
          key: _scaffoldKey,
          extendBody: true,
          backgroundColor: AppColors.background,

          drawer: CustomAppDrawer(
         onLogoutTap:  () => showLogoutDialog(context),
        onItemSelected: (index) {
              provider.changeTab(index);
              _scaffoldKey.currentState?.closeDrawer();
            },
          ),

          body: IndexedStack(index: provider.currentIndex, children: screens),

          bottomNavigationBar: SizedBox(
            height: 100,
            width: double.infinity,
            child: AnimatedNotchBottomBar(
              bottomBarWidth: MediaQuery.of(context).size.width,
              removeMargins: true,
              notchBottomBarController: _notchController,
              color: AppColors.primaryDark,
              notchColor: AppColors.accent,
              notchGradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [AppColors.accent, AppColors.primaryLight],
              ),
              showShadow: false,
              shadowElevation: 12,
              elevation: 8,

              showLabel: true,
              textOverflow: TextOverflow.visible,

              itemLabelStyle: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                color: AppColors.white,
                fontSize: 10.15,
                letterSpacing: -0.1,
              ),

              durationInMilliSeconds: 300,
              bottomBarHeight: 72,
              kIconSize: 24,
              kBottomRadius: 0,
              circleMargin: 8,
              topMargin: 10,

              bottomBarItems:  [
                BottomBarItem(
                  inActiveItem: Icon(
                    Icons.dashboard_outlined,
                    color: Colors.white70,
                  ),
                  activeItem: Icon(
                    Icons.dashboard_rounded,
                    color: AppColors.primaryDark,
                  ),
                  itemLabel: 'Dashboard',
                ),
                BottomBarItem(
                  inActiveItem: Icon(
                    Icons.receipt_long_outlined,
                    color: Colors.white70,
                  ),
                  activeItem: Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primaryDark,
                  ),
                  itemLabel: 'Transactions',
                ),
                BottomBarItem(
                  inActiveItem: Icon(
                    Icons.inventory_2_outlined,
                    color: Colors.white70,
                  ),
                  activeItem: Icon(
                    Icons.inventory_2_rounded,
                    color: AppColors.primaryDark,
                  ),
                  itemLabel: 'Stock',
                ),
                BottomBarItem(
                  inActiveItem: Icon(
                    Icons.bar_chart_outlined,
                    color: Colors.white70,
                  ),
                  activeItem: Icon(
                    Icons.bar_chart_rounded,
                    color: AppColors.primaryDark,
                  ),
                  itemLabel: 'Reports',
                ),
              ],

              onTap: (index) {
                provider.changeTab(index);
              },
            ),
          ),
        );
      },
    );
  }
}
