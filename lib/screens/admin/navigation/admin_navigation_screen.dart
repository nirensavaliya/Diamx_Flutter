
import 'package:animated_notch_bottom_bar/animated_notch_bottom_bar/animated_notch_bottom_bar.dart';
import 'package:diamax_flutter/utills/app_permissions.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:diamax_flutter/providers/jewellery_transaction_provider.dart';
import 'package:diamax_flutter/routes/app_routes.dart';
import 'package:diamax_flutter/providers/mix_transaction_provider.dart';
import 'package:diamax_flutter/providers/rough_transaction_provider.dart';
import 'package:diamax_flutter/screens/admin/dashboard/transactions/transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/jewellery/jewellery_transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/mix-memo/mix_transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/rough-memo/rough_transactions_screen.dart';
import 'package:diamax_flutter/screens/admin/reports/reports_screen.dart';
import 'package:diamax_flutter/screens/admin/stock/stock_screen.dart';

import '../../../providers/admin_bottom_navigation_proivder.dart';
import '../../../providers/admin_transaction_provider.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/global.dart';
import '../dashboard/custom_app_drawer.dart';
import '../dashboard/dashboard_screen.dart';

enum AdminNavDestination { dashboard, transactions, stock }

class AdminNavigationScreen extends StatefulWidget {
  const AdminNavigationScreen({
    super.key,
    this.initialDestination = AdminNavDestination.dashboard,
  });

  final AdminNavDestination initialDestination;

  @override
  State<AdminNavigationScreen> createState() =>
      _AdminNavigationScreenState();
}

class _AdminNavigationScreenState extends State<AdminNavigationScreen> {
  late final Widget _dashboardScreen;
  late final Widget _transactionsScreen;
  late final Widget _stockScreen;
  late final Widget _reportsScreen;

  @override
  void initState() {
    super.initState();

    _dashboardScreen = DashboardScreen(
      onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
      onViewAllTransactions: () {
        context.read<AdminNavigationProvider>().goToTransactions();
      },
    );
    _transactionsScreen = TransactionsScreen(
      onBackTap: () {
        context.read<AdminNavigationProvider>().goToDashboard();
      },
      onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
    );
    _stockScreen = StockScreen(
      onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
    );
    _reportsScreen = ReportsScreen(
      onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
    );

    if (widget.initialDestination != AdminNavDestination.dashboard) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final provider = context.read<AdminNavigationProvider>();
        if (widget.initialDestination == AdminNavDestination.transactions) {
          provider.goToTransactions();
        } else if (widget.initialDestination == AdminNavDestination.stock) {
          provider.goToStock();
        }
      });
    }
  }

  List<Widget> get _screens => [
        _dashboardScreen,
        if (AppPermissions.hasAnyTransactionModule) _transactionsScreen,
        _stockScreen,
        _reportsScreen,
      ];

  List<BottomBarItem> get _bottomBarItems => [
        BottomBarItem(
          inActiveItem: const Icon(
            Icons.dashboard_outlined,
            color: Colors.white70,
          ),
          activeItem: const Icon(
            Icons.dashboard_rounded,
            color: AppColors.primaryDark,
          ),
          itemLabel: 'Dashboard',
        ),
        if (AppPermissions.hasAnyTransactionModule)
          BottomBarItem(
            inActiveItem: const Icon(
              Icons.receipt_long_outlined,
              color: Colors.white70,
            ),
            activeItem: const Icon(
              Icons.receipt_long_rounded,
              color: AppColors.primaryDark,
            ),
            itemLabel: 'Transactions',
          ),
        BottomBarItem(
          inActiveItem: const Icon(
            Icons.inventory_2_outlined,
            color: Colors.white70,
          ),
          activeItem: const Icon(
            Icons.inventory_2_rounded,
            color: AppColors.primaryDark,
          ),
          itemLabel: 'Stock',
        ),
        BottomBarItem(
          inActiveItem: const Icon(
            Icons.bar_chart_outlined,
            color: Colors.white70,
          ),
          activeItem: const Icon(
            Icons.bar_chart_rounded,
            color: AppColors.primaryDark,
          ),
          itemLabel: 'Reports',
        ),
      ];

  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  final NotchBottomBarController _notchController =
      NotchBottomBarController(index: 0);

  @override
  Widget build(BuildContext context) {
    return Consumer<AdminNavigationProvider>(
      builder: (context, provider, child) {
        provider.ensureValidIndex(notify: false);
        final screens = _screens;
        final barItems = _bottomBarItems;
        final safeIndex = provider.currentIndex.clamp(0, screens.length - 1);

        if (_notchController.index != safeIndex) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (_notchController.index != safeIndex) {
              _notchController.jumpTo(safeIndex);
            }
          });
        }

        return Scaffold(
          key: _scaffoldKey,
          extendBody: true,
          backgroundColor: AppColors.background,

          drawer: CustomAppDrawer(
            onLogoutTap: () => showLogoutDialog(context),
            onItemSelected: (index) {
              _scaffoldKey.currentState?.closeDrawer();

              // Bottom bar: Dashboard, Transactions (optional)
              if (index == 8) {
                provider.goToDashboard();
                return;
              }
              if (index == 7) {
                  context.read<AdminTransactionProvider>().loadMemoSummary(
                    forceRefresh: true,
                  );

                provider.goToTransactions();
                return;
              }

              // Drawer 0-3 delivery screens hain: bottom tab nahi, seedha screen open
              const deliveryRoutes = <int, String>{
                0: AppRoutes.memo,
                1: AppRoutes.invoiceList,
                2: AppRoutes.memoOfficeDelivery,
                3: AppRoutes.invoiceOfficeDelivery,
              };
              final deliveryRoute = deliveryRoutes[index];
              if (deliveryRoute != null) {
                Navigator.pushNamed(context, deliveryRoute);
                return;
              }

              if (index == 9) {
                Navigator.pushNamed(context, AppRoutes.memoReturn);
                return;
              }

              if (index == 10) {
                Navigator.pushNamed(context, AppRoutes.saleReturn);
                return;
              }

              if (index == 11) {
                Navigator.pushNamed(context, AppRoutes.memoReturnOffice);
                return;
              }

              if (index == 12) {
                Navigator.pushNamed(context, AppRoutes.saleReturnOffice);
                return;
              }

              if (index == 4) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => JewelleryTransactionProvider(),
                      child: const JewelleryTransactionsScreen(),
                    ),
                  ),
                );
                return;
              }
              if (index == 5) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => MixTransactionProvider(),
                      child: const MixTransactionsScreen(),
                    ),
                  ),
                );
                return;
              }
              if (index == 6) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChangeNotifierProvider(
                      create: (_) => RoughTransactionProvider(),
                      child: const RoughTransactionsScreen(),
                    ),
                  ),
                );
                return;
              }

            },
          ),

          body: IndexedStack(index: safeIndex, children: screens),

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

              bottomBarItems: barItems,

              onTap: (index) {
                if (index == provider.transactionsIndex &&
                    provider.currentIndex != index) {
                  context.read<AdminTransactionProvider>().loadMemoSummary(
                    forceRefresh: true,
                  );
                }
                provider.changeTab(index);
              },
            ),
          ),
        );
      },
    );
  }
}
