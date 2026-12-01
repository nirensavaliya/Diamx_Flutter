// ---------------------------------------------------------------------------
// Stock models
// ---------------------------------------------------------------------------

enum StockStatus { available, memo, hold }

class StockItem {
  final String id;
  final String shape;
  final String carat;
  final String color;
  final String clarity;
  final String cut;
  final StockStatus status;

  final String rapRate;
  final String amount;

  final String? certificate;
  final String? polish;
  final String? symmetry;
  final String? fluorescence;
  final String? lab;
  final String? growthType; // CVD / HPHT
  final String? heartArrow; // YES / NO
  final String? location;
  final String? luster;
  final String? shade; // null = no shade
  final String? milky; // NONE / LIGHT MILKY ...
  final String? culet;

  final double? price;
  final double? depthPct;
  final double? tablePct;
  final double? ratio;
  final double? length;
  final double? width;
  final double? crownHeight;
  final double? pavilionAngle;
  final double? depth;
  final double? girdle;

  const StockItem({
    required this.id,
    required this.shape,
    required this.carat,
    required this.color,
    required this.clarity,
    required this.cut,
    required this.status,
    this.rapRate = '-',
    this.amount = '-',
    this.certificate,
    this.polish,
    this.symmetry,
    this.fluorescence,
    this.lab,
    this.growthType,
    this.heartArrow,
    this.location,
    this.luster,
    this.shade,
    this.milky,
    this.culet,
    this.price,
    this.depthPct,
    this.tablePct,
    this.ratio,
    this.length,
    this.width,
    this.crownHeight,
    this.pavilionAngle,
    this.depth,
    this.girdle,
  });
}

/// Definition of a From / To numeric filter.
class RangeDef {
  final String key;
  final String label;
  final String? prefix;

  const RangeDef(this.key, this.label, {this.prefix});
}