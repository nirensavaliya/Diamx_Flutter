import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../providers/jewellery_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';

/// Jewellery stock filter form shown when the Jewellery tab is selected
/// in [StockScreen]. Uses our app's navy/gold design system.
class JewelleryStockFilterView extends StatelessWidget {
  const JewelleryStockFilterView({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JewelleryStockProvider>();

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        _buildHeader(context, p),
        const SizedBox(height: 14),

        // Promotional Item
        _buildSelectorCard(
          context,
          title: 'Promotional Item',
          hint: 'Select promotional items',
          selected: p.promotional,
          onTap: () => _openMultiSelectDialog(
            context,
            title: 'Promotional Item',
            options: JewelleryStockProvider.promotionalOptions,
            initialSelected: p.promotional,
            onDone: p.setPromotional,
          ),
        ),
        const SizedBox(height: 10),

        // Category
        _buildSelectorCard(
          context,
          title: 'Category',
          hint: 'Select category (Ring, Chain, Bracelet...)',
          selected: p.categories,
          onTap: () => _openMultiSelectDialog(
            context,
            title: 'Category',
            options: JewelleryStockProvider.categoryOptions,
            initialSelected: p.categories,
            onDone: p.setCategories,
          ),
        ),

        // Subcategory — only visible after at least one Category is selected
        if (p.categories.isNotEmpty) ...[
          const SizedBox(height: 10),
          _buildSelectorCard(
            context,
            title: 'Subcategory',
            hint: 'Select subcategory',
            selected: p.subcategories,
            onTap: () => _openMultiSelectDialog(
              context,
              title: 'Subcategory',
              options: p.availableSubcategories,
              initialSelected: p.subcategories,
              onDone: p.setSubcategories,
            ),
          ),
        ],
        const SizedBox(height: 10),

        // Shape
        _buildShapeCard(p),
        const SizedBox(height: 10),

        // Metal
        _buildSelectorCard(
          context,
          title: 'Metal',
          hint: 'Select metal (G10K W, G14K Y...)',
          selected: p.metals,
          onTap: () => _openMultiSelectDialog(
            context,
            title: 'Select Metal',
            options: JewelleryStockProvider.metalOptions,
            initialSelected: p.metals,
            onDone: p.setMetals,
          ),
        ),
        const SizedBox(height: 10),

        // Status
        _buildStatusCard(p),
        const SizedBox(height: 10),

        // Price $
        _buildRangeCard(
          title: 'Price \$',
          values: p.priceRange,
          min: 0,
          max: JewelleryStockProvider.priceMax,
          onChanged: p.setPriceRange,
          formatValue: (v) => v.toStringAsFixed(2),
        ),
        const SizedBox(height: 10),

        // Diamond Weight
        _buildRangeCard(
          title: 'Diamond Weight',
          values: p.weightRange,
          min: 0,
          max: JewelleryStockProvider.weightMax,
          onChanged: p.setWeightRange,
          formatValue: (v) => v.toStringAsFixed(2),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Header: Filter By + Sort By + Clear All
  // -------------------------------------------------------------------------

  Widget _buildHeader(BuildContext context, JewelleryStockProvider p) {
    return Column(
      children: [
        Row(
          children: [
            Text(
              'Filter By',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 15,
                color: AppColors.text,
              ),
            ),
            const Spacer(),
            Text(
              'Sort By',
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              height: 34,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.border),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: p.sortBy,
                  isDense: true,
                  icon: const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: AppColors.navy,
                  ),
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    fontSize: 11,
                    color: AppColors.text,
                  ),
                  items: JewelleryStockProvider.sortOptions
                      .map(
                        (opt) => DropdownMenuItem<String>(
                          value: opt,
                          child: Text(opt),
                        ),
                      )
                      .toList(),
                  onChanged: (val) {
                    if (val != null) p.setSortBy(val);
                  },
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: InkWell(
            onTap: p.resetFilters,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.cancel_outlined,
                    size: 16,
                    color: AppColors.navy,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Clear All',
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      fontSize: 11,
                      color: AppColors.navy,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Tappable Multi-Select Card (Promotional Item, Category, Subcategory, Metal)
  // -------------------------------------------------------------------------

  Widget _buildSelectorCard(
    BuildContext context, {
    required String title,
    required String hint,
    required Set<String> selected,
    required VoidCallback onTap,
  }) {
    final hasSelection = selected.isNotEmpty;

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(13),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(13),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: hasSelection ? AppColors.primary : AppColors.border,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratSemiBold,
                        fontSize: 13,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  if (hasSelection) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${selected.length}',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 10,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: AppColors.navy,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              if (!hasSelection)
                Text(
                  hint,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratRegular,
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                )
              else
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: selected
                      .map(
                        (item) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.navy.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item,
                            style: TextStyle(
                              fontFamily: FontFamily.montserratSemiBold,
                              fontSize: 10.5,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Shape Card
  // -------------------------------------------------------------------------

  Widget _buildShapeCard(JewelleryStockProvider p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Shape',
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 70,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: JewelleryStockProvider.shapeOptions.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) {
                final shape = JewelleryStockProvider.shapeOptions[index];
                final isSelected = p.shapes.contains(shape);

                return GestureDetector(
                  onTap: () => p.toggleShape(shape),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 62,
                    decoration: BoxDecoration(
                      gradient: isSelected
                          ? const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
                            )
                          : null,
                      color: isSelected ? null : AppColors.background,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.diamond_outlined,
                          size: 24,
                          color: isSelected ? Colors.white : AppColors.navy,
                        ),
                        const SizedBox(height: 5),
                        Text(
                          shape,
                          style: TextStyle(
                            fontFamily: FontFamily.montserratBold,
                            fontSize: 10,
                            color: isSelected
                                ? Colors.white
                                : AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Status Card (Available, On Memo)
  // -------------------------------------------------------------------------

  Widget _buildStatusCard(JewelleryStockProvider p) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Status',
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: JewelleryStockProvider.statusOptions.map((status) {
              final isSelected = p.statuses.contains(status);
              return GestureDetector(
                onTap: () => p.toggleStatus(status),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    gradient: isSelected
                        ? const LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
                          )
                        : null,
                    color: isSelected ? null : AppColors.background,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isSelected
                          ? Colors.transparent
                          : AppColors.border,
                    ),
                  ),
                  child: Text(
                    status,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      fontSize: 11.5,
                      color: isSelected ? Colors.white : AppColors.text,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Range Slider Card (Price $, Diamond Weight)
  // -------------------------------------------------------------------------

  Widget _buildRangeCard({
    required String title,
    required RangeValues values,
    required double min,
    required double max,
    required ValueChanged<RangeValues> onChanged,
    required String Function(double) formatValue,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: AppColors.navy,
              inactiveTrackColor: AppColors.border,
              thumbColor: const Color(0xFFBC8427),
              overlayColor: const Color(0xFFDDAE55).withValues(alpha: 0.2),
              trackHeight: 3,
            ),
            child: RangeSlider(
              values: values,
              min: min,
              max: max,
              onChanged: onChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  formatValue(values.start),
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    fontSize: 11.5,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  formatValue(values.end),
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    fontSize: 11.5,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Multi-Select Dialog (Select All + Checkboxes + Cancel / Done)
  // -------------------------------------------------------------------------

  Future<void> _openMultiSelectDialog(
    BuildContext context, {
    required String title,
    required List<String> options,
    required Set<String> initialSelected,
    required ValueChanged<Set<String>> onDone,
  }) async {
    final temp = Set<String>.from(initialSelected);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setState) {
            final allSelected =
                options.isNotEmpty && temp.length == options.length;

            return Dialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 460),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Title header
                    Container(
                      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Text(
                        title,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 15,
                          color: AppColors.navy,
                        ),
                      ),
                    ),

                    // Select All row
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (allSelected) {
                            temp.clear();
                          } else {
                            temp
                              ..clear()
                              ..addAll(options);
                          }
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        child: Row(
                          children: [
                            Checkbox(
                              value: allSelected,
                              activeColor: AppColors.navy,
                              onChanged: (_) {
                                setState(() {
                                  if (allSelected) {
                                    temp.clear();
                                  } else {
                                    temp
                                      ..clear()
                                      ..addAll(options);
                                  }
                                });
                              },
                            ),
                            Text(
                              'Select All',
                              style: TextStyle(
                                fontFamily: FontFamily.montserratBold,
                                fontSize: 13,
                                color: AppColors.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Divider(height: 1, color: AppColors.border),

                    // Scrollable options
                    Flexible(
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: options.length,
                        itemBuilder: (_, index) {
                          final item = options[index];
                          final checked = temp.contains(item);
                          return InkWell(
                            onTap: () {
                              setState(() {
                                if (checked) {
                                  temp.remove(item);
                                } else {
                                  temp.add(item);
                                }
                              });
                            },
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 2,
                              ),
                              child: Row(
                                children: [
                                  Checkbox(
                                    value: checked,
                                    activeColor: AppColors.navy,
                                    onChanged: (_) {
                                      setState(() {
                                        if (checked) {
                                          temp.remove(item);
                                        } else {
                                          temp.add(item);
                                        }
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      item,
                                      style: TextStyle(
                                        fontFamily: FontFamily.montserratMedium,
                                        fontSize: 12.5,
                                        color: AppColors.text,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    // Cancel / Done footer
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                      decoration: const BoxDecoration(
                        border: Border(
                          top: BorderSide(color: AppColors.border),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.text,
                                side: const BorderSide(color: AppColors.border),
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratSemiBold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.navy,
                                foregroundColor: Colors.white,
                                minimumSize: const Size.fromHeight(44),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Done',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratBold,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed == true) {
      onDone(temp);
    }
  }
}
