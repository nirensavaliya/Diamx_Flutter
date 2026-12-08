import 'package:diamax_flutter/utills/app_colors.dart';
import 'package:diamax_flutter/utills/app_font.dart';
import 'package:flutter/material.dart';

import '../CommonScaffold.dart';
import 'transactions_screen.dart';

class TransactionDetailScreen extends StatelessWidget {
  final TransactionItem item;

  const TransactionDetailScreen({super.key, required this.item});

  // ---------- Type ke hisab se label, icon, color ----------

  String get _typeLabel {
    switch (item.type) {
      case TransactionType.sale:
        return 'Sale';
      case TransactionType.memo:
        return 'Memo';
      case TransactionType.hold:
        return 'Hold';
    }
  }

  String get _statusLabel {
    switch (item.type) {
      case TransactionType.sale:
        return 'Completed';
      case TransactionType.memo:
        return 'On Memo';
      case TransactionType.hold:
        return 'On Hold';
    }
  }

  IconData get _icon {
    switch (item.type) {
      case TransactionType.sale:
        return Icons.shopping_cart_rounded;
      case TransactionType.memo:
        return Icons.description_rounded;
      case TransactionType.hold:
        return Icons.hourglass_bottom_rounded;
    }
  }

  Color get _color {
    switch (item.type) {
      case TransactionType.sale:
        return AppColors.primary;
      case TransactionType.memo:
        return AppColors.primaryLight;
      case TransactionType.hold:
        return AppColors.accentDark;
    }
  }

  // ---------- Dummy amount calculation ----------

  int get _total =>
      int.tryParse(item.amount.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  int get _subTotal => (_total / 1.015).round();

  int get _gst => _total - _subTotal;

  // 245000 -> ₹2,45,000
  String _money(int value) {
    final s = value.toString();
    if (s.length <= 3) return '₹$s';
    final head = s.substring(0, s.length - 3).replaceAllMapped(
      RegExp(r'\B(?=(\d{2})+$)'),
          (_) => ',',
    );
    return '₹$head,${s.substring(s.length - 3)}';
  }

  @override
  Widget build(BuildContext context) {
    return CommonScaffold(
      title: 'Transaction Details',
      showBack: true,
      onBackTap: () => Navigator.pop(context),
      body: Container(
        color: AppColors.background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 30),
          children: [
            _buildHeaderCard(),
            const SizedBox(height: 14),
            _section(
              icon: Icons.person_outline_rounded,
              title: 'Party Details',
              children: [
                _row('Party Name', item.party),
                _row('Contact No.', '+91 90000 00000'),
                _row('Email', 'accounts@example.com'),
                _row('GSTIN', 'SAMPLE-GSTIN'),
              ],
            ),
            const SizedBox(height: 14),
            _buildShippingCard(),
            const SizedBox(height: 14),
            _buildStoneCard(),
            const SizedBox(height: 14),
            _section(
              icon: Icons.receipt_long_outlined,
              title: 'Payment Summary',
              children: [
                _row('Sub Total', _money(_subTotal)),
                _row('Discount', _money(0)),
                _row('GST (1.5%)', _money(_gst)),
                Divider(height: 18, color: AppColors.secondary),
                _row('Total Amount', _money(_total), highlight: true),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // ---------- Header ----------

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(_icon, color: _color, size: 26),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$_typeLabel • ${item.code}',
                      style: TextStyle(
                        fontFamily: FontFamily.montserratBold,
                        fontSize: 15,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.date,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratRegular,
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratBold,
                    fontSize: 10,
                    color: _color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Divider(height: 1, color: AppColors.secondary),
          const SizedBox(height: 10),
          _row('Total Amount', item.amount, highlight: true),
        ],
      ),
    );
  }

  // ---------- Shipping Address ----------

  Widget _buildShippingCard() {
    return _section(
      icon: Icons.local_shipping_outlined,
      title: 'Shipping Address',
      children: [
        Text(
          item.party,
          style: TextStyle(
            fontFamily: FontFamily.montserratBold,
            fontSize: 13,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          '101, Diamond Plaza, Sample Road,\n'
              'Surat, Gujarat - 395000, India',
          style: TextStyle(
            fontFamily: FontFamily.montserratMedium,
            fontSize: 12,
            height: 1.6,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Icon(Icons.call_outlined, size: 16, color: _color),
            const SizedBox(width: 6),
            Text(
              '+91 90000 00000',
              style: TextStyle(
                fontFamily: FontFamily.montserratSemiBold,
                fontSize: 12,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ---------- Stone Details ----------

  Widget _buildStoneCard() {
    return _section(
      icon: Icons.diamond_outlined,
      title: 'Stone Details',
      children: [
        _row('Stone ID', 'D1001'),
        _row('Certificate No.', '2141234567'),
        _row('Shape', 'Round'),
        _row('Carat', '1.00 ct'),
        _row('Color / Clarity', 'D / VVS1'),
        _row('Cut / Polish / Sym', 'EX / EX / EX'),
        _row('Amount', _money(_subTotal)),
      ],
    );
  }

  // ---------- Common widgets ----------

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.secondary.withValues(alpha: 0.85)),
      boxShadow: [
        BoxShadow(
          color: AppColors.primaryDark.withValues(alpha: 0.045),
          blurRadius: 14,
          offset: const Offset(0, 6),
        ),
      ],
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 19, color: _color),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontFamily: FontFamily.montserratBold,
                  fontSize: 14,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: AppColors.secondary),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  Widget _row(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontFamily: highlight
                  ? FontFamily.montserratBold
                  : FontFamily.montserratMedium,
              fontSize: highlight ? 14 : 12,
              color: highlight
                  ? AppColors.textPrimary
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontFamily: FontFamily.montserratBold,
                fontSize: highlight ? 16 : 12,
                color: highlight ? _color : AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}