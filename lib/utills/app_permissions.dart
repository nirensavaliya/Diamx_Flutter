class TxnTab {
  final String id;
  final String label;

  const TxnTab({required this.id, required this.label});
}

class AppPermissions {
  AppPermissions._();

  // ── Module (category) flags ──────────────────────────────────────────────
  static bool stock = true;
  static bool jewellery = true;
  static bool mix = true;
  static bool rough = true;

  // ── Stock type tabs ──────────────────────────────────────────────────────
  static bool stockSale = true;
  static bool stockMemo = true;
  static bool stockHold = true;

  // ── Jewellery type tabs ──────────────────────────────────────────────────
  static bool jewelleryMemo = true;
  static bool jewellerySale = true;
  static bool jewelleryHold = true;

  // ── Mix type tabs ────────────────────────────────────────────────────────
  static bool mixMemo = true;
  static bool mixSale = true;

  // ── Rough type tabs ──────────────────────────────────────────────────────
  static bool roughMemo = true;
  static bool roughSale = true;

  // ── Module ids ───────────────────────────────────────────────────────────
  static const String moduleStock = 'stock';
  static const String moduleJewellery = 'jewellery';
  static const String moduleMix = 'mix';
  static const String moduleRough = 'rough';

  // ── Type tab ids ─────────────────────────────────────────────────────────
  static const String tabSale = 'sale';
  static const String tabMemo = 'memo';
  static const String tabHold = 'hold';

  static List<String> get enabledTransactionModules => [
        if (stock) moduleStock,
        if (jewellery) moduleJewellery,
        if (mix) moduleMix,
        if (rough) moduleRough,
      ];

  /// Koi bhi transaction module on hai to bottom bar / drawer me Transactions dikhao.
  static bool get hasAnyTransactionModule =>
      enabledTransactionModules.isNotEmpty;

  static List<TxnTab> get stockTabs => [
        if (stock && stockSale) const TxnTab(id: tabSale, label: 'Sales'),
        if (stock && stockMemo) const TxnTab(id: tabMemo, label: 'Memo'),
        if (stock && stockHold) const TxnTab(id: tabHold, label: 'Hold'),
      ];

  static List<TxnTab> get jewelleryTabs => [
        if (jewellery && jewelleryMemo)
          const TxnTab(id: tabMemo, label: 'Memo'),
        if (jewellery && jewellerySale)
          const TxnTab(id: tabSale, label: 'Sale'),
        if (jewellery && jewelleryHold)
          const TxnTab(id: tabHold, label: 'Hold'),
      ];

  static List<TxnTab> get mixTabs => [
        if (mix && mixMemo) const TxnTab(id: tabMemo, label: 'Memo'),
        if (mix && mixSale) const TxnTab(id: tabSale, label: 'Sale Invoice'),
      ];

  static List<TxnTab> get roughTabs => [
        if (rough && roughMemo) const TxnTab(id: tabMemo, label: 'Memo'),
        if (rough && roughSale) const TxnTab(id: tabSale, label: 'Sale'),
      ];

  static List<TxnTab> tabsForModule(String moduleId) {
    switch (moduleId) {
      case moduleJewellery:
        return jewelleryTabs;
      case moduleMix:
        return mixTabs;
      case moduleRough:
        return roughTabs;
      case moduleStock:
        return stockTabs;
      default:
        return const [];
    }
  }

  /// Filter sheet slot: sale=0, memo=1, hold=2
  static int filterSlotForTabId(String tabId) {
    switch (tabId) {
      case tabMemo:
        return 1;
      case tabHold:
        return 2;
      case tabSale:
      default:
        return 0;
    }
  }
}
