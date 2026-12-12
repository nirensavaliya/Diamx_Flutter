import 'package:flutter/material.dart';

class JewelleryStockItem {
  final int id;
  final String jewelleryNo;
  final String name;
  final String type; // Ring, Chain, Bracelet...
  final String subType;
  final String lab;
  final String labReportNo;
  final String size;
  final String location;
  final String status;

  // Metal
  final String metal;
  final double metalWeight;
  final double extraMetalWeight;
  final String extraMetalName;
  final double grossWeight;
  final double metalRate;
  final double metalAmt;
  final double extraMetalAmt;

  // Diamond
  final String shape;
  final String color;
  final String clarity;
  final String diamondType;
  final String growthType;
  final int stonePcs;
  final double stoneWeight;
  final double diamondRate;
  final double stoneCost;

  // Price
  final double price; // final price

  // Media (abhi dummy me khali; API aane par URL aayega)
  final String image;
  final String video;

  const JewelleryStockItem({
    required this.id,
    required this.jewelleryNo,
    required this.name,
    required this.type,
    required this.subType,
    required this.lab,
    required this.labReportNo,
    required this.size,
    required this.location,
    required this.status,
    required this.metal,
    required this.metalWeight,
    required this.extraMetalWeight,
    required this.extraMetalName,
    required this.grossWeight,
    required this.metalRate,
    required this.metalAmt,
    required this.extraMetalAmt,
    required this.shape,
    required this.color,
    required this.clarity,
    required this.diamondType,
    required this.growthType,
    required this.stonePcs,
    required this.stoneWeight,
    required this.diamondRate,
    required this.stoneCost,
    required this.price,
    this.image = '',
    this.video = '',
  });

  bool get hasImage => image.trim().isNotEmpty;
  bool get hasVideo => video.trim().isNotEmpty;
}

class JewelleryStockSummary {
  final int pieces;
  final double metalWeight;
  final double stoneWeight;
  final double totalPrice;

  const JewelleryStockSummary({
    required this.pieces,
    required this.metalWeight,
    required this.stoneWeight,
    required this.totalPrice,
  });

  factory JewelleryStockSummary.from(List<JewelleryStockItem> items) {
    return JewelleryStockSummary(
      pieces: items.length,
      metalWeight: items.fold(0.0, (s, e) => s + e.metalWeight),
      stoneWeight: items.fold(0.0, (s, e) => s + e.stoneWeight),
      totalPrice: items.fold(0.0, (s, e) => s + e.price),
    );
  }
}

/// Status ke hisaab se color (Available, On Memo, Hold, Sold...)
Color jewelleryStockStatusColor(String raw) {
  final up = raw.toUpperCase();
  if (up.contains('AVAILABLE')) return const Color(0xFF269B5B);
  if (up.contains('MEMO')) return const Color(0xFFEF9B32);
  if (up.contains('HOLD')) return const Color(0xFF9652D4);
  if (up.contains('SOLD')) return const Color(0xFFD64545);
  return const Color(0xFF1F6FEB);
}

/// DUMMY DATA. Real API aane par is class ko hata kar fromJson wala
/// model use karna.
class JewelleryStockDummy {
  static double _r(double v) => double.parse(v.toStringAsFixed(2));

  static List<JewelleryStockItem> build({
    required List<String> categories,
    required List<String> metals,
    required List<String> shapes,
    required List<String> statuses,
    Map<String, List<String>> categorySubcategories = const {},
  }) {
    final cats = categories.isEmpty
        ? ['Ring', 'Chain', 'Bracelet', 'Pendant', 'Earring']
        : categories;
    final mets = metals.isEmpty ? ['G14K Y', 'G10K W', 'G18K R'] : metals;
    final shps = shapes.isEmpty ? ['RD', 'PR', 'OV'] : shapes;
    final stats = statuses.isEmpty ? ['Available', 'On Memo'] : statuses;

    const names = [
      'Eternity Band',
      'Solitaire Ring',
      'Tennis Bracelet',
      'Halo Pendant',
      'Stud Earrings',
      'Rope Chain',
      'Cluster Ring',
      'Floral Bangle',
      'Drop Earrings',
      'Infinity Pendant',
      'Cuban Chain',
      'Heart Pendant',
      'Twist Ring',
      'Vine Bracelet',
    ];
    const colors = ['D', 'E', 'F', 'G', 'H', 'I'];
    const clarities = ['VVS1', 'VVS2', 'VS1', 'VS2', 'SI1', 'SI2'];
    const labs = ['IGI', 'GIA', 'HRD'];
    const locations = ['SURAT', 'HK', 'MUMBAI'];
    const sizes = ['6', '7', '8', '16 inch', '18 inch', '7 inch'];
    const subTypes = ['Classic', 'Modern', 'Vintage', 'Fancy'];
    const types = ['NATURAL', 'LAB GROWN'];

    return List.generate(names.length, (i) {
      final metalWt = _r(3.5 + (i * 1.3) % 9);
      final hasExtra = i % 3 == 0;
      final extraWt = hasExtra ? _r(0.4 + (i % 4) * 0.3) : 0.0;
      final gross = _r(metalWt + extraWt);
      final metalRate = _r(55.0 + (i % 5) * 7);
      final metalAmt = _r(metalWt * metalRate);
      final extraAmt = hasExtra ? _r(extraWt * 12) : 0.0;
      final stoneWt = _r(0.25 + ((i * 37) % 21) / 10);
      final dRate = _r(450.0 + (i % 6) * 190);
      final stoneCost = _r(stoneWt * dRate);
      final isLab = i % 4 == 1;
      final type = cats[i % cats.length];
      final subs = categorySubcategories[type] ?? const <String>[];
      final subType = subs.isEmpty
          ? subTypes[i % subTypes.length]
          : subs[(i ~/ cats.length) % subs.length];

      return JewelleryStockItem(
        id: 1000 + i,
        jewelleryNo: 'JWL/${(241 + i).toString().padLeft(5, '0')}',
        name: subs.isEmpty ? names[i] : subType,
        type: type,
        subType: subType,
        lab: labs[i % labs.length],
        labReportNo: '${5001 + i * 7}',
        size: sizes[i % sizes.length],
        location: locations[i % locations.length],
        status: stats[i % stats.length],
        metal: mets[i % mets.length],
        metalWeight: metalWt,
        extraMetalWeight: extraWt,
        extraMetalName: hasExtra ? 'Copper' : '',
        grossWeight: gross,
        metalRate: metalRate,
        metalAmt: metalAmt,
        extraMetalAmt: extraAmt,
        shape: shps[i % shps.length],
        color: colors[i % colors.length],
        clarity: clarities[i % clarities.length],
        diamondType: types[isLab ? 1 : 0],
        growthType: isLab ? 'CVD' : '',
        stonePcs: 1 + (i % 7) * 3,
        stoneWeight: stoneWt,
        diamondRate: dRate,
        stoneCost: stoneCost,
        price: _r(metalAmt + extraAmt + stoneCost),
      );
    });
  }
}