import 'package:diamax_flutter/utills/app_permissions.dart';
import 'package:flutter/material.dart';

class AdminNavigationProvider extends ChangeNotifier {
  int _currentIndex = 0;

  int get currentIndex => _currentIndex;

  bool get showTransactions => AppPermissions.hasAnyTransactionModule;

  int get tabCount => showTransactions ? 4 : 3;

  int get dashboardIndex => 0;

  int get transactionsIndex => showTransactions ? 1 : -1;

  int get stockIndex => showTransactions ? 2 : 1;

  int get reportsIndex => showTransactions ? 3 : 2;

  void changeTab(int index) {
    if (index < 0 || index >= tabCount) return;
    if (_currentIndex == index) return;

    _currentIndex = index;
    notifyListeners();
  }

  void goToDashboard() => changeTab(dashboardIndex);

  void goToTransactions() {
    if (!showTransactions) return;
    changeTab(transactionsIndex);
  }

  void goToStock() => changeTab(stockIndex);

  void goToReports() => changeTab(reportsIndex);

  /// Permission change / tab hide ke baad invalid index safe rakho.
  /// [notify] false rakho jab build ke andar call ho.
  void ensureValidIndex({bool notify = true}) {
    if (_currentIndex >= tabCount) {
      _currentIndex = 0;
      if (notify) notifyListeners();
    }
  }
}
