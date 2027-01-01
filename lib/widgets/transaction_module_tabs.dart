import 'package:diamax_flutter/providers/permission_provider.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:diamax_flutter/utills/app_permissions.dart';
import 'package:flutter/material.dart';

class TransactionModuleInfo {
  final String id;
  final String label;
  final IconData icon;

  const TransactionModuleInfo({
    required this.id,
    required this.label,
    required this.icon,
  });
}

class TransactionModuleTabs extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<TransactionModuleInfo>? modules;

  const TransactionModuleTabs({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    this.modules,
  });

  static const TransactionModuleInfo stockModule = TransactionModuleInfo(
    id: AppPermissions.moduleStock,
    label: 'Stock',
    icon: Icons.diamond_outlined,
  );
  static const TransactionModuleInfo jewelleryModule = TransactionModuleInfo(
    id: AppPermissions.moduleJewellery,
    label: 'Jewellery',
    icon: Icons.diamond,
  );
  static const TransactionModuleInfo mixModule = TransactionModuleInfo(
    id: AppPermissions.moduleMix,
    label: 'Mix',
    icon: Icons.layers_outlined,
  );
  static const TransactionModuleInfo roughModule = TransactionModuleInfo(
    id: AppPermissions.moduleRough,
    label: 'Rough',
    icon: Icons.grain,
  );

  /// Build module tabs from Can_View flags (Stock / Jewellery / Mix / Rough).
  static List<TransactionModuleInfo> modulesFor({
    required bool stock,
    required bool jewellery,
    required bool mix,
    required bool rough,
  }) {
    return [
      if (stock) stockModule,
      if (jewellery) jewelleryModule,
      if (mix) mixModule,
      if (rough) roughModule,
    ];
  }

  static List<TransactionModuleInfo> get defaultModules => modulesFor(
        stock: AppPermissions.stock,
        jewellery: AppPermissions.jewellery,
        mix: AppPermissions.mix,
        rough: AppPermissions.rough,
      );

  /// Memo Delivery (`/memo`): MemoDelivery + Jewellery/Mix/Rough Memo Delivery.
  static List<TransactionModuleInfo> forMemoDelivery(PermissionProvider p) =>
      modulesFor(
        stock: p.canViewMemoDelivery,
        jewellery: p.canViewJewelleryMemoDelivery,
        mix: p.canViewMixMemoDelivery,
        rough: p.canViewRoughMemoDelivery,
      );

  /// Sale / Invoice Delivery: SaleDelivery + Jewellery/Mix/Rough Sale Delivery.
  static List<TransactionModuleInfo> forSaleDelivery(PermissionProvider p) =>
      modulesFor(
        stock: p.canViewSaleDelivery,
        jewellery: p.canViewJewellerySaleDelivery,
        mix: p.canViewMixSaleDelivery,
        rough: p.canViewRoughSaleDelivery,
      );

  /// Memo Office Delivery: MemoOfficeDelivery + *MemoOfficeDelivery forms.
  static List<TransactionModuleInfo> forMemoOfficeDelivery(
    PermissionProvider p,
  ) =>
      modulesFor(
        stock: p.canViewMemoOfficeDelivery,
        jewellery: p.canViewJewelleryMemoOfficeDelivery,
        mix: p.canViewMixMemoOfficeDelivery,
        rough: p.canViewRoughMemoOfficeDelivery,
      );

  /// Sale Office Delivery: SaleOfficeDelivery + *SaleOfficeDelivery forms.
  static List<TransactionModuleInfo> forSaleOfficeDelivery(
    PermissionProvider p,
  ) =>
      modulesFor(
        stock: p.canViewSaleOfficeDelivery,
        jewellery: p.canViewJewellerySaleOfficeDelivery,
        mix: p.canViewMixSaleOfficeDelivery,
        rough: p.canViewRoughSaleOfficeDelivery,
      );

  /// Memo Return: MemoReturnDelivery + Jewellery/Mix/Rough Memo Return forms.
  static List<TransactionModuleInfo> forMemoReturn(PermissionProvider p) =>
      modulesFor(
        stock: p.canViewMemoReturnDelivery,
        jewellery: p.canViewJewelleryMemoReturnDelivery,
        mix: p.canViewMixMemoReturnDelivery,
        rough: p.canViewRoughMemoReturnDelivery,
      );

  /// Sale / Invoice Return: SaleReturnDelivery + Jewellery/Mix/Rough forms.
  static List<TransactionModuleInfo> forSaleReturn(PermissionProvider p) =>
      modulesFor(
        stock: p.canViewSaleReturnDelivery,
        jewellery: p.canViewJewellerySaleReturnDelivery,
        mix: p.canViewMixSaleReturnDelivery,
        rough: p.canViewRoughSaleReturnDelivery,
      );

  /// Memo Return Office: MemoReturnOfficeDelivery + *MemoReturnOffice forms.
  static List<TransactionModuleInfo> forMemoReturnOffice(
    PermissionProvider p,
  ) =>
      modulesFor(
        stock: p.canViewMemoReturnOfficeDelivery,
        jewellery: p.canViewJewelleryMemoReturnOfficeDelivery,
        mix: p.canViewMixMemoReturnOfficeDelivery,
        rough: p.canViewRoughMemoReturnOfficeDelivery,
      );

  /// Sale Return Office: SaleReturnOfficeDelivery + *SaleReturnOffice forms.
  static List<TransactionModuleInfo> forSaleReturnOffice(
    PermissionProvider p,
  ) =>
      modulesFor(
        stock: p.canViewSaleReturnOfficeDelivery,
        jewellery: p.canViewJewellerySaleReturnOfficeDelivery,
        mix: p.canViewMixSaleReturnOfficeDelivery,
        rough: p.canViewRoughSaleReturnOfficeDelivery,
      );

  @override
  Widget build(BuildContext context) {
    final items = modules ?? defaultModules;
    if (items.isEmpty) return const SizedBox.shrink();

    final safeIndex = selectedIndex.clamp(0, items.length - 1);
    final borderColor = AppColors.secondary.withValues(alpha: 0.85);

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(items.length, (index) {
          final module = items[index];
          final selected = safeIndex == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                if (safeIndex == index) return;
                onSelected(index);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                height: 50,
                margin: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  gradient: selected
                      ? const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
                        )
                      : null,
                  color: selected ? null : const Color(0xFFF5F7FC),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? Colors.transparent : borderColor,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      module.icon,
                      size: 17,
                      color: selected ? Colors.white : AppColors.textPrimary,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        module.label,
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          height: 1.1,
                          color:
                              selected ? Colors.white : AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
