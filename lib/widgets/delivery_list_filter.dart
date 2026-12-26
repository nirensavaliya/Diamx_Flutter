import 'package:flutter/material.dart';

import '../models/party.dart';
import '../utills/app_colors.dart';
import '../utills/app_font.dart';
import 'searchable_party_picker.dart';

int deliveryListFilterBadge({
  required String selectedStatus,
  required Party? selectedParty,
  required String searchText,
}) {
  var count = 0;
  if (selectedStatus.trim().toUpperCase() != 'PENDING') count++;
  if (selectedParty != null) count++;
  if (searchText.trim().isNotEmpty) count++;
  return count;
}

Future<void> applyDeliveryListFilters({
  required TextEditingController searchController,
  required Party? currentParty,
  required String currentStatus,
  required String status,
  required Party? party,
  required String search,
  required Future<void> Function(Party? party) selectParty,
  required Future<void> Function(String status) selectStatus,
}) async {
  if (searchController.text != search) {
    searchController.text = search;
  }
  if (currentParty?.ledgerId != party?.ledgerId) {
    await selectParty(party);
  }
  if (currentStatus != status) {
    await selectStatus(status);
  }
}

class DeliveryListFilterAppBarButton extends StatelessWidget {
  const DeliveryListFilterAppBarButton({
    super.key,
    required this.badge,
    required this.onTap,
  });

  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.12),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.14),
              ),
            ),
            child: const Icon(
              Icons.filter_alt_sharp,
              color: AppColors.white,
              size: 20,
            ),
          ),
          if (badge > 0)
            Positioned(
              right: -2,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE53935),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.primaryDark, width: 1.2),
                ),
                alignment: Alignment.center,
                child: Text(
                  badge > 99 ? '99+' : '$badge',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showDeliveryListFilterSheet({
  required BuildContext context,
  required Listenable listenable,
  required String selectedStatus,
  required List<String> statusOptions,
  required Party? selectedParty,
  required List<Party> Function() parties,
  required bool Function() isPartiesLoading,
  required String? Function() partiesError,
  required String searchText,
  required String searchHint,
  required Future<void> Function({
    required String status,
    required Party? party,
    required String search,
  }) onApply,
  required Future<void> Function() onReset,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _DeliveryListFilterSheet(
        listenable: listenable,
        selectedStatus: selectedStatus,
        statusOptions: statusOptions,
        selectedParty: selectedParty,
        parties: parties,
        isPartiesLoading: isPartiesLoading,
        partiesError: partiesError,
        searchText: searchText,
        searchHint: searchHint,
        onApply: onApply,
        onReset: onReset,
      );
    },
  );
}

class _DeliveryListFilterSheet extends StatefulWidget {
  const _DeliveryListFilterSheet({
    required this.listenable,
    required this.selectedStatus,
    required this.statusOptions,
    required this.selectedParty,
    required this.parties,
    required this.isPartiesLoading,
    required this.partiesError,
    required this.searchText,
    required this.searchHint,
    required this.onApply,
    required this.onReset,
  });

  final Listenable listenable;
  final String selectedStatus;
  final List<String> statusOptions;
  final Party? selectedParty;
  final List<Party> Function() parties;
  final bool Function() isPartiesLoading;
  final String? Function() partiesError;
  final String searchText;
  final String searchHint;
  final Future<void> Function({
    required String status,
    required Party? party,
    required String search,
  }) onApply;
  final Future<void> Function() onReset;

  @override
  State<_DeliveryListFilterSheet> createState() =>
      _DeliveryListFilterSheetState();
}

class _DeliveryListFilterSheetState extends State<_DeliveryListFilterSheet> {
  late String _status;
  late Party? _party;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _status = widget.statusOptions.contains(widget.selectedStatus)
        ? widget.selectedStatus
        : 'PENDING';
    _party = widget.selectedParty;
    _searchController = TextEditingController(text: widget.searchText);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.listenable,
      builder: (context, _) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.secondary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Filters',
                    style: TextStyle(
                      fontFamily: FontFamily.montserratBold,
                      fontSize: 15,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _statusDropdown()),
                      const SizedBox(width: 10),
                      SizedBox(
                        width: 150,
                        child: SearchablePartyPicker(
                          parties: widget.parties(),
                          selectedParty: _party,
                          isLoading: widget.isPartiesLoading(),
                          errorText: widget.partiesError(),
                          hintText: 'Party',
                          onChanged: (party) => setState(() => _party = party),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(17),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primaryDark.withValues(alpha: 0.07),
                          blurRadius: 16,
                          offset: const Offset(0, 7),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      style: TextStyle(
                        fontFamily: FontFamily.montserratMedium,
                        color: AppColors.textPrimary,
                        fontSize: 13,
                      ),
                      decoration: InputDecoration(
                        hintText: widget.searchHint,
                        hintStyle: TextStyle(
                          fontFamily: FontFamily.montserratRegular,
                          color: AppColors.textSecondary,
                          fontSize: 11.5,
                        ),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Container(
                            width: 34,
                            height: 34,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withValues(alpha: 0.09),
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: const Icon(
                              Icons.search_rounded,
                              color: AppColors.primary,
                              size: 19,
                            ),
                          ),
                        ),
                        filled: true,
                        fillColor: AppColors.surface,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: BorderSide(
                            color: AppColors.secondary.withValues(alpha: 0.8),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(17),
                          borderSide: const BorderSide(
                            color: AppColors.primary,
                            width: 1.4,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            side: const BorderSide(color: AppColors.primary),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            widget.onReset();
                          },
                          child: Text(
                            'Reset',
                            style: TextStyle(
                              fontFamily: FontFamily.montserratBold,
                              fontSize: 12,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            final status = _status;
                            final party = _party;
                            final search = _searchController.text;
                            Navigator.pop(context);
                            widget.onApply(
                              status: status,
                              party: party,
                              search: search,
                            );
                          },
                          child: const Text(
                            'Apply',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statusDropdown() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDark.withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        key: ValueKey(_status),
        initialValue: _status,
        isExpanded: true,
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: AppColors.primary,
          size: 20,
        ),
        decoration: InputDecoration(
          hintText: 'Status',
          filled: true,
          fillColor: AppColors.surface,
          prefixIcon: const Icon(
            Icons.filter_list_rounded,
            color: AppColors.primary,
            size: 18,
          ),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 14,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: BorderSide(
              color: AppColors.secondary.withValues(alpha: 0.8),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(17),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.4,
            ),
          ),
        ),
        items: widget.statusOptions
            .map(
              (status) => DropdownMenuItem<String>(
                value: status,
                child: Text(
                  status,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: FontFamily.montserratMedium,
                    fontSize: 12,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            )
            .toList(),
        onChanged: (status) {
          if (status == null) return;
          setState(() => _status = status);
        },
      ),
    );
  }
}
