// import 'package:diamax_flutter/screens/admin/stock/stone_detail_screen.dart';
// import 'package:flutter/material.dart';
//
// import '../../../utills/app_colors.dart';
// import '../../../utills/app_font.dart';
// import '../../../utills/app_images.dart';
// import '../dashboard/CommonScaffold.dart';
// import 'export_to_excel_screen.dart';
//
// // ---------------------------------------------------------------------------
// // Model
// // ---------------------------------------------------------------------------
//
// enum StockStatus { available, memo, hold }
//
// class StockItem {
//   final String id;
//   final String shape;
//   final String carat;
//   final String color;
//   final String clarity;
//   final String cut;
//   final StockStatus status;
//
//   final String rapRate;
//   final String amount;
//
//   // ---- New filter fields ----
//   final String? certificate;
//   final String? polish;
//   final String? symmetry;
//   final String? fluorescence;
//   final String? lab;
//   final String? growthType; // CVD / HPHT
//   final String? heartArrow; // YES / NO
//   final String? location;
//   final String? luster;
//   final String? shade; // null = no shade
//   final String? milky; // NONE / LIGHT MILKY ...
//   final String? culet;
//
//   final double? price;
//   final double? depthPct;
//   final double? tablePct;
//   final double? ratio;
//   final double? length;
//   final double? width;
//   final double? crownHeight;
//   final double? pavilionAngle;
//   final double? depth;
//   final double? girdle;
//
//   const StockItem({
//     required this.id,
//     required this.shape,
//     required this.carat,
//     required this.color,
//     required this.clarity,
//     required this.cut,
//     required this.status,
//     this.rapRate = '-',
//     this.amount = '-',
//     this.certificate,
//     this.polish,
//     this.symmetry,
//     this.fluorescence,
//     this.lab,
//     this.growthType,
//     this.heartArrow,
//     this.location,
//     this.luster,
//     this.shade,
//     this.milky,
//     this.culet,
//     this.price,
//     this.depthPct,
//     this.tablePct,
//     this.ratio,
//     this.length,
//     this.width,
//     this.crownHeight,
//     this.pavilionAngle,
//     this.depth,
//     this.girdle,
//   });
// }
//
// class _RangeDef {
//   final String key;
//   final String label;
//   final String? prefix;
//   const _RangeDef(this.key, this.label, {this.prefix});
// }
//
// // ---------------------------------------------------------------------------
// // Stock Search Screen
// // ---------------------------------------------------------------------------
//
// class StockScreen extends StatefulWidget {
//   const StockScreen({super.key});
//
//   @override
//   State<StockScreen> createState() => _StockScreenState();
// }
//
// class _StockScreenState extends State<StockScreen> {
//
//
//   // -------------------------------------------------------------------------
//   // Categories
//   // -------------------------------------------------------------------------
//
//   static const List<String> _categories = [
//     'Polished Diamond',
//     'Loose Diamond',
//     'Jewellery',
//     'Gems Stone',
//     'Watch',
//   ];
//
//   static const List<IconData> _categoryIcons = [
//     Icons.diamond_outlined,
//     Icons.diamond_rounded,
//     Icons.diamond,
//     Icons.circle_outlined,
//     Icons.watch_outlined,
//   ];
//
//   int _selectedCategory = 0;
//
//   // -------------------------------------------------------------------------
//   // Filter definitions
//   // -------------------------------------------------------------------------
//
//   static const List<String> _shapes = [
//     'Round',
//     'Princess',
//     'Pear',
//     'Cushion',
//     'Heart',
//     'Oval',
//     'Emerald',
//     'Marquise',
//     'Radiant',
//     'Asscher',
//     'Baguette',
//     'Triangle',
//   ];
//
//   static const List<String> _whiteColors = [
//     'D', 'E', 'F', 'G', 'H', 'I', 'J', 'K', 'L', 'M', 'N',
//   ];
//
//   static const List<String> _fancyColors = [
//     'Yellow', 'Pink', 'Blue', 'Green', 'Orange', 'Brown', 'Gray', 'Black',
//   ];
//
//   /// Simple multi-select chip groups (key -> options)
//   static const Map<String, List<String>> _chipOptions = {
//     'Clarity': ['FL', 'IF', 'VVS1', 'VVS2', 'VS1', 'VS2', 'SI1', 'SI2', 'I1'],
//     'Availability': ['Available', 'Memo', 'Hold'],
//     'Quick': ['3EX', '3VG+', 'NO BGM'],
//     'Cut': ['ID', 'EX', 'VG', 'GD', 'FR'],
//     'Polish': ['ID', 'EX', 'VG', 'GD', 'FR', 'PR'],
//     'Symmetry': ['ID', 'EX', 'VG', 'GD', 'FR', 'PR'],
//     'Fluorescence': ['NONE', 'FNT', 'MED', 'STG', 'VST'],
//     'Laboratory': ['GIA', 'IGI', 'HRD', 'GCAL'],
//     'GrowthType': ['CVD', 'HPHT'],
//     'Heart & Arrow': ['YES', 'NO'],
//     'Luster': ['EX', 'VG', 'GD'],
//     'Shade': ['BLACKISH', 'BLUE', 'BROWN', 'GREEN', 'GRAYISH'],
//     'Milky': ['NONE', 'LIGHT MILKY', 'VERY LIGHT MILKY', 'HEAVY MILKY'],
//     'Culet': ['VERY LARGE', 'LONG', 'MEDIUM', 'SMALL', 'VERY SMALL'],
//   };
//
//   static const List<String> _locations = [
//     'India',
//     'Hong Kong',
//     'Dubai',
//     'USA',
//     'Belgium',
//     'Israel',
//   ];
//
//   static const List<_RangeDef> _rangeDefs = [
//     _RangeDef('Price', 'Price', prefix: '\$'),
//     _RangeDef('Depth %', 'Depth %'),
//     _RangeDef('Table %', 'Table %'),
//     _RangeDef('Ratio', 'Ratio'),
//     _RangeDef('Length', 'Length'),
//     _RangeDef('Width', 'Width'),
//     _RangeDef('Crown Height %', 'Crown Height %'),
//     _RangeDef('Pavilion Angle %', 'Pavilion Angle %'),
//     _RangeDef('Depth', 'Depth'),
//     _RangeDef('Girdle', 'Girdle'),
//   ];
//
//   // -------------------------------------------------------------------------
//   // Filter state
//   // -------------------------------------------------------------------------
//
//   final TextEditingController _searchCtrl = TextEditingController();
//
//   final Set<String> _selectedShapes = {};
//   bool _showAllShapes = false;
//
//   bool _isWhiteColor = true;
//   final Set<String> _selectedColors = {};
//
//   final Map<String, Set<String>> _multi = {
//     for (final k in _chipOptions.keys) k: <String>{},
//   };
//
//   String? _selectedLocation;
//
//   // Carat ranges (multiple rows with + button)
//   final List<List<TextEditingController>> _caratRanges = [
//     [TextEditingController(), TextEditingController()],
//   ];
//
//   // Carat ranges picked from the "Select Carat" dialog
//   static const Map<String, List<double>> _caratBuckets = {
//     '0.00-0.22': [0.00, 0.22],
//     '0.23-0.29': [0.23, 0.29],
//     '0.30-0.39': [0.30, 0.39],
//     '0.40-0.49': [0.40, 0.49],
//     '0.50-0.59': [0.50, 0.59],
//     '0.60-0.69': [0.60, 0.69],
//     '0.70-0.79': [0.70, 0.79],
//     '0.80-0.89': [0.80, 0.89],
//     '0.90-0.99': [0.90, 0.99],
//     '1.00-1.49': [1.00, 1.49],
//     '1.50-1.99': [1.50, 1.99],
//     '2.00-2.99': [2.00, 2.99],
//     '3.00-3.99': [3.00, 3.99],
//     '4.00-4.99': [4.00, 4.99],
//     '5.00+': [5.00, 999],
//   };
//
//   final Set<String> _selectedCaratRanges = {};
//
//   // Numeric ranges
//   late final Map<String, List<TextEditingController>> _rangeCtrls = {
//     for (final d in _rangeDefs)
//       d.key: [TextEditingController(), TextEditingController()],
//   };
//
//   bool _isFilterExpanded = true;
//   bool _showMoreFilters = false;
//
//   Map<String, dynamic>? _savedFilters;
//
//   @override
//   void dispose() {
//     _searchCtrl.dispose();
//     for (final r in _caratRanges) {
//       for (final c in r) {
//         c.dispose();
//       }
//     }
//     for (final list in _rangeCtrls.values) {
//       for (final c in list) {
//         c.dispose();
//       }
//     }
//     super.dispose();
//   }
//
//   // -------------------------------------------------------------------------
//   // Search data
//   // -------------------------------------------------------------------------
//
//   final List<StockItem> _stones = const [
//     StockItem(
//       id: 'D1001',
//       certificate: '2141234567',
//       shape: 'Round',
//       carat: '1.00 ct',
//       color: 'D',
//       clarity: 'VVS1',
//       cut: 'EX',
//       polish: 'EX',
//       symmetry: 'EX',
//       fluorescence: 'NONE',
//       lab: 'GIA',
//       growthType: 'CVD',
//       heartArrow: 'YES',
//       location: 'India',
//       luster: 'EX',
//       milky: 'NONE',
//       culet: 'SMALL',
//       price: 4800,
//       depthPct: 61.5,
//       tablePct: 58,
//       ratio: 1.01,
//       length: 6.4,
//       width: 6.38,
//       crownHeight: 14.5,
//       pavilionAngle: 40.8,
//       depth: 3.92,
//       girdle: 3.0,
//       status: StockStatus.available,
//       rapRate: '\$4,800/ct',
//       amount: '₹4,800',
//     ),
//     StockItem(
//       id: 'D1002',
//       certificate: '2141234568',
//       shape: 'Oval',
//       carat: '1.50 ct',
//       color: 'E',
//       clarity: 'VS1',
//       cut: 'EX',
//       polish: 'VG',
//       symmetry: 'VG',
//       fluorescence: 'FNT',
//       lab: 'IGI',
//       growthType: 'HPHT',
//       heartArrow: 'NO',
//       location: 'Hong Kong',
//       luster: 'VG',
//       shade: 'BROWN',
//       milky: 'LIGHT MILKY',
//       culet: 'MEDIUM',
//       price: 6750,
//       depthPct: 62.8,
//       tablePct: 60,
//       ratio: 1.35,
//       length: 9.1,
//       width: 6.7,
//       crownHeight: 13.5,
//       pavilionAngle: 41.0,
//       depth: 4.2,
//       girdle: 3.5,
//       status: StockStatus.memo,
//       rapRate: '\$4,500/ct',
//       amount: '₹6,750',
//     ),
//     StockItem(
//       id: 'D1003',
//       certificate: '2141234569',
//       shape: 'Pear',
//       carat: '2.00 ct',
//       color: 'F',
//       clarity: 'VVS2',
//       cut: 'VG',
//       polish: 'VG',
//       symmetry: 'GD',
//       fluorescence: 'MED',
//       lab: 'GIA',
//       growthType: 'CVD',
//       heartArrow: 'NO',
//       location: 'Dubai',
//       luster: 'GD',
//       shade: 'BLUE',
//       milky: 'NONE',
//       culet: 'LONG',
//       price: 9200,
//       depthPct: 60.2,
//       tablePct: 62,
//       ratio: 1.55,
//       length: 10.8,
//       width: 7.0,
//       crownHeight: 12.5,
//       pavilionAngle: 40.5,
//       depth: 4.3,
//       girdle: 4.0,
//       status: StockStatus.hold,
//       rapRate: '\$4,600/ct',
//       amount: '₹9,200',
//     ),
//     StockItem(
//       id: 'D1004',
//       certificate: '2141234570',
//       shape: 'Round',
//       carat: '1.20 ct',
//       color: 'D',
//       clarity: 'VVS1',
//       cut: 'EX',
//       polish: 'EX',
//       symmetry: 'EX',
//       fluorescence: 'NONE',
//       lab: 'IGI',
//       growthType: 'CVD',
//       heartArrow: 'YES',
//       location: 'India',
//       luster: 'EX',
//       milky: 'NONE',
//       culet: 'VERY SMALL',
//       price: 5640,
//       depthPct: 61.9,
//       tablePct: 57,
//       ratio: 1.0,
//       length: 6.8,
//       width: 6.8,
//       crownHeight: 15.0,
//       pavilionAngle: 40.8,
//       depth: 4.2,
//       girdle: 3.2,
//       status: StockStatus.available,
//       rapRate: '\$4,700/ct',
//       amount: '₹5,640',
//     ),
//   ];
//
//   // -------------------------------------------------------------------------
//   // Filtering
//   // -------------------------------------------------------------------------
//
//   String? _valueFor(StockItem s, String key) {
//     switch (key) {
//       case 'Clarity':
//         return s.clarity;
//       case 'Cut':
//         return s.cut;
//       case 'Polish':
//         return s.polish;
//       case 'Symmetry':
//         return s.symmetry;
//       case 'Fluorescence':
//         return s.fluorescence;
//       case 'Laboratory':
//         return s.lab;
//       case 'GrowthType':
//         return s.growthType;
//       case 'Heart & Arrow':
//         return s.heartArrow;
//       case 'Luster':
//         return s.luster;
//       case 'Shade':
//         return s.shade;
//       case 'Milky':
//         return s.milky;
//       case 'Culet':
//         return s.culet;
//       case 'Availability':
//         return _statusLabel(s.status);
//     }
//     return null;
//   }
//
//   double? _numFor(StockItem s, String key) {
//     switch (key) {
//       case 'Price':
//         return s.price;
//       case 'Depth %':
//         return s.depthPct;
//       case 'Table %':
//         return s.tablePct;
//       case 'Ratio':
//         return s.ratio;
//       case 'Length':
//         return s.length;
//       case 'Width':
//         return s.width;
//       case 'Crown Height %':
//         return s.crownHeight;
//       case 'Pavilion Angle %':
//         return s.pavilionAngle;
//       case 'Depth':
//         return s.depth;
//       case 'Girdle':
//         return s.girdle;
//     }
//     return null;
//   }
//
//   bool _inRange(
//       double? v,
//       TextEditingController from,
//       TextEditingController to,
//       ) {
//     final lo = double.tryParse(from.text.trim());
//     final hi = double.tryParse(to.text.trim());
//     if (lo == null && hi == null) return true;
//     if (v == null) return false;
//     if (lo != null && v < lo) return false;
//     if (hi != null && v > hi) return false;
//     return true;
//   }
//
//   bool _passes(StockItem s) {
//     // Stone / certificate no.
//     final q = _searchCtrl.text.trim().toLowerCase();
//     if (q.isNotEmpty &&
//         !s.id.toLowerCase().contains(q) &&
//         !(s.certificate ?? '').toLowerCase().contains(q)) {
//       return false;
//     }
//
//     // Shape
//     if (_selectedShapes.isNotEmpty && !_selectedShapes.contains(s.shape)) {
//       return false;
//     }
//
//     // Color
//     if (_selectedColors.isNotEmpty && !_selectedColors.contains(s.color)) {
//       return false;
//     }
//
//     // Simple chip groups
//     for (final entry in _multi.entries) {
//       final sel = entry.value;
//       if (sel.isEmpty || entry.key == 'Quick') continue;
//       final v = _valueFor(s, entry.key);
//       if (v == null || !sel.contains(v)) return false;
//     }
//
//     // Quick filters
//     final quick = _multi['Quick']!;
//     if (quick.contains('3EX') &&
//         !(s.cut == 'EX' && s.polish == 'EX' && s.symmetry == 'EX')) {
//       return false;
//     }
//     if (quick.contains('3VG+')) {
//       bool vgPlus(String? v) => v == 'EX' || v == 'VG';
//       if (!(vgPlus(s.cut) && vgPlus(s.polish) && vgPlus(s.symmetry))) {
//         return false;
//       }
//     }
//     if (quick.contains('NO BGM') && (s.shade != null || s.milky != 'NONE')) {
//       return false;
//     }
//
//     // Location
//     if (_selectedLocation != null && s.location != _selectedLocation) {
//       return false;
//     }
//
//     // Carat ranges (any of the rows may match)
//     final caratValue = double.tryParse(
//       s.carat.replaceAll(RegExp(r'[^0-9.]'), ''),
//     );
//     final manual = _caratRanges.first;
//     final hasManual =
//         manual[0].text.trim().isNotEmpty || manual[1].text.trim().isNotEmpty;
//     if (hasManual || _selectedCaratRanges.isNotEmpty) {
//       bool ok = hasManual && _inRange(caratValue, manual[0], manual[1]);
//       if (!ok && caratValue != null) {
//         ok = _selectedCaratRanges.any((k) {
//           final b = _caratBuckets[k]!;
//           return caratValue >= b[0] && caratValue <= b[1] + 0.009;
//         });
//       }
//       if (!ok) return false;
//     }
//
//     // Numeric ranges
//     for (final d in _rangeDefs) {
//       final c = _rangeCtrls[d.key]!;
//       if (!_inRange(_numFor(s, d.key), c[0], c[1])) return false;
//     }
//
//     return true;
//   }
//
//   List<StockItem> get _filteredStones => _stones.where(_passes).toList();
//
//   // -------------------------------------------------------------------------
//   // Actions
//   // -------------------------------------------------------------------------
//
//   void _onSearch() {
//     FocusScope.of(context).unfocus();
//     setState(() {
//       _isFilterExpanded = false;
//     });
//   }
//
//   void _resetFilters() {
//     setState(() {
//       _searchCtrl.clear();
//       _selectedShapes.clear();
//       _selectedColors.clear();
//       _isWhiteColor = true;
//       _selectedLocation = null;
//       _selectedCaratRanges.clear();
//       for (final s in _multi.values) {
//         s.clear();
//       }
//       for (final r in _caratRanges) {
//         for (final c in r) {
//           c.clear();
//         }
//       }
//       if (_caratRanges.length > 1) {
//         for (int i = _caratRanges.length - 1; i > 0; i--) {
//           for (final c in _caratRanges[i]) {
//             c.dispose();
//           }
//           _caratRanges.removeAt(i);
//         }
//       }
//       for (final list in _rangeCtrls.values) {
//         for (final c in list) {
//           c.clear();
//         }
//       }
//     });
//   }
//
//   void _saveFilters() {
//     FocusScope.of(context).unfocus();
//     _savedFilters = {
//       'search': _searchCtrl.text,
//       'shapes': {..._selectedShapes},
//       'white': _isWhiteColor,
//       'colors': {..._selectedColors},
//       'location': _selectedLocation,
//       'multi': {for (final e in _multi.entries) e.key: {...e.value}},
//       'carat': [
//         for (final r in _caratRanges) [r[0].text, r[1].text],
//       ],
//       'caratSel': {..._selectedCaratRanges},
//       'ranges': {
//         for (final e in _rangeCtrls.entries)
//           e.key: [e.value[0].text, e.value[1].text],
//       },
//     };
//     // TODO: Persist _savedFilters (GetStorage / API) if needed.
//     setState(() {});
//     ScaffoldMessenger.of(context).showSnackBar(
//       const SnackBar(
//         content: Text('Filters saved'),
//         duration: Duration(seconds: 1),
//       ),
//     );
//   }
//
//   void _applySavedFilters() {
//     final f = _savedFilters;
//     if (f == null) return;
//     _resetFilters();
//     setState(() {
//       _searchCtrl.text = f['search'] as String;
//       _selectedShapes.addAll(f['shapes'] as Set<String>);
//       _isWhiteColor = f['white'] as bool;
//       _selectedColors.addAll(f['colors'] as Set<String>);
//       _selectedLocation = f['location'] as String?;
//       (f['multi'] as Map<String, Set<String>>).forEach((k, v) {
//         _multi[k]!.addAll(v);
//       });
//       _selectedCaratRanges.addAll(f['caratSel'] as Set<String>);
//       final carat = f['carat'] as List;
//       for (int i = 0; i < carat.length; i++) {
//         if (i >= _caratRanges.length) {
//           _caratRanges.add([TextEditingController(), TextEditingController()]);
//         }
//         _caratRanges[i][0].text = carat[i][0];
//         _caratRanges[i][1].text = carat[i][1];
//       }
//       (f['ranges'] as Map<String, List<String>>).forEach((k, v) {
//         _rangeCtrls[k]![0].text = v[0];
//         _rangeCtrls[k]![1].text = v[1];
//       });
//     });
//   }
//
//   void _onExport() {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => ExportToExcelScreen(
//           selectedRecords: _filteredStones.length,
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
//   void _openStone(StockItem stone) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(
//         builder: (_) => StoneDetailScreen(
//           item: stone,
//         ),
//       ),
//     );
//   }
//
//   void _toggle(String key, String value) {
//     setState(() {
//       final s = _multi[key]!;
//       if (!s.remove(value)) s.add(value);
//     });
//   }
//
//   // -------------------------------------------------------------------------
//   // Build
//   // -------------------------------------------------------------------------
//
//   @override
//   Widget build(BuildContext context) {
//     final stones = _filteredStones;
//
//     final available =
//         stones.where((e) => e.status == StockStatus.available).length;
//     final memo = stones.where((e) => e.status == StockStatus.memo).length;
//     final hold = stones.where((e) => e.status == StockStatus.hold).length;
//
//     return CommonScaffold(
//       title: 'Stock Search',
//       showBack: false,
//       actions: [AppBarAction.notification(count: 3, onTap: () {})],
//       body: Container(
//         color: AppColors.background,
//         child: Column(
//           children: [
//             Expanded(
//               child: ListView(
//                 padding: const EdgeInsets.fromLTRB(14, 10, 14, 110),
//                 children: [
//                   _buildCategoryTabs(),
//                   const SizedBox(height: 12),
//                   _buildFilterSection(stones.length),
//                   const SizedBox(height: 11),
//                   _buildSummary(
//                     total: stones.length,
//                     available: available,
//                     memo: memo,
//                     hold: hold,
//                   ),
//                   const SizedBox(height: 15),
//                   _buildResultsHeader(stones.length),
//                   const SizedBox(height: 9),
//                   if (stones.isEmpty)
//                     _buildEmptyState()
//                   else
//                     ...stones.map(
//                           (stone) => Padding(
//                         padding: const EdgeInsets.only(bottom: 8),
//                         child: _StockCard(
//                           item: stone,
//                           onTap: () => _openStone(stone),
//                         ),
//                       ),
//                     ),
//                   const SizedBox(height: 10),
//                 ],
//               ),
//             ),
//           ],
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
//         children: List.generate(_categories.length, (index) {
//           final selected = _selectedCategory == index;
//
//           return Expanded(
//             child: GestureDetector(
//               onTap: () {
//                 setState(() {
//                   _selectedCategory = index;
//                 });
//               },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 height: 50,
//                 margin: const EdgeInsets.symmetric(horizontal: 2),
//                 decoration: BoxDecoration(
//                   gradient: selected
//                       ? const LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Color(0xFFDDAE55),
//                       Color(0xFFBC8427),
//                     ],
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
//                       _categoryIcons[index],
//                       size: 17,
//                       color: selected ? Colors.white : AppColors.navy,
//                     ),
//                     const SizedBox(height: 3),
//                     Padding(
//                       padding: const EdgeInsets.symmetric(horizontal: 2),
//                       child: Text(
//                         _categories[index],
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
//   Widget _buildFilterSection(int resultCount) {
//     return Container(
//       padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: AppColors.border),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.navy.withValues(alpha: 0.035),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: GestureDetector(
//         onTap: (){
//           setState(() {
//             _isFilterExpanded = !_isFilterExpanded;
//           });
//         },
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             // Header
//             Row(
//               children: [
//                 const Icon(Icons.filter_alt_rounded, color: AppColors.navy, size: 16),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: Text(
//                     'Search Filters',
//                     style: TextStyle(
//                       fontFamily: FontFamily.montserratBold,
//                       fontSize: 11.5,
//                       color: AppColors.text,
//                     ),
//                   ),
//                 ),
//                 if (_savedFilters != null) ...[
//                   GestureDetector(
//                     onTap: _applySavedFilters,
//                     child: Text(
//                       'Saved',
//                       style: TextStyle(
//                         fontFamily: FontFamily.montserratBold,
//                         fontSize: 10,
//                         color: AppColors.green,
//                       ),
//                     ),
//                   ),
//                   const SizedBox(width: 10),
//                 ],
//                 GestureDetector(
//                   onTap: _resetFilters,
//                   child: Row(
//                     children: [
//                       Text(
//                         'Clear All',
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: 10,
//                           color: AppColors.blue,
//                         ),
//                       ),
//                       const SizedBox(width: 3),
//                       const Icon(Icons.refresh_rounded, size: 13, color: AppColors.blue),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(width: 5),
//                 Icon(
//                   _isFilterExpanded
//                       ? Icons.keyboard_arrow_up_rounded
//                       : Icons.keyboard_arrow_down_rounded,
//                   size: 19,
//                   color: AppColors.muted,
//                 ),
//               ],
//             ),
//
//             if (_isFilterExpanded) ...[
//               const SizedBox(height: 10),
//
//               // Stone / Certificate No.
//               _buildSearchField(),
//
//               // Shape
//               _sectionLabel('Shape'),
//               _buildShapeGrid(),
//
//               // Carat
//               _sectionLabel('Carat'),
//               _buildCaratSection(),
//
//               // Color
//               _buildColorSection(),
//
//               // Clarity
//               _sectionLabel('Clarity'),
//               _chipWrap('Clarity'),
//
//               // Availability + quick
//               _sectionLabel('Availability'),
//               _chipWrap('Availability'),
//               const SizedBox(height: 8),
//               _chipWrap('Quick'),
//
//               // Cut
//               _sectionLabel('Cut'),
//               _chipWrap('Cut'),
//
//               // More filters toggle
//               const SizedBox(height: 12),
//               GestureDetector(
//                 onTap: () => setState(() => _showMoreFilters = !_showMoreFilters),
//                 child: Container(
//                   height: 34,
//                   width: double.infinity,
//                   decoration: BoxDecoration(
//                     color: const Color(0xFFF5F7FC),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(color: AppColors.border),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Text(
//                         _showMoreFilters ? 'Less Filters' : 'More Filters',
//                         style: TextStyle(
//                           fontFamily: FontFamily.montserratBold,
//                           fontSize: 10.5,
//                           color: AppColors.navy,
//                         ),
//                       ),
//                       const SizedBox(width: 4),
//                       Icon(
//                         _showMoreFilters
//                             ? Icons.keyboard_arrow_up_rounded
//                             : Icons.keyboard_arrow_down_rounded,
//                         size: 18,
//                         color: AppColors.navy,
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//
//               if (_showMoreFilters) ..._buildMoreFilters(),
//
//               const SizedBox(height: 14),
//               _buildFilterActionsV2(resultCount),
//             ],
//           ],
//         ),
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
//       for (final d in _rangeDefs) ...[
//         _sectionLabel(d.label),
//         _buildRangeRow(
//           _rangeCtrls[d.key]![0],
//           _rangeCtrls[d.key]![1],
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
//       controller: _searchCtrl,
//       onChanged: (_) => setState(() {}),
//       style: const TextStyle(fontSize: 11.5, color: AppColors.text),
//       decoration: _fieldDecoration('Stone / Certificate No.').copyWith(
//         prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.navy),
//         prefixIconConstraints: const BoxConstraints(minWidth: 36),
//         suffixIcon: _searchCtrl.text.isEmpty
//             ? null
//             : GestureDetector(
//           onTap: () => setState(_searchCtrl.clear),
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
//     final options = _chipOptions[key]!;
//     return Wrap(
//       spacing: 6,
//       runSpacing: 6,
//       children: [
//         for (final o in options)
//           _buildChip(o, _multi[key]!.contains(o), () => _toggle(key, o)),
//       ],
//     );
//   }
//
//   // Shape ------------------------------------------------------------------
//
//   Widget _buildShapeGrid() {
//     final shown = _showAllShapes ? _shapes : _shapes.sublist(0, 5);
//
//     return Column(
//       children: [
//         LayoutBuilder(
//           builder: (context, c) {
//             const gap = 7.0;
//             final w = (c.maxWidth - gap * 4) / 5;
//             return Wrap(
//               spacing: gap,
//               runSpacing: gap,
//               children: [
//                 for (final s in shown) _shapeTile(s, w),
//               ],
//             );
//           },
//         ),
//         GestureDetector(
//           onTap: () => setState(() => _showAllShapes = !_showAllShapes),
//           child: Padding(
//             padding: const EdgeInsets.only(top: 4),
//             child: Icon(
//               _showAllShapes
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
//     final selected = _selectedShapes.contains(shape);
//
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           if (!_selectedShapes.remove(shape)) _selectedShapes.add(shape);
//         });
//       },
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
//   Widget _buildCaratRanges() {
//     return Column(
//       children: [
//         for (int i = 0; i < _caratRanges.length; i++)
//           Padding(
//             padding: EdgeInsets.only(bottom: i == _caratRanges.length - 1 ? 0 : 8),
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _buildRangeRow(
//                     _caratRanges[i][0],
//                     _caratRanges[i][1],
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 if (i == 0)
//                   _roundIconButton(
//                     Icons.add_rounded,
//                         () {
//                       if (_caratRanges.length >= 5) return;
//                       setState(() {
//                         _caratRanges.add([
//                           TextEditingController(),
//                           TextEditingController(),
//                         ]);
//                       });
//                     },
//                   )
//                 else
//                   _roundIconButton(
//                     Icons.remove_rounded,
//                         () {
//                       setState(() {
//                         for (final c in _caratRanges[i]) {
//                           c.dispose();
//                         }
//                         _caratRanges.removeAt(i);
//                       });
//                     },
//                   ),
//               ],
//             ),
//           ),
//       ],
//     );
//   }
//
//   // Carat: From / To + "+" (opens dialog) + "x" (clear) ---------------------
//
//   Widget _buildCaratSection() {
//     final hasAny = _selectedCaratRanges.isNotEmpty ||
//         _caratRanges.first[0].text.isNotEmpty ||
//         _caratRanges.first[1].text.isNotEmpty;
//
//     final sortedSelected = _caratBuckets.keys
//         .where(_selectedCaratRanges.contains)
//         .toList();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           children: [
//             Expanded(
//               child: _buildRangeRow(
//                 _caratRanges.first[0],
//                 _caratRanges.first[1],
//               ),
//             ),
//             const SizedBox(width: 8),
//             _roundIconButton(Icons.add_rounded, _showCaratDialog),
//             if (hasAny) ...[
//               const SizedBox(width: 6),
//               _roundIconButton(Icons.close_rounded, () {
//                 setState(() {
//                   _selectedCaratRanges.clear();
//                   _caratRanges.first[0].clear();
//                   _caratRanges.first[1].clear();
//                 });
//               }),
//             ],
//           ],
//         ),
//         if (sortedSelected.isNotEmpty) ...[
//           const SizedBox(height: 8),
//           Wrap(
//             spacing: 6,
//             runSpacing: 6,
//             children: [
//               for (final k in sortedSelected)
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
//                         onTap: () =>
//                             setState(() => _selectedCaratRanges.remove(k)),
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
//   Future<void> _showCaratDialog() async {
//     FocusScope.of(context).unfocus();
//
//     final temp = {..._selectedCaratRanges};
//     final keys = _caratBuckets.keys.toList();
//
//     final result = await showDialog<Set<String>>(
//       context: context,
//       builder: (ctx) {
//         return StatefulBuilder(
//           builder: (ctx, setD) {
//             final allSelected = temp.length == keys.length;
//
//             Widget row(String label, bool value, VoidCallback onTap,
//                 {bool bold = false}) {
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
//     if (result != null) {
//       setState(() {
//         _selectedCaratRanges
//           ..clear()
//           ..addAll(result);
//       });
//     }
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
//     Widget field(TextEditingController c, String hint) {
//       return Expanded(
//         child: TextField(
//           controller: c,
//           onChanged: (_) => setState(() {}),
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
//     final options = _isWhiteColor ? _whiteColors : _fancyColors;
//
//     Widget radio(String label, bool white) {
//       final selected = _isWhiteColor == white;
//       return GestureDetector(
//         onTap: () {
//           if (_isWhiteColor == white) return;
//           setState(() {
//             _isWhiteColor = white;
//             _selectedColors.clear();
//           });
//         },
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
//             for (final c in options)
//               _buildChip(c, _selectedColors.contains(c), () {
//                 setState(() {
//                   if (!_selectedColors.remove(c)) _selectedColors.add(c);
//                 });
//               }),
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
//           value: _selectedLocation,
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
//           items: _locations
//               .map((l) => DropdownMenuItem<String>(value: l, child: Text(l)))
//               .toList(),
//           onChanged: (v) => setState(() => _selectedLocation = v),
//         ),
//       ),
//     );
//   }
//
//   // Save / Reset / Search --------------------------------------------------
//
//   Widget _buildFilterActions(int resultCount) {
//     Widget action(IconData icon, String label, VoidCallback onTap) {
//       return Expanded(
//         child: GestureDetector(
//           onTap: onTap,
//           child: Container(
//             height: 40,
//             decoration: BoxDecoration(
//               color: const Color(0xFFF5F7FC),
//               borderRadius: BorderRadius.circular(10),
//               border: Border.all(color: AppColors.border),
//             ),
//             child: Row(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 Icon(icon, size: 16, color: AppColors.navy),
//                 const SizedBox(width: 5),
//                 Text(
//                   label,
//                   style: TextStyle(
//                     fontFamily: FontFamily.montserratBold,
//                     fontSize: 10,
//                     color: AppColors.navy,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Row(
//       children: [
//         action(Icons.save_outlined, 'SAVE', _saveFilters),
//         const SizedBox(width: 8),
//         action(Icons.refresh_rounded, 'RESET', _resetFilters),
//         const SizedBox(width: 8),
//         action(Icons.search_rounded, 'SEARCH ($resultCount)', _onSearch),
//       ],
//     );
//   }
//
//   // Save / Reset / Search (app style) --------------------------------------
//
//   Widget _buildFilterActionsV2(int resultCount) {
//     const gold = Color(0xFFC99435);
//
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
//           outlined(
//             icon: Icons.bookmark_border_rounded,
//             label: 'Save',
//             color: gold,
//             borderColor: gold,
//             onTap: _saveFilters,
//           ),
//           const SizedBox(width: 8),
//           outlined(
//             icon: Icons.refresh_rounded,
//             label: 'Reset',
//             color: AppColors.navy,
//             borderColor: AppColors.border,
//             onTap: _resetFilters,
//           ),
//           const SizedBox(width: 8),
//           Expanded(
//             child: Material(
//               color: AppColors.navy,
//               borderRadius: BorderRadius.circular(10),
//               elevation: 2,
//               shadowColor: AppColors.navy.withValues(alpha: 0.25),
//               child: InkWell(
//                 onTap: _onSearch,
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
//   Widget _buildResultsHeader(int count) {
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
//           onTap: _onExport,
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
//
//   // -------------------------------------------------------------------------
//   // Helpers
//   // -------------------------------------------------------------------------
//
//   static String _statusLabel(StockStatus status) {
//     switch (status) {
//       case StockStatus.available:
//         return 'Available';
//       case StockStatus.memo:
//         return 'Memo';
//       case StockStatus.hold:
//         return 'Hold';
//     }
//   }
// }
//
// // ---------------------------------------------------------------------------
// // Status Style
// // ---------------------------------------------------------------------------
//
// class _StatusStyle {
//   final String label;
//   final Color color;
//
//   const _StatusStyle(this.label, this.color);
// }
//
// // ---------------------------------------------------------------------------
// // Summary Item
// // ---------------------------------------------------------------------------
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
//
// // ---------------------------------------------------------------------------
// // Stock Card
// // ---------------------------------------------------------------------------
//
// class _StockCard extends StatelessWidget {
//   final StockItem item;
//   final VoidCallback? onTap;
//
//   const _StockCard({
//     required this.item,
//     this.onTap,
//   });
//
//   static const Color _navy = Color(0xFF14233E);
//   static const Color _blue = Color(0xFF1F6FEB);
//   static const Color _border = Color(0xFFE8EBF2);
//
//   @override
//   Widget build(BuildContext context) {
//     final status = _getStatusStyle(item.status);
//
//     return Material(
//       color: Colors.transparent,
//       child: InkWell(
//         onTap: onTap,
//         borderRadius: BorderRadius.circular(12),
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: _border),
//             boxShadow: [
//               BoxShadow(
//                 color: _navy.withValues(alpha: 0.035),
//                 blurRadius: 7,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(12),
//             child: Stack(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.only(left: 4),
//                   child: Row(
//                     children: [
//                       Expanded(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             Padding(
//                               padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     flex: 3,
//                                     child: _stoneInfoCell(
//                                       'STONE ID',
//                                       item.id,
//                                       valueColor: _blue,
//                                     ),
//                                   ),
//                                   Expanded(
//                                     flex: 2,
//                                     child: _stoneInfoCell('SHAPE', item.shape),
//                                   ),
//                                   Expanded(
//                                     flex: 2,
//                                     child: _stoneInfoCell('CARAT', item.carat),
//                                   ),
//                                   const SizedBox(width: 3),
//                                   _StatusBadge(
//                                     label: status.label,
//                                     color: status.color,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             _stoneDivider(),
//                             Padding(
//                               padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: _stoneInfoCell('COLOR', item.color),
//                                   ),
//                                   Expanded(
//                                     child: _stoneInfoCell(
//                                         'CLARITY', item.clarity),
//                                   ),
//                                   Expanded(
//                                     child: _stoneInfoCell('CUT', item.cut),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             _stoneDivider(),
//                             Padding(
//                               padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
//                               child: Row(
//                                 children: [
//                                   Expanded(
//                                     child: _stoneInfoCell(
//                                       'RAP RATE',
//                                       item.rapRate,
//                                     ),
//                                   ),
//                                   Expanded(
//                                     child: _stoneInfoCell(
//                                       'AMOUNT',
//                                       item.amount,
//                                       valueColor: _blue,
//                                       valueSize: 12,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       const Padding(
//                         padding: EdgeInsets.only(right: 4),
//                         child: Icon(
//                           Icons.chevron_right_rounded,
//                           size: 26,
//                           color: Color(0xFF858EA2),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Positioned(
//                   left: 0,
//                   top: 0,
//                   bottom: 0,
//                   width: 4,
//                   child: Container(color: const Color(0xFFF2C51D)),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _stoneInfoCell(
//       String label,
//       dynamic value, {
//         Color? valueColor,
//         double valueSize = 11,
//       }) {
//     final displayValue = value == null || value.toString().trim().isEmpty
//         ? '-'
//         : value.toString();
//
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         Text(
//           label,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: const TextStyle(
//             fontSize: 8,
//             fontWeight: FontWeight.w500,
//             color: Color(0xFF9299A8),
//             letterSpacing: 0.2,
//           ),
//         ),
//         const SizedBox(height: 2),
//         Text(
//           displayValue,
//           maxLines: 1,
//           overflow: TextOverflow.ellipsis,
//           style: TextStyle(
//             fontSize: valueSize,
//             fontWeight: FontWeight.w500,
//             color: valueColor ?? _navy,
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _stoneDivider() => Container(height: 0.7, color: _border);
//
//   static _StatusStyle _getStatusStyle(StockStatus status) {
//     switch (status) {
//       case StockStatus.available:
//         return const _StatusStyle('Available', Color(0xFF269B5B));
//       case StockStatus.memo:
//         return const _StatusStyle('Memo', Color(0xFFEF9B32));
//       case StockStatus.hold:
//         return const _StatusStyle('Hold', Color(0xFF9652D4));
//     }
//   }
// }
//
// class _StatusBadge extends StatelessWidget {
//   final String label;
//   final Color color;
//
//   const _StatusBadge({required this.label, required this.color});
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.12),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(Icons.check_circle, size: 10, color: color),
//           const SizedBox(width: 3),
//           Text(
//             label,
//             style: TextStyle(
//               fontSize: 9,
//               fontWeight: FontWeight.bold,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:diamax_flutter/screens/admin/stock/stone_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../models/stock_model.dart';
import '../../../providers/stock_provider.dart';
import '../../../utills/app_colors.dart';
import '../../../utills/app_font.dart';
import '../../../utills/app_images.dart';
import '../dashboard/CommonScaffold.dart';
import 'export_to_excel_screen.dart';


// ---------------------------------------------------------------------------
// Stock Search Screen (UI only - all state lives in StockProvider)
// ---------------------------------------------------------------------------

class StockScreen extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const StockScreen({super.key, this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<StockProvider>(
      create: (_) => StockProvider(),
      child: Consumer<StockProvider>(
        builder: (_, provider, __) => _StockBody(c: provider,onMenuTap: onMenuTap,),
      ),
    );
  }
}

class _StockBody extends StatelessWidget {
  final VoidCallback? onMenuTap;

  const _StockBody({required this.c, this.onMenuTap});

  final StockProvider c;


  // -------------------------------------------------------------------------
  // Navigation
  // -------------------------------------------------------------------------

  void _onSearch(BuildContext context) {
    FocusScope.of(context).unfocus();
    c.collapseFilters();
  }

  void _onSave(BuildContext context) {
    FocusScope.of(context).unfocus();
    c.saveFilters();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Filters saved'),
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _onExport(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ExportToExcelScreen(
          selectedRecords: c.filteredStones.length,
          onDownloadTap: () {
            // Connect Excel download functionality here.
          },
          onShareTap: () {
            // Connect Excel sharing functionality here.
          },
        ),
      ),
    );
  }

  void _openStone(BuildContext context, StockItem stone) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => StoneDetailScreen(item: stone),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Build
  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: 'Stock Search',
      onMenuTap: onMenuTap,
      body: Container(
        color: AppColors.background,
        child: Builder(
          builder: (_) {
            final stones = c.filteredStones;

            return ListView(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 110),
              children: [
                _buildCategoryTabs(),
                const SizedBox(height: 12),
                _buildFilterSection(context, stones.length),
                const SizedBox(height: 11),
                _buildSummary(
                  total: stones.length,
                  available: c.countOf(stones, StockStatus.available),
                  memo: c.countOf(stones, StockStatus.memo),
                  hold: c.countOf(stones, StockStatus.hold),
                ),
                const SizedBox(height: 15),
                _buildResultsHeader(context, stones.length),
                const SizedBox(height: 9),
                if (stones.isEmpty)
                  _buildEmptyState()
                else
                  ...stones.map(
                        (stone) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _StockCard(
                        item: stone,
                        onTap: () => _openStone(context, stone),
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
              ],
            );
          },
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Category Tabs
  // -------------------------------------------------------------------------

  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(StockProvider.categories.length, (index) {
          final selected = c.selectedCategory == index;

          return Expanded(
            child: GestureDetector(
              onTap: () => c.setCategory(index),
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
                    color: selected ? Colors.transparent : AppColors.border,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      StockProvider.categoryIcons[index],
                      size: 17,
                      color: selected ? Colors.white : AppColors.navy,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        StockProvider.categories[index],
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          height: 1.1,
                          color: selected ? Colors.white : AppColors.text,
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

  // -------------------------------------------------------------------------
  // Filter Section
  // -------------------------------------------------------------------------

  Widget _buildFilterSection(BuildContext context, int resultCount) {
    return Container(
      padding: const EdgeInsets.fromLTRB(11, 10, 11, 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.035),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              const Icon(Icons.filter_alt_rounded, color: AppColors.navy, size: 16),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Search Filters',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 11.5,
                    color: AppColors.text,
                  ),
                ),
              ),
              if (c.savedFilters != null) ...[
                GestureDetector(
                  onTap: c.applySavedFilters,
                  child: Text(
                    'Saved',
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      fontSize: 10,
                      color: AppColors.green,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              GestureDetector(
                onTap: c.resetFilters,
                child: Row(
                  children: [
                    Text(
                      'Clear All',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 10,
                        color: AppColors.blue,
                      ),
                    ),
                    const SizedBox(width: 3),
                    const Icon(Icons.refresh_rounded, size: 13, color: AppColors.blue),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              GestureDetector(
                onTap: c.toggleFilterExpanded,
                child: Icon(
                  c.isFilterExpanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  size: 19,
                  color: AppColors.muted,
                ),
              ),
            ],
          ),

          if (c.isFilterExpanded) ...[
            const SizedBox(height: 10),

            _buildSearchField(),

            _sectionLabel('Shape'),
            _buildShapeGrid(),

            _sectionLabel('Carat'),
            _buildCaratSection(context),

            _buildColorSection(),

            _sectionLabel('Clarity'),
            _chipWrap('Clarity'),

            _sectionLabel('Availability'),
            _chipWrap('Availability'),
            const SizedBox(height: 8),
            _chipWrap('Quick'),

            _sectionLabel('Cut'),
            _chipWrap('Cut'),

            const SizedBox(height: 12),
            GestureDetector(
              onTap: c.toggleMoreFilters,
              child: Container(
                height: 34,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F7FC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      c.showMoreFilters ? 'Less Filters' : 'More Filters',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 10.5,
                        color: AppColors.navy,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Icon(
                      c.showMoreFilters
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppColors.navy,
                    ),
                  ],
                ),
              ),
            ),

            if (c.showMoreFilters) ..._buildMoreFilters(),

            const SizedBox(height: 14),
            _buildFilterActions(context, resultCount),
          ],
        ],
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
      _buildLocationDropdown(),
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
      padding: const EdgeInsets.only(top: 14, bottom: 7, left: 2),
      child: Text(
        text,
        style: TextStyle(
          fontFamily: FontFamily.montserratBold,
          fontSize: 10.5,
          color: AppColors.text,
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint, {String? prefix}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      prefixText: prefix,
      hintStyle: const TextStyle(fontSize: 10.5, color: AppColors.muted),
      filled: true,
      fillColor: const Color(0xFFF8F9FC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.navy, width: 1.2),
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      controller: c.searchCtrl,
      onChanged: (_) => c.onFieldChanged(),
      style: const TextStyle(fontSize: 11.5, color: AppColors.text),
      decoration: _fieldDecoration('Stone / Certificate No.').copyWith(
        prefixIcon: const Icon(Icons.search_rounded, size: 18, color: AppColors.navy),
        prefixIconConstraints: const BoxConstraints(minWidth: 36),
        suffixIcon: c.searchCtrl.text.isEmpty
            ? null
            : GestureDetector(
          onTap: c.clearSearchText,
          child: const Icon(Icons.close_rounded, size: 16, color: AppColors.muted),
        ),
      ),
    );
  }

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: selected ? AppColors.navy : AppColors.border),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            fontSize: 9.5,
            color: selected ? Colors.white : AppColors.text,
          ),
        ),
      ),
    );
  }

  Widget _chipWrap(String key) {
    final options = StockProvider.chipOptions[key]!;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final o in options)
          _buildChip(
            o,
            c.multi[key]!.contains(o),
                () => c.toggleChip(key, o),
          ),
      ],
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
          builder: (context, box) {
            const gap = 7.0;
            final w = (box.maxWidth - gap * 4) / 5;
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [for (final s in shown) _shapeTile(s, w)],
            );
          },
        ),
        GestureDetector(
          onTap: c.toggleShowAllShapes,
          child: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Icon(
              c.showAllShapes
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }

  Widget _shapeTile(String shape, double width) {
    final selected = c.selectedShapes.contains(shape);

    return GestureDetector(
      onTap: () => c.toggleShape(shape),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        width: width,
        height: 52,
        decoration: BoxDecoration(
          color: selected ? AppColors.navy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: selected ? AppColors.navy : AppColors.border),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // TODO: Replace with shape asset images (AppImages) when available.
            Icon(
              Icons.diamond_outlined,
              size: 20,
              color: selected ? Colors.white : AppColors.navy,
            ),
            const SizedBox(height: 3),
            Text(
              shape.toUpperCase(),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 7,
                color: selected ? Colors.white : AppColors.text,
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
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final k in selected)
                Container(
                  padding: const EdgeInsets.fromLTRB(10, 5, 6, 5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF6E5),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE9CC93)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        k,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 9.5,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(width: 4),
                      GestureDetector(
                        onTap: () => c.removeCaratRange(k),
                        child: const Icon(
                          Icons.close_rounded,
                          size: 13,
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

    // Local, temporary selection - applied to controller only on Done.
    final temp = {...c.selectedCaratRanges};
    final keys = StockProvider.caratBuckets.keys.toList();

    final result = await showDialog<Set<String>>(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setD) {
            final allSelected = temp.length == keys.length;

            Widget row(
                String label,
                bool value,
                VoidCallback onTap, {
                  bool bold = false,
                }) {
              return InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 7),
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
                          side: const BorderSide(color: AppColors.muted, width: 1.2),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Text(
                        label,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: bold ? 12 : 12.5,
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
              insetPadding: const EdgeInsets.symmetric(horizontal: 28),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
                    }, bold: true),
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
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(ctx),
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: const Color(0xFFE3E5EA),
                                foregroundColor: AppColors.muted,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratBold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: ElevatedButton(
                              onPressed: () => Navigator.pop(ctx, temp),
                              style: ElevatedButton.styleFrom(
                                elevation: 2,
                                backgroundColor: AppColors.navy,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                'Done',
                                style: TextStyle(
                                  fontFamily: FontFamily.montserratBold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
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
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F7FC),
          shape: BoxShape.circle,
          border: Border.all(color: AppColors.border),
        ),
        child: Icon(icon, size: 18, color: AppColors.navy),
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
          style: const TextStyle(fontSize: 11, color: AppColors.text),
          decoration: _fieldDecoration(hint, prefix: prefix),
        ),
      );
    }

    return Row(
      children: [
        field(from, 'From'),
        const SizedBox(width: 9),
        field(to, 'To'),
      ],
    );
  }

  // Color ------------------------------------------------------------------

  Widget _buildColorSection() {
    final options =
    c.isWhiteColor ? StockProvider.whiteColors : StockProvider.fancyColors;

    Widget radio(String label, bool white) {
      final selected = c.isWhiteColor == white;
      return GestureDetector(
        onTap: () => c.setColorType(white: white),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              size: 17,
              color: selected ? AppColors.navy : AppColors.muted,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 10,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 14, bottom: 7, left: 2),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Color',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10.5,
                    color: AppColors.text,
                  ),
                ),
              ),
              radio('White', true),
              const SizedBox(width: 14),
              radio('Fancy', false),
            ],
          ),
        ),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final col in options)
              _buildChip(
                col,
                c.selectedColors.contains(col),
                    () => c.toggleColor(col),
              ),
          ],
        ),
      ],
    );
  }

  // Location ---------------------------------------------------------------

  Widget _buildLocationDropdown() {
    return Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.border),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: c.selectedLocation,
          isExpanded: true,
          isDense: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            size: 18,
            color: AppColors.navy,
          ),
          hint: const Text(
            'Select Location',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.text,
          ),
          items: StockProvider.locations
              .map((l) => DropdownMenuItem<String>(value: l, child: Text(l)))
              .toList(),
          onChanged: c.setLocation,
        ),
      ),
    );
  }

  // Save / Reset / Search --------------------------------------------------

  Widget _buildFilterActions(BuildContext context, int resultCount) {
    Widget outlined({
      required IconData icon,
      required String label,
      required Color color,
      required Color borderColor,
      required VoidCallback onTap,
    }) {
      return Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 16, color: color),
                const SizedBox(width: 5),
                Text(
                  label,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10.5,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.only(top: 12),
      decoration: const BoxDecoration(
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          outlined(
            icon: Icons.bookmark_border_rounded,
            label: 'Save',
            color: AppColors.gold,
            borderColor: AppColors.gold,
            onTap: () => _onSave(context),
          ),
          const SizedBox(width: 8),
          outlined(
            icon: Icons.refresh_rounded,
            label: 'Reset',
            color: AppColors.navy,
            borderColor: AppColors.border,
            onTap: c.resetFilters,
          ),
          const SizedBox(width: 8),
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
                  height: 44,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.search_rounded,
                        size: 17,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Search',
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 11.5,
                          color: Colors.white,
                        ),
                      ),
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
                            fontSize: 9.5,
                            color: Colors.white,
                          ),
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
    );
  }

  // -------------------------------------------------------------------------
  // Summary Statistics
  // -------------------------------------------------------------------------

  Widget _buildSummary({
    required int total,
    required int available,
    required int memo,
    required int hold,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SummaryItem(
              icon: Icons.diamond_rounded,
              count: total,
              label: 'Total',
              color: AppColors.blue,
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _SummaryItem(
              icon: Icons.check_circle_rounded,
              count: available,
              label: 'Available',
              color: AppColors.green,
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _SummaryItem(
              icon: Icons.access_time_filled_rounded,
              count: memo,
              label: 'Memo',
              color: AppColors.orange,
            ),
          ),
          _summaryDivider(),
          Expanded(
            child: _SummaryItem(
              icon: Icons.pause_circle_filled_rounded,
              count: hold,
              label: 'Hold',
              color: AppColors.purple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryDivider() {
    return Container(width: 1, height: 36, color: AppColors.border);
  }

  // -------------------------------------------------------------------------
  // Results Header
  // -------------------------------------------------------------------------

  Widget _buildResultsHeader(BuildContext context, int count) {
    return Row(
      children: [
        Expanded(
          child: Text(
            'Search Results ($count Stones)',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 12.5,
              color: AppColors.text,
            ),
          ),
        ),
        GestureDetector(
          onTap: () => _onExport(context),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF5ED),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFC8E6D0), width: 1),
            ),
            child: Row(
              children: [
                const Icon(Icons.table_view_rounded, size: 14, color: AppColors.green),
                const SizedBox(width: 4),
                Text(
                  'Export Excel',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 9.5,
                    color: AppColors.green,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // Empty State
  // -------------------------------------------------------------------------

  Widget _buildEmptyState() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 35),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        children: [
          const Icon(Icons.search_off_rounded, size: 38, color: AppColors.muted),
          const SizedBox(height: 9),
          Text(
            'No Stones Found',
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              fontSize: 13,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Try changing your search filters.',
            style: TextStyle(fontSize: 10.5, color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Status Style
// ---------------------------------------------------------------------------

class _StatusStyle {
  final String label;
  final Color color;

  const _StatusStyle(this.label, this.color);
}

// ---------------------------------------------------------------------------
// Summary Item
// ---------------------------------------------------------------------------

class _SummaryItem extends StatelessWidget {
  final IconData icon;
  final int count;
  final String label;
  final Color color;

  const _SummaryItem({
    required this.icon,
    required this.count,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: 14,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        FittedBox(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 9,
              color: Color(0xFF68738A),
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Stock Card
// ---------------------------------------------------------------------------

class _StockCard extends StatelessWidget {
  final StockItem item;
  final VoidCallback? onTap;

  const _StockCard({
    required this.item,
    this.onTap,
  });

  static const Color _navy = Color(0xFF14233E);
  static const Color _blue = Color(0xFF1F6FEB);
  static const Color _border = Color(0xFFE8EBF2);

  @override
  Widget build(BuildContext context) {
    final status = _getStatusStyle(item.status);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _border),
            boxShadow: [
              BoxShadow(
                color: _navy.withValues(alpha: 0.035),
                blurRadius: 7,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    flex: 3,
                                    child: _stoneInfoCell(
                                      'STONE ID',
                                      item.id,
                                      valueColor: _blue,
                                    ),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell('SHAPE', item.shape),
                                  ),
                                  Expanded(
                                    flex: 2,
                                    child: _stoneInfoCell('CARAT', item.carat),
                                  ),
                                  const SizedBox(width: 3),
                                  _StatusBadge(
                                    label: status.label,
                                    color: status.color,
                                  ),
                                ],
                              ),
                            ),
                            _stoneDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _stoneInfoCell('COLOR', item.color),
                                  ),
                                  Expanded(
                                    child:
                                    _stoneInfoCell('CLARITY', item.clarity),
                                  ),
                                  Expanded(
                                    child: _stoneInfoCell('CUT', item.cut),
                                  ),
                                ],
                              ),
                            ),
                            _stoneDivider(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(8, 6, 4, 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _stoneInfoCell(
                                      'RAP RATE',
                                      item.rapRate,
                                    ),
                                  ),
                                  Expanded(
                                    child: _stoneInfoCell(
                                      'AMOUNT',
                                      item.amount,
                                      valueColor: _blue,
                                      valueSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.only(right: 4),
                        child: Icon(
                          Icons.chevron_right_rounded,
                          size: 26,
                          color: Color(0xFF858EA2),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  width: 4,
                  child: Container(color: const Color(0xFFF2C51D)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _stoneInfoCell(
      String label,
      dynamic value, {
        Color? valueColor,
        double valueSize = 11,
      }) {
    final displayValue = value == null || value.toString().trim().isEmpty
        ? '-'
        : value.toString();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 8,
            fontWeight: FontWeight.w500,
            color: Color(0xFF9299A8),
            letterSpacing: 0.2,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          displayValue,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: valueSize,
            fontWeight: FontWeight.w500,
            color: valueColor ?? _navy,
          ),
        ),
      ],
    );
  }

  Widget _stoneDivider() => Container(height: 0.7, color: _border);

  static _StatusStyle _getStatusStyle(StockStatus status) {
    switch (status) {
      case StockStatus.available:
        return const _StatusStyle('Available', Color(0xFF269B5B));
      case StockStatus.memo:
        return const _StatusStyle('Memo', Color(0xFFEF9B32));
      case StockStatus.hold:
        return const _StatusStyle('Hold', Color(0xFF9652D4));
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const _StatusBadge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.check_circle, size: 10, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}