import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/admin_transaction_provider.dart';
import '../../utills/app_colors.dart';
import '../../utills/global.dart';
import '../admin/dashboard/custom_app_drawer.dart';
import '../admin/dashboard/transactions/transactions_screen.dart';
import '../admin/stock/stock_screen.dart';
import '../home/home_screen.dart';
import '../profile/profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  void _openTransactions() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider(
          create: (_) => AdminTransactionProvider()..loadMemoSummary(forceRefresh: true),
          child: const TransactionsScreen(showBack: true),
        ),
      ),
    );
  }

  void _openStock() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const StockScreen(showBack: true),
      ),
    );
  }

  void _openProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const Scaffold(body: ProfileScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: CustomAppDrawer(
        mainMenuOnly: true,
        onLogoutTap: () => showLogoutDialog(context),
        onItemSelected: (index) {
          if (index == 8) {
            return;
          }
          if (index == 7) {
            _openTransactions();
            return;
          }
          if (index == 13) {
            _openStock();
            return;
          }
          if (index == 14) {
            _openProfile();
          }
        },
      ),
      body: HomeScreen(
        onMenuTap: () => _scaffoldKey.currentState?.openDrawer(),
        onProfileTap: _openProfile,
      ),
    );
  }
}
