// import 'package:diamax_flutter/screens/admin/stock/stock_search_result_screen.dart';
// import 'package:diamax_flutter/screens/admin/stock/stone_detail_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
//
// import '../../../models/stock_model.dart';
// import '../../../providers/stock_provider.dart';
// import '../../../utills/app_colors.dart';
// import '../../../utills/app_font.dart';
// import '../../../utills/app_images.dart';
// import '../dashboard/CommonScaffold.dart';
// import 'export_to_excel_screen.dart';
//
//
// class StockScreen extends StatelessWidget {
//   final VoidCallback? onMenuTap;
//
//   const StockScreen({super.key, this.onMenuTap});
//
//   @override
//   Widget build(BuildContext context) {
//     return ChangeNotifierProvider<StockProvider>(
//       create: (_) => StockProvider(),
//       child: Builder(
//         builder: (context) => _StockBody(
//           c: context.read<StockProvider>(),
//           onMenuTap: onMenuTap,
//         ),
//       ),
//     );
//   }
// }
//
// class _StockBody extends StatelessWidget {
//   final VoidCallback? onMenuTap;
//
//   const _StockBody({required this.c, this.onMenuTap});
//
//   final StockProvider c;
//
//
//   // -------------------------------------------------------------------------
//   // Navigation
//   // -------------------------------------------------------------------------
//
//   void _onSearch(BuildContext context) {
//     FocusScope.of(context).unfocus();
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ChangeNotifierProvider.value(
//           value: c,
//           child: const StockSearchResultScreen(),
//         ),
//       ),
//     );
//     // c.collapseFilters();
//   }
//
//   void _onSave(BuildContext context) {
//     FocusScope.of(context).unfocus();
//     c.saveFilters();
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Filters saved'),
//         duration: Duration(seconds: 1),
//       ),
//     );
//   }
//
//   void _onExport(BuildContext context) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ExportToExcelScreen(
//           selectedRecords: c.filteredStones.length,
//           onDownloadTap: () {
//             // Connect Excel download functionality here.
//           },
//           onShareTap: () {
//             // Connect Excel sharing functionality here.
//           },
//         ),
//       ),
//     );
//   }
//
//   void _openStone(BuildContext context, StockItem stone) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => StoneDetailScreen(item: stone),
//       ),
//     );
//   }
//
//   // -------------------------------------------------------------------------
//   // Build
//   // -------------------------------------------------------------------------
//
//   @override
//   Widget build(BuildContext context) {
//     return CommonScaffold(
//       title: 'Search Stock',
//       onMenuTap: onMenuTap,
//       body: Container(
//         color: AppColors.background,
//         child: Builder(
//           builder: (_) {
//             final stones = c.filteredStones;
//
//             return ListView(
//               padding: const EdgeInsets.fromLTRB(14, 10, 14, 110),
//               children: [
//                 // _buildCategoryTabs(),
//                 // const SizedBox(height: 12),
//                 _buildFilterSection(context, stones.length),
//                 const SizedBox(height: 11),
//                 // _buildSummary(
//                 //   total: stones.length,
//                 //   available: c.countOf(stones, StockStatus.available),
//                 //   memo: c.countOf(stones, StockStatus.memo),
//                 //   hold: c.countOf(stones, StockStatus.hold),
//                 // ),
//                 const SizedBox(height: 15),
//               ],
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   // -------------------------------------------------------------------------
//   // Category Tabs
//   // -------------------------------------------------------------------------
//
//   Widget _buildCategoryTabs() {
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(15),
//         border: Border.all(color: AppColors.border),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.navy.withValues(alpha: 0.04),
//             blurRadius: 9,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: List.generate(StockProvider.categories.length, (index) {
//           final selected = c.selectedCategory == index;
//
//           return Expanded(
//             child: GestureDetector(
//               onTap: () => c.setCategory(index),
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 height: 50,
//                 margin: const EdgeInsets.symmetric(horizontal: 2),
//                 decoration: BoxDecoration(
//                   gradient: selected
//                       ? const LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
//                   )
//                       : null,
//                   color: selected ? null : const Color(0xFFF5F7FC),
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: selected ? Colors.transparent : AppColors.border,
//                   ),
//                 ),
//                 child: Column(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Icon(
//                       StockProvider.categoryIcons[index],
//                       size: 17,
//                       color: selected ? Colors.white : AppColors.navy,
//                     ),
//                     const SizedBox(height: 3),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 2),
//                       child: Text(
//                         StockProvider.categories[index],
//                         maxLines: 2,
//                         textAlign: TextAlign.center,
//                         overflow: TextOverflow.ellipsis,
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: 8,
//                           height: 1.1,
//                           color: selected ? Colors.white : AppColors.text,
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }),
//       ),
//     );
//   }
//
//   // -------------------------------------------------------------------------
//   // Filter Section
//   // -------------------------------------------------------------------------
//
//   Widget _buildFilterSection(BuildContext context, int resultCount) {
//     return Container(
//       // padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
//       // decoration: BoxDecoration(
//       //   color: Colors.white,
//       //   borderRadius: BorderRadius.circular(14),
//       //   border: Border.all(color: AppColors.border),
//       //   boxShadow: [
//       //     BoxShadow(
//       //       color: AppColors.navy.withValues(alpha: 0.035),
//       //       blurRadius: 8,
//       //       offset: const Offset(0, 2),
//       //     ),
//       //   ],
//       // ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // Header
//           Row(
//             children: [
//               const Icon(Icons.filter_alt_rounded, color: AppColors.navy, size: 16),
//               const SizedBox(width: 6),
//               Expanded(
//                 child: Text(
//                   'Search Filters',
//                   style: TextStyle(
//                     fontFamily: FontFamily.montserratBold,
//                     fontSize: 11.5,
//                     color: AppColors.text,
//                   ),
//                 ),
//               ),
//               if (c.savedFilters != null) ...[
//                 GestureDetector(
//                   onTap: c.applySavedFilters,
//                   child: Text(
//                     'Saved',
//                     style: TextStyle(
//                       fontFamily: FontFamily.montserratBold,
//                       fontSize: 10,
//                       color: AppColors.green,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//               ],
//               GestureDetector(
//                 onTap: c.resetFilters,
//                 child: Row(
//                   children: [
//                     Text(
//                       'Clear All',
//                       style: TextStyle(
//                         fontFamily: FontFamily.montserratBold,
//                         fontSize: 10,
//                         color: AppColors.blue,
//                       ),
//                     ),
//                     const SizedBox(width: 3),
//                     const Icon(Icons.refresh_rounded, size: 13, color: AppColors.blue),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 5),
//               GestureDetector(
//                 onTap: c.toggleFilterExpanded,
//                 child: Icon(
//                   c.isFilterExpanded
//                       ? Icons.keyboard_arrow_up_rounded
//                       : Icons.keyboard_arrow_down_rounded,
//                   size: 19,
//                   color: AppColors.muted,
//                 ),
//               ),
//             ],
//           ),
//
//           if (c.isFilterExpanded) ...[
//             const SizedBox(height: 10),
//
//             _buildSearchField(),
//
//             _sectionLabel('Shape'),
//             _buildShapeGrid(),
//
//             _sectionLabel('Carat'),
//             _buildCaratSection(context),
//
//             _buildColorSection(),
//
//             _sectionLabel('Clarity'),
//             _chipWrap('Clarity'),
//
//             _sectionLabel('Availability'),
//             _chipWrap('Availability'),
//             const SizedBox(height: 8),
//             _chipWrap('Quick'),
//
//             _sectionLabel('Cut'),
//             _chipWrap('Cut'),
//
//             const SizedBox(height: 12),
//             GestureDetector(
//               onTap: c.toggleMoreFilters,
//               child: Container(
//                 height: 34,
//                 width: double.infinity,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFF5F7FC),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(color: AppColors.border),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Text(
//                       c.showMoreFilters ? 'Less Filters' : 'More Filters',
//                       style: TextStyle(
//                         fontFamily: FontFamily.montserratBold,
//                         fontSize: 10.5,
//                         color: AppColors.navy,
//                       ),
//                     ),
//                     const SizedBox(width: 4),
//                     Icon(
//                       c.showMoreFilters
//                           ? Icons.keyboard_arrow_up_rounded
//                           : Icons.keyboard_arrow_down_rounded,
//                       size: 18,
//                       color: AppColors.navy,
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//
//             if (c.showMoreFilters) ..._buildMoreFilters(),
//
//             const SizedBox(height: 14),
//             _buildFilterActions(context, resultCount),
//           ],
//         ],
//       ),
//     );
//   }
//
//   List<Widget> _buildMoreFilters() {
//     return [
//       _sectionLabel('Polish'),
//       _chipWrap('Polish'),
//       _sectionLabel('Symmetry'),
//       _chipWrap('Symmetry'),
//       _sectionLabel('Fluorescence'),
//       _chipWrap('Fluorescence'),
//       _sectionLabel('Laboratory'),
//       _chipWrap('Laboratory'),
//       _sectionLabel('Growth Type'),
//       _chipWrap('GrowthType'),
//       _sectionLabel('Heart & Arrow'),
//       _chipWrap('Heart & Arrow'),
//       _sectionLabel('Location'),
//       _buildLocationDropdown(),
//       _sectionLabel('Luster'),
//       _chipWrap('Luster'),
//       _sectionLabel('Shade'),
//       _chipWrap('Shade'),
//       _sectionLabel('Milky'),
//       _chipWrap('Milky'),
//       for (final d in StockProvider.rangeDefs) ...[
//         _sectionLabel(d.label),
//         _buildRangeRow(
//           c.rangeCtrls[d.key]![0],
//           c.rangeCtrls[d.key]![1],
//           prefix: d.prefix,
//         ),
//       ],
//       _sectionLabel('Culet'),
//       _chipWrap('Culet'),
//     ];
//   }
//
//   // -------------------------------------------------------------------------
//   // Filter building blocks
//   // -------------------------------------------------------------------------
//
//   Widget _sectionLabel(String text) {
//     return Padding(
//       padding: const EdgeInsets.only(top: 14, bottom: 7, left: 2),
//       child: Text(
//         text,
//         style: TextStyle(
//           fontFamily: FontFamily.montserratBold,
//           fontSize: 10.5,
//           color: AppColors.text,
//         ),
//       ),
//     );
//   }
//
//   InputDecoration _fieldDecoration(String hint, {String? prefix}) {
//     return InputDecoration(
//       isDense: true,
//       hintText: hint,
//       prefixText: prefix,
//       hintStyle: const TextStyle(fontSize: 10.5, color: AppColors.muted),
//       filled: true,
//       fillColor: const Color(0xFFF8F9FC),
//       contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
//       border: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AppColors.border),
//       ),
//       enabledBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AppColors.border),
//       ),
//       focusedBorder: OutlineInputBorder(
//         borderRadius: BorderRadius.circular(8),
//         borderSide: const BorderSide(color: AppColors.navy, width: 1.2),
//       ),
//     );
//   }
//
//   Widget _buildSearchField() {
//     return TextField(
//       controller: c.searchCtrl,
//       onChanged: (_) => c.onFieldChanged(),
//       style: const TextStyle(fontSize: 11.5, color: AppColors.text),
//       decoration: _fieldDecoration('Stone / Certificate No.').copyWith(
//         prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.navy),
//         prefixIconConstraints: const BoxConstraints(minWidth: 36),
//         suffixIcon: c.searchCtrl.text.isEmpty
//             ? null
//             : GestureDetector(
//           onTap: c.clearSearchText,
//           child: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildChip(String label, bool selected, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
//         decoration: BoxDecoration(
//           color: selected ? AppColors.navy : Colors.white,
//           borderRadius: BorderRadius.circular(18),
//           border: Border.all(color: selected ? AppColors.navy : AppColors.border),
//         ),
//         child: Text(
//           label,
//           style: TextStyle(
//             fontFamily: FontFamily.montserratBold,
//             fontSize: 9.5,
//             color: selected ? Colors.white : AppColors.text,
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _chipWrap(String key) {
//     final options = StockProvider.chipOptions[key]!;
//     return Wrap(
//       spacing: 6,
//       runSpacing: 6,
//       children: [
//         for (final o in options)
//           _buildChip(
//             o,
//             c.multi[key]!.contains(o),
//                 () => c.toggleChip(key, o),
//           ),
//       ],
//     );
//   }
//
//   // Shape ------------------------------------------------------------------
//
//   Widget _buildShapeGrid() {
//     final shown = c.showAllShapes
//         ? StockProvider.shapes
//         : StockProvider.shapes.sublist(0, 5);
//
//     return Column(
//       children: [
//         LayoutBuilder(
//           builder: (context, box) {
//             const gap = 7.0;
//             final w = (box.maxWidth - gap * 4) / 5;
//             return Wrap(
//               spacing: gap,
//               runSpacing: gap,
//               children: [for (final s in shown) _shapeTile(s, w)],
//             );
//           },
//         ),
//         GestureDetector(
//           onTap: c.toggleShowAllShapes,
//           child: Padding(
//             padding: const EdgeInsets.only(top: 4),
//             child: Icon(
//               c.showAllShapes
//                   ? Icons.keyboard_arrow_up_rounded
//                   : Icons.keyboard_arrow_down_rounded,
//               size: 22,
//               color: AppColors.navy,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _shapeTile(String shape, double width) {
//     final selected = c.selectedShapes.contains(shape);
//
//     return GestureDetector(
//       onTap: () => c.toggleShape(shape),
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 150),
//         width: width,
//         height: 52,
//         decoration: BoxDecoration(
//           color: selected ? AppColors.navy : Colors.white,
//           borderRadius: BorderRadius.circular(10),
//           border: Border.all(color: selected ? AppColors.navy : AppColors.border),
//         ),
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             // TODO: Replace with shape asset images (AppImages) when available.
//             Icon(
//               Icons.diamond_outlined,
//               size: 20,
//               color: selected ? Colors.white : AppColors.navy,
//             ),
//             const SizedBox(height: 3),
//             Text(
//               shape.toUpperCase(),
//               maxLines: 1,
//               overflow: TextOverflow.ellipsis,
//               style: TextStyle(
//                 fontFamily: FontFamily.montserratBold,
//                 fontSize: 7,
//                 color: selected ? Colors.white : AppColors.text,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // Carat ------------------------------------------------------------------
//
//   Widget _buildCaratSection(BuildContext context) {
//     final selected = c.sortedSelectedCarat;
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(child: _buildRangeRow(c.caratFrom, c.caratTo)),
//             const SizedBox(width: 8),
//             _roundIconButton(
//               Icons.add_rounded,
//                   () => _showCaratDialog(context),
//             ),
//             if (c.hasCaratSelection) ...[
//               const SizedBox(width: 6),
//               _roundIconButton(Icons.close_rounded, c.clearCarat),
//             ],
//           ],
//         ),
//         if (selected.isNotEmpty) ...[
//           const SizedBox(height: 8),
//           Wrap(
//             spacing: 6,
//             runSpacing: 6,
//             children: [
//               for (final k in selected)
//                 Container(
//                   padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFFFF6E5),
//                     borderRadius: BorderRadius.circular(16),
//                     border: Border.all(color: const Color(0xFFE9CC93)),
//                   ),
//                   child: Row(
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         k,
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: 9.5,
//                           color: AppColors.text,
//                         ),
//                       ),
//                       const SizedBox(width: 4),
//                       GestureDetector(
//                         onTap: () => c.removeCaratRange(k),
//                         child: const Icon(
//                           Icons.close_rounded,
//                           size: 13,
//                           color: AppColors.muted,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//             ],
//           ),
//         ],
//       ],
//     );
//   }
//
//   Future<void> _showCaratDialog(BuildContext context) async {
//     FocusScope.of(context).unfocus();
//
//     // Local, temporary selection - applied to controller only on Done.
//     final temp = {...c.selectedCaratRanges};
//     final keys = StockProvider.caratBuckets.keys.toList();
//
//     final result = await showDialog<Set<String>>(
//       context: context,
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setD) {
//             final allSelected = temp.length == keys.length;
//
//             Widget row(
//                 String label,
//                 bool value,
//                 VoidCallback onTap, {
//                   bool bold = false,
//                 }) {
//               return InkWell(
//                 onTap: onTap,
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 7),
//                   child: Row(
//                     children: [
//                       SizedBox(
//                         width: 22,
//                         height: 22,
//                         child: Checkbox(
//                           value: value,
//                           onChanged: (_) => onTap(),
//                           activeColor: AppColors.navy,
//                           materialTapTargetSize:
//                           MaterialTapTargetSize.shrinkWrap,
//                           side: const BorderSide(color: AppColors.muted, width: 1.2),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(3),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 14),
//                       Text(
//                         label,
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: bold ? 12 : 12.5,
//                           color: AppColors.text,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             }
//
//             return Dialog(
//               backgroundColor: Colors.white,
//               insetPadding: const EdgeInsets.symmetric(horizontal: 28),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(16),
//               ),
//               child: Padding(
//                 padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       'Select Carat',
//                       style: TextStyle(
//                         fontFamily: FontFamily.montserratBold,
//                         fontSize: 16,
//                         color: AppColors.navy,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     row('Select All', allSelected, () {
//                       setD(() {
//                         if (allSelected) {
//                           temp.clear();
//                         } else {
//                           temp.addAll(keys);
//                         }
//                       });
//                     }, bold: true),
//                     Flexible(
//                       child: SingleChildScrollView(
//                         child: Column(
//                           children: [
//                             for (final k in keys)
//                               row(k, temp.contains(k), () {
//                                 setD(() {
//                                   if (!temp.remove(k)) temp.add(k);
//                                 });
//                               }),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 14),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: SizedBox(
//                             height: 44,
//                             child: ElevatedButton(
//                               onPressed: () => Navigator.pop(ctx),
//                               style: ElevatedButton.styleFrom(
//                                 elevation: 0,
//                                 backgroundColor: const Color(0xFFE3E5EA),
//                                 foregroundColor: AppColors.muted,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               child: Text(
//                                 'Cancel',
//                                 style: TextStyle(
//                                   fontFamily: FontFamily.montserratBold,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: SizedBox(
//                             height: 44,
//                             child: ElevatedButton(
//                               onPressed: () => Navigator.pop(ctx, temp),
//                               style: ElevatedButton.styleFrom(
//                                 elevation: 2,
//                                 backgroundColor: AppColors.navy,
//                                 foregroundColor: Colors.white,
//                                 shape: RoundedRectangleBorder(
//                                   borderRadius: BorderRadius.circular(10),
//                                 ),
//                               ),
//                               child: Text(
//                                 'Done',
//                                 style: TextStyle(
//                                   fontFamily: FontFamily.montserratBold,
//                                   fontSize: 12,
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//
//     if (result != null) c.setCaratRanges(result);
//   }
//
//   Widget _roundIconButton(IconData icon, VoidCallback onTap) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Container(
//         width: 30,
//         height: 30,
//         decoration: BoxDecoration(
//           color: const Color(0xFFF5F7FC),
//           shape: BoxShape.circle,
//           border: Border.all(color: AppColors.border),
//         ),
//         child: Icon(icon, size: 18, color: AppColors.navy),
//       ),
//     );
//   }
//
//   Widget _buildRangeRow(
//       TextEditingController from,
//       TextEditingController to, {
//         String? prefix,
//       }) {
//     Widget field(TextEditingController ctrl, String hint) {
//       return Expanded(
//         child: TextField(
//           controller: ctrl,
//           onChanged: (_) => c.onFieldChanged(),
//           keyboardType: const TextInputType.numberWithOptions(decimal: true),
//           style: const TextStyle(fontSize: 11, color: AppColors.text),
//           decoration: _fieldDecoration(hint, prefix: prefix),
//         ),
//       );
//     }
//
//     return Row(
//       children: [
//         field(from, 'From'),
//         const SizedBox(width: 9),
//         field(to, 'To'),
//       ],
//     );
//   }
//
//   // Color ------------------------------------------------------------------
//
//   Widget _buildColorSection() {
//     final options =
//     c.isWhiteColor ? StockProvider.whiteColors : StockProvider.fancyColors;
//
//     Widget radio(String label, bool white) {
//       final selected = c.isWhiteColor == white;
//       return GestureDetector(
//         onTap: () => c.setColorType(white: white),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               selected
//                   ? Icons.radio_button_checked_rounded
//                   : Icons.radio_button_off_rounded,
//               size: 17,
//               color: selected ? AppColors.navy : AppColors.muted,
//             ),
//             const SizedBox(width: 4),
//             Text(
//               label,
//               style: TextStyle(
//                 fontFamily: FontFamily.montserratBold,
//                 fontSize: 10,
//                 color: AppColors.text,
//               ),
//             ),
//           ],
//         ),
//       );
//     }
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Padding(
//           padding: const EdgeInsets.only(top: 14, bottom: 7, left: 2),
//           child: Row(
//             children: [
//               Expanded(
//                 child: Text(
//                   'Color',
//                   style: TextStyle(
//                     fontFamily: FontFamily.montserratBold,
//                     fontSize: 10.5,
//                     color: AppColors.text,
//                   ),
//                 ),
//               ),
//               radio('White', true),
//               const SizedBox(width: 14),
//               radio('Fancy', false),
//             ],
//           ),
//         ),
//         Wrap(
//           spacing: 6,
//           runSpacing: 6,
//           children: [
//             for (final col in options)
//               _buildChip(
//                 col,
//                 c.selectedColors.contains(col),
//                     () => c.toggleColor(col),
//               ),
//           ],
//         ),
//       ],
//     );
//   }
//
//   // Location ---------------------------------------------------------------
//
//   Widget _buildLocationDropdown() {
//     return Container(
//       height: 38,
//       padding: const EdgeInsets.symmetric(horizontal: 10),
//       decoration: BoxDecoration(
//         color: const Color(0xFFF8F9FC),
//         borderRadius: BorderRadius.circular(8),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: DropdownButtonHideUnderline(
//         child: DropdownButton<String>(
//           value: c.selectedLocation,
//           isExpanded: true,
//           isDense: true,
//           icon: const Icon(
//             Icons.keyboard_arrow_down_rounded,
//             size: 18,
//             color: AppColors.navy,
//           ),
//           hint: const Text(
//             'Select Location',
//             style: TextStyle(fontSize: 10.5, color: AppColors.muted),
//           ),
//           style: const TextStyle(
//             fontSize: 11,
//             fontWeight: FontWeight.w600,
//             color: AppColors.text,
//           ),
//           items: StockProvider.locations
//               .map((l) => DropdownMenuItem<String>(value: l, child: Text(l)))
//               .toList(),
//           onChanged: c.setLocation,
//         ),
//       ),
//     );
//   }
//
//   // Save / Reset / Search --------------------------------------------------
//
//   Widget _buildFilterActions(BuildContext context, int resultCount) {
//     Widget outlined({
//       required IconData icon,
//       required String label,
//       required Color color,
//       required Color borderColor,
//       required VoidCallback onTap,
//     }) {
//       return Material(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(10),
//         child: InkWell(
//           onTap: onTap,
//           borderRadius: BorderRadius.circular(10),
//           child: Container(
//             height: 44,
//             padding: const EdgeInsets.symmetric(horizontal: 12),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: borderColor, width: 1.2),
//             ),
//             child: Row(
//               mainAxisSize: MainAxisSize.min,
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(icon, size: 16, color: color),
//                 const SizedBox(width: 5),
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontFamily: FontFamily.montserratBold,
//                     fontSize: 10.5,
//                     color: color,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Container(
//       padding: const EdgeInsets.only(top: 12),
//       decoration: const BoxDecoration(
//         border: Border(top: BorderSide(color: AppColors.border)),
//       ),
//       child: Row(
//         children: [
//           // outlined(
//           //   icon: Icons.bookmark_border_rounded,
//           //   label: 'Save',
//           //   color: AppColors.gold,
//           //   borderColor: AppColors.gold,
//           //   onTap: () => _onSave(context),
//           // ),
//           // const SizedBox(width: 8),
//           Expanded(
//             child: outlined(
//               icon: Icons.refresh_rounded,
//               label: 'Reset',
//               color: AppColors.navy,
//               borderColor: AppColors.border,
//               onTap: c.resetFilters,
//             ),
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Material(
//               color: AppColors.navy,
//               borderRadius: BorderRadius.circular(10),
//               elevation: 2,
//               shadowColor: AppColors.navy.withValues(alpha: 0.25),
//               child: InkWell(
//                 onTap: () => _onSearch(context),
//                 borderRadius: BorderRadius.circular(10),
//                 child: SizedBox(
//                   height: 44,
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       const Icon(
//                         Icons.search_rounded,
//                         size: 17,
//                         color: Colors.white,
//                       ),
//                       const SizedBox(width: 6),
//                       Text(
//                         'Search',
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: 11.5,
//                           color: Colors.white,
//                         ),
//                       ),
//                       const SizedBox(width: 7),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 7,
//                           vertical: 2,
//                         ),
//                         decoration: BoxDecoration(
//                           gradient: const LinearGradient(
//                             colors: [Color(0xFFDDAE55), Color(0xFFBC8427)],
//                           ),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: Text(
//                           '$resultCount',
//                           style: TextStyle(
//                             fontFamily: FontFamily.montserratBold,
//                             fontSize: 9.5,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // -------------------------------------------------------------------------
//   // Summary Statistics
//   // -------------------------------------------------------------------------
//
//   Widget _buildSummary({
//     required int total,
//     required int available,
//     required int memo,
//     required int hold,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(13),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Row(
//         children: [
//           Expanded(
//             child: _SummaryItem(
//               icon: Icons.diamond_rounded,
//               count: total,
//               label: 'Total',
//               color: AppColors.blue,
//             ),
//           ),
//           _summaryDivider(),
//           Expanded(
//             child: _SummaryItem(
//               icon: Icons.check_circle_rounded,
//               count: available,
//               label: 'Available',
//               color: AppColors.green,
//             ),
//           ),
//           _summaryDivider(),
//           Expanded(
//             child: _SummaryItem(
//               icon: Icons.access_time_filled_rounded,
//               count: memo,
//               label: 'Memo',
//               color: AppColors.orange,
//             ),
//           ),
//           _summaryDivider(),
//           Expanded(
//             child: _SummaryItem(
//               icon: Icons.pause_circle_filled_rounded,
//               count: hold,
//               label: 'Hold',
//               color: AppColors.purple,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _summaryDivider() {
//     return Container(width: 1, height: 36, color: AppColors.border);
//   }
//
//   // -------------------------------------------------------------------------
//   // Results Header
//   // -------------------------------------------------------------------------
//
//   Widget _buildResultsHeader(BuildContext context, int count) {
//     return Row(
//       children: [
//         Expanded(
//           child: Text(
//             'Search Results ($count Stones)',
//             style: TextStyle(
//               fontFamily: FontFamily.montserratBold,
//               fontSize: 12.5,
//               color: AppColors.text,
//             ),
//           ),
//         ),
//         GestureDetector(
//           onTap: () => _onExport(context),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
//             decoration: BoxDecoration(
//               color: const Color(0xFFEAF5ED),
//               borderRadius: BorderRadius.circular(8),
//               border: Border.all(color: const Color(0xFFC8E6D0), width: 1),
//             ),
//             child: Row(
//               children: [
//                 const Icon(Icons.table_view_rounded, size: 14, color: AppColors.green),
//                 const SizedBox(width: 4),
//                 Text(
//                   'Export Excel',
//                   style: TextStyle(
//                     fontFamily: FontFamily.montserratBold,
//                     fontSize: 9.5,
//                     color: AppColors.green,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
//
//   // -------------------------------------------------------------------------
//   // Empty State
//   // -------------------------------------------------------------------------
//
//   Widget _buildEmptyState() {
//     return Container(
//       padding: const EdgeInsets.symmetric(vertical: 35),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.border),
//       ),
//       child: Column(
//         children: [
//           const Icon(Icons.search_off_rounded, size: 38, color: AppColors.muted),
//           const SizedBox(height: 9),
//           Text(
//             'No Stones Found',
//             style: TextStyle(
//               fontFamily: FontFamily.montserratBold,
//               fontSize: 13,
//               color: AppColors.text,
//             ),
//           ),
//           const SizedBox(height: 4),
//           const Text(
//             'Try changing your search filters.',
//             style: TextStyle(fontSize: 10.5, color: AppColors.muted),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// class _SummaryItem extends StatelessWidget {
//   final IconData icon;
//   final int count;
//   final String label;
//   final Color color;
//
//   const _SummaryItem({
//     required this.icon,
//     required this.count,
//     required this.label,
//     required this.color,
//   });
//
//   @override
//   Widget build(BuildContext context) {
//     return Column(
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(icon, size: 13, color: color),
//             const SizedBox(width: 4),
//             Text(
//               '$count',
//               style: TextStyle(
//                 fontFamily: FontFamily.montserratBold,
//                 fontSize: 14,
//                 color: color,
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 3),
//         FittedBox(
//           child: Text(
//             label,
//             style: const TextStyle(
//               fontSize: 9,
//               color: Color(0xFF68738A),
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }


import 'package:diamax_flutter/screens/admin/stock/jewellery-tab/jewellery_stock_filter_view.dart';
import 'package:diamax_flutter/screens/admin/stock/stock_search_result_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/jewellery_stock_provider.dart';
import '../../../providers/stock_provider.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../dashboard/CommonScaffold.dart';
import 'jewellery-tab/jewellery_stock_result_screen.dart';

// ---------------------------------------------------------------------------
// Stock Search Screen (UI only - all state lives in StockProvider)
// ---------------------------------------------------------------------------

class StockScreen extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const StockScreen({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<StockProvider>(create: (_) => StockProvider()),
        ChangeNotifierProvider<JewelleryStockProvider>(
          create: (_) => JewelleryStockProvider(),
        ),
      ],
      child: Builder(
        builder: (context) {
          final provider = context.read<StockProvider>();
          final tab = context.select<StockProvider, int>((p) => p.tab);
          return _StockBody(
            c: provider,
            onMenuTap: onMenuTap,
            tab: tab,
            onTabChanged: provider.setTab,
          );
        },
      ),
    );
  }
}

class _StockBody extends StatelessWidget {
  final VoidCallback? onMenuTap;
  final StockProvider c;
  final int tab;
  final ValueChanged<int> onTabChanged;

  const _StockBody({
    required this.c,
    required this.tab,
    required this.onTabChanged,
    this.onMenuTap,
  });


  void _onSearch(BuildContext context) {
    FocusScope.of(context).unfocus();
    final p = context.read<StockProvider>();
    p.searchStocks();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: p,
          child: const StockSearchResultScreen(),
        ),
      ),
    );
  }

  Widget _watch(
      Object Function(StockProvider p) value,
      Widget Function() child,
      ) {
    return Selector<StockProvider, Object>(
      selector: (_, p) => value(p),
      builder: (_, __, ___) => child(),
    );
  }

  static const List<String> _tabs = ['Diamond', 'Jewellery'];
  static const List<IconData> _tabIcons = [
    Icons.diamond_outlined,
    Icons.auto_awesome_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final isDiamond = tab == 0;

    return CommonScaffold(
      title: 'Search Stock',
      onMenuTap: onMenuTap,
      bottomNavigationBar: isDiamond
          ? _buildBottomBar(context)
          : _buildJewelleryBottomBar(context),
      body: Container(
        color: AppColors.background,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 14, 10, 0),
              child: _buildTabs(context),
            ),
            Expanded(
              child: isDiamond
                  ? ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      children: [_buildFilterSection(context)],
                    )
                  : const JewelleryStockFilterView(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildJewelleryBottomBar(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      context.read<JewelleryStockProvider>().resetFilters(),
                  icon: const Icon(Icons.refresh_rounded, size: 18),
                  label: const Text('Reset'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.navy,
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppColors.border),
                    minimumSize: const Size.fromHeight(48),
                    shape: shape,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Material(
                  color: AppColors.navy,
                  borderRadius: BorderRadius.circular(10),
                  elevation: 2,
                  shadowColor: AppColors.navy.withValues(alpha: 0.25),
                  child: InkWell(
                    onTap: () {
                      FocusScope.of(context).unfocus();
                      _onJewellerySearch(context);
                      // TODO: Connect jewellery stock search API when ready
                    },
                    borderRadius: BorderRadius.circular(10),
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.search_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Search',
                            style: TextStyle(
                              fontFamily: FontFamily.montserratBold,
                              fontSize: 12,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onJewellerySearch(BuildContext context) {
    FocusScope.of(context).unfocus();
    final p = context.read<JewelleryStockProvider>();
    p.searchJewelleryStocks();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: p,
          child: const JewelleryStockResultScreen(),
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: ValueListenableBuilder<int>(
            valueListenable: c.liveStockCount,
            builder: (_, count, child) => _buildFilterActions(context, count),
          ),
        ),
      ),
    );
  }

  Widget _buildTabs(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: LayoutBuilder(
        builder: (_, constraints) {
          final segmentWidth = constraints.maxWidth / _tabs.length;

          return SizedBox(
            height: 42,
            child: Stack(
              children: [
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOutCubic,
                  left: tab * segmentWidth,
                  top: 0,
                  bottom: 0,
                  width: segmentWidth,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.navy,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                Row(
                  children: List.generate(_tabs.length, (i) {
                    final selected = tab == i;
                    final color = selected ? Colors.white : AppColors.muted;

                    return Expanded(
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () {
                          if (tab == i) return;
                          FocusScope.of(context).unfocus();
                          onTabChanged(i);
                        },
                        child: Center(
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(_tabIcons[i], size: 16, color: color),
                              const SizedBox(width: 6),
                              AnimatedDefaultTextStyle(
                                duration: const Duration(milliseconds: 200),
                                style: TextStyle(
                                  fontFamily: selected
                                      ? FontFamily.montserratBold
                                      : FontFamily.montserratMedium,
                                  fontSize: 12,
                                  color: color,
                                ),
                                child: Text(_tabs[i]),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildJewelleryPlaceholder() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.navy.withValues(alpha: 0.07),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                size: 34,
                color: AppColors.navy,
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Jewellery Stock',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 15,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Jewellery stock search coming soon',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: FontFamily.montserratMedium,
                fontSize: 12,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection(BuildContext context) {
    return _watch(
          (p) => '${p.isFilterExpanded}|${p.showMoreFilters}',
          () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          if (c.isFilterExpanded) ...[
            const SizedBox(height: 10),
            _watch((p) => p.searchCtrl.text.isEmpty, _buildSearchField),

            _sectionLabel('Shape'),
            _watch(
                  (p) => '${p.showAllShapes}|${p.selectedShapes.join(',')}',
              _buildShapeGrid,
            ),

            _sectionLabel('Carat'),
            _watch(
                  (p) =>
              '${p.hasCaratSelection}|${p.sortedSelectedCarat.join(',')}',
                  () => _buildCaratSection(context),
            ),

            _buildColorSection(),

            _sectionLabel('Clarity'),
            _chipWrap('Clarity'),

            _sectionLabel('Availability'),
            _chipWrap('Availability'),
            const SizedBox(height: 8),
            _chipWrap('Quick'),

            _sectionLabel('Cut'),
            _chipWrap('Cut'),

            const SizedBox(height: 20),
            _buildMoreButton(),

            if (c.showMoreFilters) ..._buildMoreFilters(),

            const SizedBox(height: 20),
            // _watch(
            //       (p) => p.filteredStones.length,
            //       () => _buildFilterActions(context, c.filteredStones.length),
            // ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const Icon(Icons.filter_alt_rounded, color: AppColors.navy, size: 20),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            'Search Filters',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 16,
              color: AppColors.text,
            ),
          ),
        ),
        TextButton.icon(
          onPressed: c.resetFilters,
          icon: const Icon(Icons.refresh_rounded, size: 16),
          label: const Text('Clear All'),
          style: TextButton.styleFrom(foregroundColor: AppColors.blue),
        ),
        // IconButton(
        //   onPressed: c.toggleFilterExpanded,
        //   visualDensity: VisualDensity.compact,
        //   icon: Icon(
        //     c.isFilterExpanded
        //         ? Icons.keyboard_arrow_up_rounded
        //         : Icons.keyboard_arrow_down_rounded,
        //     color: AppColors.muted,
        //   ),
        // ),
      ],
    );
  }

  Widget _buildMoreButton() {
    return OutlinedButton.icon(
      onPressed: c.toggleMoreFilters,
      icon: Icon(
        c.showMoreFilters
            ? Icons.keyboard_arrow_up_rounded
            : Icons.keyboard_arrow_down_rounded,
      ),
      label: Text(c.showMoreFilters ? 'Less Filters' : 'More Filters'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.navy,
        backgroundColor: Colors.white,
        side: const BorderSide(color: AppColors.border),
        minimumSize: const Size.fromHeight(46),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
      ),
    );
  }

  List<Widget> _buildMoreFilters() {
    return [
      _sectionLabel('Polish'),
      _chipWrap('Polish'),
      _sectionLabel('Symmetry'),
      _chipWrap('Symmetry'),
      _sectionLabel('Fluorescence'),
      _chipWrap('Fluorescence'),
      _sectionLabel('Laboratory'),
      _chipWrap('Laboratory'),
      _sectionLabel('Growth Type'),
      _chipWrap('GrowthType'),
      _sectionLabel('Heart & Arrow'),
      _chipWrap('Heart & Arrow'),
      _sectionLabel('Location'),
      _watch((p) => p.selectedLocation ?? '', _buildLocationDropdown),
      _sectionLabel('Luster'),
      _chipWrap('Luster'),
      _sectionLabel('Shade'),
      _chipWrap('Shade'),
      _sectionLabel('Milky'),
      _chipWrap('Milky'),
      for (final d in StockProvider.rangeDefs) ...[
        _sectionLabel(d.label),
        _buildRangeRow(
          c.rangeCtrls[d.key]![0],
          c.rangeCtrls[d.key]![1],
          prefix: d.prefix,
        ),
      ],
      _sectionLabel('Culet'),
      _chipWrap('Culet'),
    ];
  }

  // -------------------------------------------------------------------------
  // Filter building blocks
  // -------------------------------------------------------------------------

  Widget _sectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          fontSize: 14,
          color: AppColors.text,
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, {String? prefix}) {
    OutlineInputBorder border(Color color) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide(color: color),
    );

    return InputDecoration(
      isDense: true,
      hintText: hint,
      prefixText: prefix,
      hintStyle: const TextStyle(fontSize: 13, color: AppColors.muted),
      filled: true,
      fillColor: Colors.white,
      contentPadding:
      const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      border: border(AppColors.border),
      enabledBorder: border(AppColors.border),
      focusedBorder: border(AppColors.navy),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: c.searchCtrl,
      onChanged: (_) => c.onFieldChanged(),
      style: const TextStyle(fontSize: 13, color: AppColors.text),
      decoration: _fieldDecoration('Stone / Certificate No.').copyWith(
        prefixIcon: const Icon(
          Icons.search_rounded,
          size: 20,
          color: AppColors.navy,
        ),
        suffixIcon: c.searchCtrl.text.isEmpty
            ? null
            : IconButton(
          onPressed: c.clearSearchText,
          icon: const Icon(
            Icons.close_rounded,
            size: 18,
            color: AppColors.muted,
          ),
        ),
      ),
    );
  }

  // Chips ------------------------------------------------------------------

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        height: 40,
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 12,
              color: selected ? Colors.white : AppColors.text,
            ),
          ),
        ),
      ),
    );
  }

  // Barabar width wale chips
  Widget _chipGrid(
      List<String> options,
      Set<String> selected,
      void Function(String) onTap,
      ) {
    final longest =
    options.map((e) => e.length).reduce((a, b) => a > b ? a : b);
    final columns = longest <= 4 ? 6 : (longest <= 9 ? 3 : 2);

    return LayoutBuilder(
      builder: (_, box) {
        const gap = 8.0;
        final width =
        ((box.maxWidth - gap * (columns - 1)) / columns).floorToDouble();

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final o in options)
              SizedBox(
                width: width,
                child: _buildChip(o, selected.contains(o), () => onTap(o)),
              ),
          ],
        );
      },
    );
  }

  Widget _chipWrap(String key) {
    return _watch(
          (p) => p.multi[key]!.join(','),
          () => _chipGrid(
        StockProvider.chipOptions[key]!,
        c.multi[key]!,
            (o) => c.toggleChip(key, o),
      ),
    );
  }

  // Shape ------------------------------------------------------------------

  Widget _buildShapeGrid() {
    final shown = c.showAllShapes
        ? StockProvider.shapes
        : StockProvider.shapes.sublist(0, 5);

    return Column(
      children: [
        LayoutBuilder(
          builder: (_, box) {
            const gap = 8.0;
            final width = ((box.maxWidth - gap * 4) / 5).floorToDouble();

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final s in shown) _shapeTile(s, width)],
            );
          },
        ),
        IconButton(
          onPressed: c.toggleShowAllShapes,
          visualDensity: VisualDensity.compact,
          icon: Icon(
            c.showAllShapes
                ? Icons.keyboard_arrow_up_rounded
                : Icons.keyboard_arrow_down_rounded,
            color: AppColors.navy,
          ),
        ),
      ],
    );
  }

  Widget _shapeTile(String shape, double width) {
    final selected = c.selectedShapes.contains(shape);

    return GestureDetector(
      onTap: () => c.toggleShape(shape),
      child: Container(
        width: width,
        height: 64,
        padding: const EdgeInsets.symmetric(horizontal: 3),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? AppColors.navy : AppColors.border,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TODO: Replace with shape asset images when available.
            Icon(
              Icons.diamond_outlined,
              size: 24,
              color: selected ? Colors.white : AppColors.navy,
            ),
            const SizedBox(height: 5),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                shape.toUpperCase(),
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 9,
                  color: selected ? Colors.white : AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Carat ------------------------------------------------------------------

  Widget _buildCaratSection(BuildContext context) {
    final selected = c.sortedSelectedCarat;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildRangeRow(c.caratFrom, c.caratTo)),
            const SizedBox(width: 8),
            _roundIconButton(
              Icons.add_rounded,
                  () => _showCaratDialog(context),
            ),
            if (c.hasCaratSelection) ...[
              const SizedBox(width: 6),
              _roundIconButton(Icons.close_rounded, c.clearCarat),
            ],
          ],
        ),
        if (selected.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final k in selected)
                Container(
                  padding: const EdgeInsets.fromLTRB(12, 7, 8, 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6E5),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE9CC93)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        k,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 12,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(width: 5),
                      GestureDetector(
                        onTap: () => c.removeCaratRange(k),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 16,
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Future<void> _showCaratDialog(BuildContext context) async {
    FocusScope.of(context).unfocus();

    final temp = {...c.selectedCaratRanges};
    final keys = StockProvider.caratBuckets.keys.toList();

    final result = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setD) {
            final allSelected = temp.length == keys.length;

            Widget row(String label, bool value, VoidCallback onTap) {
              return InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 22,
                        height: 22,
                        child: Checkbox(
                          value: value,
                          onChanged: (_) => onTap(),
                          activeColor: AppColors.navy,
                          materialTapTargetSize:
                          MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 13,
                          color: AppColors.text,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            return Dialog(
              backgroundColor: Colors.white,
              insetPadding: const EdgeInsets.symmetric(
                horizontal: 28,
                vertical: 24,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Select Carat',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 16,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(height: 8),
                    row('Select All', allSelected, () {
                      setD(() {
                        if (allSelected) {
                          temp.clear();
                        } else {
                          temp.addAll(keys);
                        }
                      });
                    }),
                    Flexible(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            for (final k in keys)
                              row(k, temp.contains(k), () {
                                setD(() {
                                  if (!temp.remove(k)) temp.add(k);
                                });
                              }),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(ctx),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.muted,
                              minimumSize: const Size.fromHeight(44),
                            ),
                            child: const Text('Cancel'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(ctx, temp),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.navy,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(44),
                            ),
                            child: const Text('Done'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result != null) c.setCaratRanges(result);
  }

  Widget _roundIconButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 20, color: AppColors.navy),
      ),
    );
  }

  Widget _buildRangeRow(
      TextEditingController from,
      TextEditingController to, {
        String? prefix,
      }) {
    Widget field(TextEditingController ctrl, String hint) {
      return Expanded(
        child: TextField(
          controller: ctrl,
          onChanged: (_) => c.onFieldChanged(),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 13, color: AppColors.text),
          decoration: _fieldDecoration(hint, prefix: prefix),
        ),
      );
    }

    return Row(
      children: [
        field(from, 'From'),
        const SizedBox(width: 10),
        field(to, 'To'),
      ],
    );
  }

  // Color ------------------------------------------------------------------

  Widget _buildColorSection() {
    Widget radio(String label, StockColorType type) {
      final selected = c.colorType == type;

      return InkWell(
        onTap: () => c.setColorType(type),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 20,
                color: selected ? AppColors.navy : AppColors.muted,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 12,
                  color: AppColors.text,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return _watch(
          (p) => '${p.colorType}|${p.selectedColors.join(',')}',
          () => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: _sectionLabel('Color')),
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  children: [
                    radio('All', StockColorType.all),
                    const SizedBox(width: 12),
                    radio('White', StockColorType.white),
                    const SizedBox(width: 12),
                    radio('Fancy', StockColorType.fancy),
                  ],
                ),
              ),
            ],
          ),
          if (c.colorType != StockColorType.fancy)
            _chipGrid(
              StockProvider.whiteColors,
              c.selectedColors,
              c.toggleColor,
            ),
          if (c.colorType == StockColorType.all) const SizedBox(height: 8),
          if (c.colorType != StockColorType.white)
            _chipGrid(
              StockProvider.fancyColors,
              c.selectedColors,
              c.toggleColor,
            ),
        ],
      ),
    );
  }

  // Location ---------------------------------------------------------------

  Widget _buildLocationDropdown() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: c.selectedLocation,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.navy,
          ),
          hint: const Text(
            'Select Location',
            style: TextStyle(fontSize: 13, color: AppColors.muted),
          ),
          style: const TextStyle(fontSize: 13, color: AppColors.text),
          items: StockProvider.locations
              .map((l) => DropdownMenuItem<String>(value: l, child: Text(l)))
              .toList(),
          onChanged: c.setLocation,
        ),
      ),
    );
  }

  // Reset / Search ---------------------------------------------------------

  Widget _buildFilterActions(BuildContext context, int resultCount) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
    );

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: c.resetFilters,
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Reset'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.navy,
              backgroundColor: Colors.white,
              side: const BorderSide(color: AppColors.border),
              minimumSize: const Size.fromHeight(48),
              shape: shape,
            ),
          ),
        ),
        const SizedBox(width: 10),

        Expanded(
          child: Material(
            color: AppColors.navy,
            borderRadius: BorderRadius.circular(10),
            elevation: 2,
            shadowColor: AppColors.navy.withValues(alpha: 0.25),
            child: InkWell(
              onTap: () => _onSearch(context),
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                height: 48,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.search_rounded,
                        size: 18, color: Colors.white),
                    const SizedBox(width: 6),
                    Text(
                      'Search',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 12,
                        color: Colors.white,
                      ),
                    ),
                    if (resultCount > 0) ...[
                      const SizedBox(width: 7),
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
                          '$resultCount',
                          style: TextStyle(
                            fontFamily: FontFamily.montserratBold,
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),

        /*Expanded(
          child: ElevatedButton.icon(
            onPressed: () => _onSearch(context),
            icon: const Icon(Icons.search_rounded, size: 18),
            label: Text('Search ($resultCount)'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.navy,
              foregroundColor: Colors.white,
              minimumSize: const Size.fromHeight(48),
              shape: shape,
            ),
          ),
        ),*/
      ],
    );
  }


}

