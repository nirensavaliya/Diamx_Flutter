import 'dart:convert';

import 'package:diamax_flutter/utills/app_images.dart';
import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:flutter/material.dart';

import '../../../models/branch.dart';
import '../../../services/api_service.dart';
import '../../../services/get_stroage_data.dart';
import 'CommonScaffold.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback? onViewAllTransactions;
  final VoidCallback? onMenuTap;

  const DashboardScreen({
    super.key,
    this.onViewAllTransactions,
    this.onMenuTap,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String selectedClient = 'All Clients';

  final Color blue = AppColors.primary;
  final Color orange = AppColors.accentDark;
  final Color green = AppColors.success;
  final Color red = const Color(0xFFE65B54);
  final Color purple = AppColors.primaryLight;

  static const double _dropdownHeight = 52;
  Color get _textPrimary => AppColors.textPrimary;

  Color get _textSecondary => AppColors.textSecondary;

  Color get _borderColor => AppColors.secondary.withValues(alpha: 0.85);

  List<Branch> _branches = [];
  int? _selectedBranchId; // 0 = All Branches
  bool _branchLoading = false;
  String? _branchError;

  @override
  void initState() {
    super.initState();
    _loadBranches();
  }

  Future<void> _loadBranches() async {
    setState(() {
      _branchLoading = true;
      _branchError = null;
    });

    try {
      // Saved login data (stored as JSON string)
      final rawLogin = GetStorageData.readString(GetStorageData.loginData);
      Map<String, dynamic> loginJson = {};
      if (rawLogin is String && rawLogin.isNotEmpty) {
        loginJson = Map<String, dynamic>.from(jsonDecode(rawLogin));
      } else if (rawLogin is Map) {
        loginJson = Map<String, dynamic>.from(rawLogin);
      }

      final productId = loginJson['Product_ID']?.toString() ?? '';

      final res = await ApiService.shared().getAllBranch(
        loginJson: loginJson,
        productId: productId,
      );

      if (!mounted) return;

      if (res.hasError) {
        setState(() => _branchError = res.error);
      } else {
        setState(() {
          _branches = res.result;
          _selectedBranchId ??= 0; // default "All Branches"
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _branchError = 'Unable to load branches');
    } finally {
      if (mounted) setState(() => _branchLoading = false);
    }
  }

  int _selectedCategory = 0;

  static const List<String> _categories = [
    'Polished Diamond',
    'Loose Diamond',
    'Jewellery',
    'Gems Stone',
    'Watch',
  ];

  static const List<IconData> _categoryIcons = [
    Icons.diamond_outlined,
    Icons.diamond_rounded,
    Icons.diamond,
    Icons.circle_outlined,
    Icons.watch_outlined,
  ];

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: 'Dashboard',
      // Open navigation drawer
      onMenuTap: widget.onMenuTap,
      body: Stack(
        children: [
          Container(
            color: AppColors.background,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
                  child: _buildBranchDropdown(),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 115),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildSectionHeading(
                          'Overview',
                          'Your business performance at a glance',
                        ),
                        const SizedBox(height: 14),
                        _buildSummaryCards(),
                        const SizedBox(height: 26),
                        _buildSalesChart(),
                        const SizedBox(height: 20),
                        _buildRecentTransactions(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // SECTION HEADING

  Widget _buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            color: _textPrimary,
            fontSize: 18,
          ),
        ),
        Text(
          subtitle,
          style: TextStyle(
            fontFamily: FontFamily.montserratRegular,
            color: _textSecondary,
            fontSize: 10.5,
          ),
        ),
      ],
    );
  }

  // COMMON CARD DECORATION

  BoxDecoration _cardDecoration({double radius = 20}) {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: _borderColor),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDark.withValues(alpha: 0.045),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  // BRANCH DROPDOWN
  Widget _buildBranchDropdown() {
    // value 0 = "All Branches", others use Ledger_Id
    final items = <MapEntry<int, String>>[
      const MapEntry(0, 'All Branches'),
      ..._branches.map((b) => MapEntry(b.ledgerId, b.displayName)),
    ];

    final selectedItem = items.where((e) => e.key == _selectedBranchId);

    final selectedName = selectedItem.isNotEmpty
        ? selectedItem.first.value
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Branch',
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                color: AppColors.textPrimary,
                fontSize: 13,
              ),
            ),
            const Spacer(),
            if (_branchError != null)
              GestureDetector(
                onTap: _loadBranches,
                child: Text(
                  'Retry',
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: AppColors.primary,
                    fontSize: 12,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),

        SizedBox(
          width: double.infinity,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final menuWidth = constraints.maxWidth;

              return MenuAnchor(
                alignmentOffset: Offset.zero,
                style: MenuStyle(
                  minimumSize: WidgetStatePropertyAll(Size(menuWidth, 0)),
                  maximumSize: WidgetStatePropertyAll(Size(menuWidth, 280)),
                  backgroundColor: const WidgetStatePropertyAll(
                    AppColors.surface,
                  ),
                  elevation: const WidgetStatePropertyAll(6),
                  padding: const WidgetStatePropertyAll(
                    EdgeInsets.symmetric(vertical: 6),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
                menuChildren: items.map((e) {
                  final isSelected = _selectedBranchId == e.key;

                  return SizedBox(
                    width: menuWidth,
                    child: MenuItemButton(
                      onPressed: () {
                        setState(() {
                          _selectedBranchId = e.key;
                        });

                        // Reload dashboard data using _selectedBranchId
                      },
                      style: ButtonStyle(
                        minimumSize: const WidgetStatePropertyAll(
                          Size(double.infinity, 46),
                        ),
                        padding: const WidgetStatePropertyAll(
                          EdgeInsets.symmetric(horizontal: 16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              e.value,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontFamily: isSelected
                                    ? FontFamily.montserratSemiBold
                                    : FontFamily.montserratMedium,
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.textPrimary,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (isSelected)
                            const Icon(
                              Icons.check_rounded,
                              size: 16,
                              color: AppColors.primary,
                            ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
                builder: (context, controller, child) {
                  return InkWell(
                    onTap: _branchLoading
                        ? null
                        : () {
                            if (controller.isOpen) {
                              controller.close();
                            } else {
                              controller.open();
                            }
                          },
                    borderRadius: BorderRadius.circular(15),
                    child: InputDecorator(
                      isEmpty: selectedName == null,
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.apartment_outlined,
                          color: AppColors.primary,
                        ),
                        suffixIcon: _branchLoading
                            ? const Padding(
                                padding: EdgeInsets.all(14),
                                child: SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                color: AppColors.primary,
                                size: 22,
                              ),
                        filled: true,
                        fillColor: AppColors.background,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 17,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.secondary,
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.6,
                          ),
                        ),
                      ),
                      child: Text(
                        _branchLoading
                            ? 'Loading branches...'
                            : selectedName ?? (_branchError ?? 'Select Branch'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratMedium,
                          color: selectedName == null
                              ? AppColors.textSecondary.withValues(alpha: 0.65)
                              : AppColors.textPrimary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  } // SUMMARY CARDS

  Widget _buildSummaryCards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.12,
      // slightly taller for the ct line
      padding: EdgeInsets.zero,
      children: [
        _summaryCard(
          title: 'Polish Diamond',
          value: '5,250',
          ct: '1,245.60',
          assetIcon: AppImages.polishDiamond,
          iconColor: blue,
          positive: true,
          pcs: '125',

        ),
        _summaryCard(
          title: 'Jewellery',
          value: '1,480',
          ct: '320.45',
          assetIcon: AppImages.jewellery,
          iconColor: orange,
          positive: true,
          pcs: '85',
        ),
        _summaryCard(
          title: 'Loose Diamond',
          value: '3,120',
          ct: '780.10',
          pcs: '210',
          assetIcon: AppImages.looseDiamond,
          iconColor: purple,
          positive: false,
        ),
        _summaryCard(
          title: 'Total Sales',
          value: '8,980',
          ct: '2,346.15',
          pcs: '420',
          assetIcon: AppImages.totalSales,
          iconColor: green,
          positive: true,
        ),
      ],
    );
  }

  Widget _summaryCard({
    required String title,
    required String value,
    required String ct,
    String? assetIcon,
    IconData? icon,
    required Color iconColor,
    required bool positive,
    required String pcs,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _cardDecoration(radius: 19),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 37,
                height: 37,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: assetIcon != null
                    ? Image.asset(
                        assetIcon,
                        fit: BoxFit.contain,
                        color: iconColor,
                        colorBlendMode: BlendMode.srcIn,
                      )
                    : Icon(icon, color: iconColor, size: 20),
              ),
            ],
          ),
          const Spacer(),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratMedium,
              color: _textSecondary,
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: TextStyle(
                fontFamily: FontFamily.montserratExtraBold,
                color: _textPrimary,
                fontSize: 21,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: Text(
                  '$pcs PCS',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: _textPrimary,
                    fontSize: 10,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  '$ct CT',
                  maxLines: 1,
                  textAlign: TextAlign.end,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: iconColor,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // SALES CHART

  Widget _buildSalesChart() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 13),
      decoration: _cardDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sales Trend',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        color: _textPrimary,
                        fontSize: 15,
                      ),
                    ),
                    Text(
                      'Performance over the last 7 days',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        color: _textSecondary,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
              _legend(blue, 'Sales'),
              const SizedBox(width: 12),
              _legend(orange, 'Memo'),
            ],
          ),
          const SizedBox(height: 21),
          SizedBox(
            height: 155,
            width: double.infinity,
            child: CustomPaint(
              painter: SalesChartPainter(salesColor: blue, memoColor: orange),
            ),
          ),
        ],
      ),
    );
  }

  Widget _legend(Color color, String title) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(
          title,
          style: TextStyle(
            fontFamily: FontFamily.montserratSemiBold,
            color: _textSecondary,
            fontSize: 9,
          ),
        ),
      ],
    );
  }

  // RECENT TRANSACTIONS

  // -------------------------------------------------------------------------
  // RECENT TRANSACTIONS
  // -------------------------------------------------------------------------

  Widget _buildRecentTransactions() {
    final transactions = [
      {
        'type': 'Sale',
        'code': 'PS/1473',
        'date': '30/11/2026',
        'amount': '₹2,45,000',
        'icon': Icons.diamond_outlined,
        'color': blue,
      },
      {
        'type': 'Memo',
        'code': 'M/954',
        'date': '30/11/2026',
        'amount': '₹85,000',
        'icon': Icons.description_outlined,
        'color': purple,
      },
      {
        'type': 'Hold',
        'code': 'H/203',
        'date': '30/11/2026',
        'amount': '₹1,20,000',
        'icon': Icons.hourglass_bottom_rounded,
        'color': orange,
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: _textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                widget.onViewAllTransactions?.call();
              },
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              child: Text(
                'View All',
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  color: blue,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Category UI only - no filtering
        _buildCategoryTabs(),

        const SizedBox(height: 12),

        // Transaction List
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
          decoration: _cardDecoration(radius: 19),
          child: Column(
            children: List.generate(transactions.length, (index) {
              final transaction = transactions[index];

              return Column(
                children: [
                  _transactionRow(
                    icon: transaction['icon'] as IconData,
                    iconColor: transaction['color'] as Color,
                    type: transaction['type'] as String,
                    code: transaction['code'] as String,
                    date: transaction['date'] as String,
                    amount: transaction['amount'] as String,
                  ),

                  if (index != transactions.length - 1) _transactionDivider(),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }

  Widget _transactionDivider() {
    return Divider(height: 1, thickness: 0.8, color: _borderColor);
  }

  Widget _transactionRow({
    required IconData icon,
    required Color iconColor,
    required String type,
    required String code,
    required String date,
    required String amount,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.09),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  type,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    color: iconColor,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  code,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratSemiBold,
                    color: _textPrimary,
                    fontSize: 10,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  date,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratRegular,
                    color: _textSecondary,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
          Text(
            amount,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontFamily: FontFamily.montserratBold,
              color: _textPrimary,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // CATEGORY TABS
  // -------------------------------------------------------------------------

  Widget _buildCategoryTabs() {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _borderColor),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: List.generate(_categories.length, (index) {
          final selected = _selectedCategory == index;

          return Expanded(
            child: GestureDetector(
              onTap: () {
                setState(() {
                  _selectedCategory = index;
                });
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
                    color: selected ? Colors.transparent : _borderColor,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _categoryIcons[index],
                      size: 17,
                      color: selected ? Colors.white : _textPrimary,
                    ),
                    const SizedBox(height: 3),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Text(
                        _categories[index],
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontFamily: FontFamily.montserratBold,
                          fontSize: 8,
                          height: 1.1,
                          color: selected ? Colors.white : _textPrimary,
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

// CUSTOM SALES CHART

class SalesChartPainter extends CustomPainter {
  final Color salesColor;
  final Color memoColor;

  SalesChartPainter({required this.salesColor, required this.memoColor});

  final List<double> sales = [1.2, 1.7, 2.0, 2.3, 2.1, 2.3, 2.6];
  final List<double> memo = [0.6, 0.9, 1.2, 1.1, 1.0, 1.3, 1.6];

  @override
  void paint(Canvas canvas, Size size) {
    const left = 30.0;
    const right = 10.0;
    const top = 8.0;
    const bottom = 23.0;

    final chartWidth = size.width - left - right;
    final chartHeight = size.height - top - bottom;

    final gridPaint = Paint()
      ..color = const Color(0xFFE9EDF3)
      ..strokeWidth = 0.9;

    final axisPaint = Paint()
      ..color = const Color(0xFFD4DCE7)
      ..strokeWidth = 1;

    const labelStyle = TextStyle(
      color: Color(0xFF8995A8),
      fontSize: 9,
      fontWeight: FontWeight.w600,
    );

    for (int i = 0; i <= 3; i++) {
      final y = top + chartHeight * i / 3;

      canvas.drawLine(
        Offset(left, y),
        Offset(size.width - right, y),
        gridPaint,
      );

      _drawText(
        canvas,
        ['3k', '2k', '1k', '0'][i],
        Offset(0, y - 5),
        labelStyle,
      );
    }

    canvas.drawLine(
      Offset(left, top),
      Offset(left, top + chartHeight),
      axisPaint,
    );

    canvas.drawLine(
      Offset(left, top + chartHeight),
      Offset(size.width - right, top + chartHeight),
      axisPaint,
    );

    final dates = ['24', '25', '26', '27', '28', '29', '30'];

    for (int i = 0; i < dates.length; i++) {
      final x = left + chartWidth * i / (dates.length - 1);

      final textPainter = TextPainter(
        text: TextSpan(text: dates[i], style: labelStyle),
        textDirection: TextDirection.ltr,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(x - textPainter.width / 2, size.height - 14),
      );
    }

    _drawLine(canvas, sales, salesColor, left, top, chartWidth, chartHeight);
    _drawLine(canvas, memo, memoColor, left, top, chartWidth, chartHeight);
  }

  void _drawLine(
    Canvas canvas,
    List<double> values,
    Color color,
    double left,
    double top,
    double width,
    double height,
  ) {
    final path = Path();
    final points = <Offset>[];

    for (int i = 0; i < values.length; i++) {
      final x = left + width * i / (values.length - 1);
      final y = top + height - (values[i] / 3) * height;

      final point = Offset(x, y);
      points.add(point);

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final linePaint = Paint()
      ..color = color
      ..strokeWidth = 2.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, linePaint);

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final innerPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    for (final point in points) {
      canvas.drawCircle(point, 4, dotPaint);
      canvas.drawCircle(point, 2.2, innerPaint);
    }
  }

  void _drawText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();

    painter.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant SalesChartPainter oldDelegate) {
    return oldDelegate.salesColor != salesColor ||
        oldDelegate.memoColor != memoColor;
  }
}
