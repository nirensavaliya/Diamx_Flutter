import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../constant/service/jewellery_master_service.dart' show FilterOption;
import '../../../../providers/mix_stock_provider.dart';
import '../../../../utills/app_colors.dart';
import '../../../../utills/app_font.dart';

/// Mix stock filter form, [StockScreen] ke Mix tab mein.
class MixStockFilterView extends StatefulWidget {
  const MixStockFilterView({super.key});

  @override
  State<MixStockFilterView> createState() => _MixStockFilterViewState();
}

class _MixStockFilterViewState extends State<MixStockFilterView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MixStockProvider>().loadMasters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MixStockProvider>();

    Widget master(String title, String key) => _dropdown(
      title,
      p.masterOptions[key] ?? const [],
      p.masterSelected[key] ?? <String>{},
          (v) => p.setMaster(key, v),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      children: [
        // if (p.isLoading) ...[
        //   const LinearProgressIndicator(color: AppColors.navy),
        //   const SizedBox(height: 10),
        // ],
        // if (p.error != null) ...[
        //   _buildError(p.error!, () => p.loadMasters(force: true)),
        //   const SizedBox(height: 10),
        // ],
        _dropdown('Branch', p.branchOptions, p.branches,
                (v) => p.setSelection(p.branches, v)),
        _dropdown('Shape', p.shapeOptions, p.shapes, p.setShapes),
        master('Color', 'color'),
        _dropdown(
          'Size',
          p.sizeOptions,
          p.sizes,
          p.setSizes,
          hint: p.shapes.isEmpty
              ? 'Select Shape first'
              : p.isLoadingSizes
              ? 'Loading...'
              : p.sizeOptions.isEmpty
              ? 'No Size found'
              : 'Select Size',
        ),
        if (p.sizeError != null) ...[
          _buildError(p.sizeError!, p.loadSizes),
          const SizedBox(height: 10),
        ],
        _buildPacketNo(p.packetNoController),
        master('Shade', 'shade'),
        master('Quality', 'quality'),
        master('M Cut', 'mcut'),
        master('M Category', 'mcategory'),
        _dropdown('Location', p.locationOptions, p.locations,
                (v) => p.setSelection(p.locations, v)),
        _dropdown('Department', p.departmentOptions, p.departments,
                (v) => p.setSelection(p.departments, v)),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildSingle(
                'Pricing',
                p.pricing,
                MixStockProvider.pricingOptions,
                p.setPricing,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildSingle(
                'Status',
                p.status,
                p.statusOptions,
                p.setStatus,
              ),
            ),
          ],
        ),
      ],
    );
  }

  BoxDecoration get _cardDecoration => BoxDecoration(
    color: Colors.white,
    borderRadius: BorderRadius.circular(13),
    border: Border.all(color: AppColors.border),
  );

  TextStyle get _titleStyle => TextStyle(
    fontFamily: FontFamily.montserratSemiBold,
    fontSize: 13,
    color: AppColors.text,
  );

  Widget _buildPacketNo(TextEditingController controller) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Packet No', style: _titleStyle),
          TextField(
            controller: controller,
            style: const TextStyle(fontSize: 13, color: AppColors.text),
            decoration: const InputDecoration(
              hintText: 'Enter Packet No',
              hintStyle: TextStyle(fontSize: 11),
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 10),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSingle(
      String title,
      String value,
      List<String> options,
      ValueChanged<String> onChanged,
      ) {
    final selected = options.contains(value) ? value : options.first;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
      decoration: _cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: _titleStyle),
          DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selected,
              isExpanded: true,
              style: _titleStyle,
              items: [
                for (final o in options)
                  DropdownMenuItem(
                    value: o,
                    child: Text(
                      o,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              onChanged: (v) {
                if (v != null) onChanged(v);
              },
            ),
          ),
        ],
      ),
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
        // Expanded(
        //   child: Text(
        //     message,
        //     style: const TextStyle(color: Colors.red, fontSize: 12),
        //   ),
        // ),
        // TextButton(onPressed: onRetry, child: const Text('Retry')),
      ],
    );
  }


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