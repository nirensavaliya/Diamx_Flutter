import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../constant/service/jewellery_master_service.dart';
import '../../../../providers/jewellery_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';

/// Jewellery stock filter form shown when the Jewellery tab is selected
/// in [StockScreen]. Uses our app's navy/gold design system.
class JewelleryStockFilterView extends StatefulWidget {
  const JewelleryStockFilterView({super.key});

  @override
  State<JewelleryStockFilterView> createState() =>
      _JewelleryStockFilterViewState();
}

class _JewelleryStockFilterViewState extends State<JewelleryStockFilterView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<JewelleryStockProvider>().loadMasters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<JewelleryStockProvider>();

    return ListView(
      physics: const ClampingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        _buildHeader(context, p),
        const SizedBox(height: 0),
        // if (p.isLoadingMasters) ...[
        //   const LinearProgressIndicator(color: AppColors.navy),
        //   const SizedBox(height: 10),
        // ],
        // if (p.mastersError != null) ...[
        //   _buildError(p.mastersError!, () => p.loadMasters(force: true)),
        //   const SizedBox(height: 10),
        // ],

        _buildTextField('Jewellery No / Vendor Stock', p.jewelleryNoController),
        const SizedBox(height: 10),
        _buildTextField('Style No', p.styleNoController),
        const SizedBox(height: 10),

        _dropdown('Product Type', p.productTypeOptions, p.productTypes,
                (v) => p.setSelection(p.productTypes, v)),
        _dropdown('Jewellery For', p.jewelleryForOptions, p.jewelleryFor,
                (v) => p.setSelection(p.jewelleryFor, v)),
        _dropdown('Type', p.typeOptions, p.types, p.setTypes),
        _dropdown(
          'Sub Type',
          p.subTypeOptions,
          p.subTypes,
              (v) => p.setSelection(p.subTypes, v),
          hint: p.types.isEmpty
              ? 'Select Type first'
              : p.isLoadingSubTypes
              ? 'Loading...'
              : p.subTypeOptions.isEmpty
              ? 'No Sub Type found'
              : 'Select Sub Type',
        ),
        if (p.subTypeError != null) ...[
          _buildError(p.subTypeError!, p.retrySubTypes),
          const SizedBox(height: 10),
        ],
        _dropdown('Category', p.categoryOptions, p.categories,
                (v) => p.setSelection(p.categories, v)),
        _dropdown('Metal', p.metalOptions, p.metals,
                (v) => p.setSelection(p.metals, v)),
        _dropdown('Branch', p.branchOptions, p.branches,
                (v) => p.setSelection(p.branches, v)),

        _buildRangeCard(
          title: 'Metal Wt',
          values: p.metalWtRange,
          min: 0,
          max: JewelleryStockProvider.metalWtMax,
          onChanged: p.setMetalWtRange,
          formatValue: (v) => v.toStringAsFixed(2),
        ),
        const SizedBox(height: 10),
        _buildRangeCard(
          title: 'Diamond Wt',
          values: p.diamondWtRange,
          min: 0,
          max: JewelleryStockProvider.diamondWtMax,
          onChanged: p.setDiamondWtRange,
          formatValue: (v) => v.toStringAsFixed(2),
        ),
        const SizedBox(height: 10),
        _buildUploadedOn(context, p),
        const SizedBox(height: 10),
        _buildStatusCard(p),
        const SizedBox(height: 10),
        _buildWebStatusCard(p),
      ],
    );
  }

  Widget _dropdown(
      String title,
      List<FilterOption> options,
      Set<String> selected,
      ValueChanged<Set<String>> onDone, {
        String? hint,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _buildSelectorCard(
        context,
        title: title,
        hint: hint ?? 'Select $title',
        selected: options
            .where((o) => selected.contains(o.id))
            .map((o) => o.name)
            .toList(),
        onTap: () {
          if (options.isEmpty) return;
          _openMultiSelectDialog(
            context,
            title: title,
            options: options,
            initialSelected: selected,
            onDone: onDone,
          );
        },
      ),
    );
  }

  Widget _buildError(String message, VoidCallback onRetry) {
    return Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: Colors.red, fontSize: 12),
          ),
        ),
        TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Text fields, Uploaded On
  // -------------------------------------------------------------------------

  Widget _buildCard(String title, Widget child) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: FontFamily.montserratRegular,
        fontSize: 11,
        color: AppColors.textSecondary,
      ),
      isDense: true,
      filled: true,
      fillColor: AppColors.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.primary),
    );
  }

  Widget _buildTextField(String title, TextEditingController controller) {
    return _buildCard(
      title,
      TextField(
        controller: controller,
        style: TextStyle(
          fontFamily: FontFamily.montserratMedium,
          fontSize: 12.5,
          color: AppColors.text,
        ),
        decoration: _decoration('Enter $title'),
      ),
    );
  }

  Widget _buildUploadedOn(BuildContext context, JewelleryStockProvider p) {
    Widget dateBox(
        String hint,
        DateTime? value,
        ValueChanged<DateTime> onPicked,
        ) {
      final text = value == null
          ? hint
          : '${value.day.toString().padLeft(2, '0')}/'
          '${value.month.toString().padLeft(2, '0')}/${value.year}';

      return Expanded(
        child: OutlinedButton.icon(
          onPressed: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: value ?? DateTime.now(),
              firstDate: DateTime(2000),
              lastDate: DateTime(2100),
            );
            if (date != null) onPicked(date);
          },
          icon: const Icon(Icons.calendar_today_outlined, size: 15),
          label: Text(text, style: const TextStyle(fontSize: 11.5)),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.border),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
    }

    return _buildCard(
      'Uploaded On',
      Row(
        children: [
          dateBox('From Date', p.uploadedFrom, p.setUploadedFrom),
          const SizedBox(width: 10),
          dateBox('To Date', p.uploadedTo, p.setUploadedTo),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Web Online / Offline (ek row mein)
  // -------------------------------------------------------------------------

  Widget _buildWebStatusCard(JewelleryStockProvider p) {
    Widget radio(String label) {
      final isSelected = p.webStatus == label;
      return Expanded(
        child: InkWell(
          onTap: () => p.toggleWebStatus(label),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  size: 20,
                  color: isSelected ? const Color(0xFFBC8427) : AppColors.navy,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontFamily: FontFamily.montserratSemiBold,
                      fontSize: 11.5,
                      color: AppColors.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildCard(
      'Web Online / Offline',
      // Material: ripple white card ke upar dikhe
      Material(
        type: MaterialType.transparency,
        child: Row(children: [radio('Web Online'), radio('Web Offline')]),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Status Card
  // -------------------------------------------------------------------------

  Widget _buildStatusCard(JewelleryStockProvider p) {
    Widget chip(String label, bool isSelected, VoidCallback onTap) {
      return GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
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
              color: isSelected ? Colors.transparent : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratSemiBold,
              fontSize: 11.5,
              color: isSelected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      );
    }

    return _buildCard(
      'Status',
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          chip(
            'All',
            p.statuses.length == JewelleryStockProvider.statusOptions.length,
            p.toggleAllStatuses,
          ),
          for (final status in JewelleryStockProvider.statusOptions)
            chip(
              status,
              p.statuses.contains(status),
                  () => p.toggleStatus(status),
            ),
        ],
      ),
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
        required List<String> selected,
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
  // Range Slider Card (Metal Wt, Diamond Wt)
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
        required List<FilterOption> options,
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
                options.isNotEmpty && options.every((o) => temp.contains(o.id));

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
                              ..addAll(options.map((o) => o.id));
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
                                      ..addAll(options.map((o) => o.id));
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
                          final checked = temp.contains(item.id);
                          return InkWell(
                            onTap: () {
                              setState(() {
                                if (checked) {
                                  temp.remove(item.id);
                                } else {
                                  temp.add(item.id);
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
                                          temp.remove(item.id);
                                        } else {
                                          temp.add(item.id);
                                        }
                                      });
                                    },
                                  ),
                                  Expanded(
                                    child: Text(
                                      item.name,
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