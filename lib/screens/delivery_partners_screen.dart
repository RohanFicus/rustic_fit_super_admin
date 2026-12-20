import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/delivery_partner_model.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../widgets/admin_table_view.dart';
import '../widgets/app_network_image.dart';

typedef CreateDeliveryPartnerHandler = Future<DeliveryPartner> Function({
  required String firstName,
  required String email,
  required String mobile,
  required String password,
  required String countryCode,
  required String address,
  required String city,
  required String state,
  required String pincode,
  String? lastName,
  String? vehicleType,
  String? vehicleNumber,
  String? drivingLicenseNumber,
  String? deliveryChargePerOrder,
  List<int>? profileImageBytes,
  String? profileImageFileName,
});

typedef UpdateDeliveryPartnerHandler = Future<DeliveryPartner> Function({
  required String deliveryPartnerId,
  required String firstName,
  required String address,
  required String city,
  required String state,
  required String pincode,
  String? lastName,
  String? vehicleType,
  String? vehicleNumber,
  String? drivingLicenseNumber,
  String? deliveryChargePerOrder,
  bool? isAvailable,
  bool? isActive,
  List<int>? profileImageBytes,
  String? profileImageFileName,
});

typedef DeleteDeliveryPartnerHandler = Future<void> Function(
  String deliveryPartnerId,
);

class DeliveryPartnersScreen extends StatefulWidget {
  final Future<List<DeliveryPartner>> Function()? loadPartners;
  final CreateDeliveryPartnerHandler? onCreatePartner;
  final UpdateDeliveryPartnerHandler? onUpdatePartner;
  final DeleteDeliveryPartnerHandler? onDeletePartner;

  const DeliveryPartnersScreen({
    super.key,
    this.loadPartners,
    this.onCreatePartner,
    this.onUpdatePartner,
    this.onDeletePartner,
  });

  @override
  State<DeliveryPartnersScreen> createState() => _DeliveryPartnersScreenState();
}

class _DeliveryPartnersScreenState extends State<DeliveryPartnersScreen> {
  static const List<String> _filters = [
    'All',
    'Available',
    'Unavailable',
    'Inactive',
  ];

  List<DeliveryPartner> _partners = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedFilter = 'All';
  final Set<String> _selectedPartnerIds = {};

  @override
  void initState() {
    super.initState();
    _loadPartners();
    _searchController.addListener(() {
      if (!mounted) return;
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPartners() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final loader = widget.loadPartners ?? AdminService().getDeliveryPartners;
      final data = await loader();
      if (!mounted) return;
      setState(() {
        _partners = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Exception: ', '');
      setState(() {
        _isLoading = false;
        _errorMessage = message;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load delivery partners: $message'),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty || _selectedFilter != 'All';

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedFilter = 'All';
    });
  }

  bool _matchesPartnerFilter(DeliveryPartner partner, String filter) {
    if (filter == 'Available') {
      return partner.isAvailable && partner.isActive;
    }
    if (filter == 'Unavailable') {
      return !partner.isAvailable;
    }
    if (filter == 'Inactive') {
      return !partner.isActive;
    }
    return true;
  }

  IconData _filterTabIcon(String filter) {
    switch (filter) {
      case 'Available':
        return Icons.check_circle_outline_rounded;
      case 'Unavailable':
        return Icons.pause_circle_outline_rounded;
      case 'Inactive':
        return Icons.block_rounded;
      default:
        return Icons.local_shipping_outlined;
    }
  }

  List<DeliveryPartner> get _filteredPartners {
    return _partners.where((partner) {
      if (!_matchesPartnerFilter(partner, _selectedFilter)) return false;

      if (_searchQuery.isEmpty) return true;
      return partner.fullName.toLowerCase().contains(_searchQuery) ||
          partner.partnerCode.toLowerCase().contains(_searchQuery) ||
          partner.email.toLowerCase().contains(_searchQuery) ||
          partner.mobile.toLowerCase().contains(_searchQuery) ||
          partner.city.toLowerCase().contains(_searchQuery) ||
          partner.vehicleType.toLowerCase().contains(_searchQuery) ||
          partner.vehicleNumber.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  String _displayName(DeliveryPartner partner) {
    final full = partner.fullName;
    return full.isNotEmpty ? full : 'Unnamed Partner';
  }

  String _initials(DeliveryPartner partner) {
    final first = partner.firstName.trim();
    final last = partner.lastName.trim();
    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }
    if (first.isNotEmpty) {
      return first[0].toUpperCase();
    }
    if (partner.email.trim().isNotEmpty) {
      return partner.email.trim()[0].toUpperCase();
    }
    return 'D';
  }

  String _locationLabel(DeliveryPartner partner) {
    final parts = [
      partner.city.trim(),
      partner.state.trim(),
    ].where((s) => s.isNotEmpty).toList();
    final cityState = parts.join(', ');
    final pin = partner.pincode.trim();
    if (cityState.isEmpty && pin.isEmpty) return 'N/A';
    if (pin.isEmpty) return cityState;
    return cityState.isEmpty ? pin : '$cityState • $pin';
  }

  String _vehicleLabel(DeliveryPartner partner) {
    final type = partner.vehicleType.trim();
    final number = partner.vehicleNumber.trim();
    if (type.isEmpty && number.isEmpty) return 'Not specified';
    if (type.isNotEmpty && number.isNotEmpty) return '$type • $number';
    return type.isNotEmpty ? type : number;
  }

  String _formatMoney(String raw) {
    final value = double.tryParse(raw) ?? 0.0;
    return '₹${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredPartners;
    final tabs = _filters.map((filter) {
      final count = _partners
          .where((p) => _matchesPartnerFilter(p, filter))
          .length;
      return AdminFolderTabItem(
        key: filter,
        label: filter,
        icon: _filterTabIcon(filter),
        count: count,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(filtered.length),
        const SizedBox(height: AppTheme.sectionGap),
        if (!_isLoading && _errorMessage == null) ...[
          _buildSummaryCards(),
          const SizedBox(height: AppTheme.sectionGap),
        ],
        AdminTableCard(
          tabs: tabs,
          selectedTabKey: _selectedFilter,
          onTabSelected: (key) => setState(() => _selectedFilter = key),
          searchController: _searchController,
          searchHint: 'Filter partners by name, code, city...',
          searchQuery: _searchQuery,
          hasActiveFilters: _hasActiveFilters,
          onClearFilters: _resetFilters,
          actions: [
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _loadPartners,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
              style: AppTheme.pillOutlinedButtonStyle(),
            ),
            ElevatedButton.icon(
              onPressed: () => _showPartnerFormDialog(),
              icon: const Icon(Icons.add_rounded, size: 17),
              label: const Text('Add Delivery Partner'),
              style: AppTheme.pillPrimaryButtonStyle(),
            ),
          ],
          child: _buildBody(filtered),
        ),
      ],
    );
  }

  Widget _buildHeader(int filteredCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Delivery Partners',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.textPrimary,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          _isLoading
              ? 'Manage logistics fleet, vehicles, and availability'
              : 'Showing $filteredCount of ${_partners.length} partners • Manage fleet & onboarding',
          style: const TextStyle(
            fontSize: 13,
            color: AppTheme.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCards() {
    final availableCount =
        _partners.where((p) => p.isAvailable && p.isActive).length;
    final activeCount = _partners.where((p) => p.isActive).length;
    final totalDeliveries = _partners.fold<int>(
      0,
      (sum, p) => sum + p.completedDeliveries,
    );

    final cards = [
      {
        'title': 'Total Partners',
        'value': '${_partners.length}',
        'subtitle': '$activeCount Active accounts',
        'icon': Icons.local_shipping_rounded,
      },
      {
        'title': 'Available Now',
        'value': '$availableCount',
        'subtitle': '${_partners.length - availableCount} Offline or inactive',
        'icon': Icons.check_circle_outline_rounded,
      },
      {
        'title': 'Active Fleet',
        'value': '$activeCount',
        'subtitle': 'Onboarded logistics staff',
        'icon': Icons.badge_outlined,
      },
      {
        'title': 'Deliveries Done',
        'value': '$totalDeliveries',
        'subtitle': 'Completed across fleet',
        'icon': Icons.inventory_2_outlined,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 980 ? 4 : (width >= 560 ? 2 : 1);
        const gap = AppTheme.sectionGap;
        final cardWidth = (width - gap * (columns - 1)) / columns;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: cards.map((card) {
            return SizedBox(
              width: cardWidth,
              child: Container(
                padding: const EdgeInsets.all(AppTheme.cardPadding),
                decoration: AppTheme.cardDecoration(),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            card['title'] as String,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            card['value'] as String,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card['subtitle'] as String,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppTheme.darkIconBox(card['icon'] as IconData),
                  ],
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBody(List<DeliveryPartner> filtered) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(40),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.error_outline_rounded,
                size: 40,
                color: AppTheme.danger,
              ),
              const SizedBox(height: 12),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppTheme.textSecondary),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _loadPartners,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Retry'),
                style: AppTheme.primaryButtonStyle(),
              ),
            ],
          ),
        ),
      );
    }

    if (filtered.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(48),
        child: Center(
          child: Column(
            children: [
              const Icon(
                Icons.local_shipping_outlined,
                size: 40,
                color: AppTheme.textMuted,
              ),
              const SizedBox(height: 12),
              Text(
                _partners.isEmpty
                    ? 'No delivery partners found.'
                    : 'No delivery partners match the current filter.',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (_hasActiveFilters) ...[
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _resetFilters,
                  style: AppTheme.outlinedButtonStyle(),
                  child: const Text('Reset Filters'),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 900) {
          return ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.all(14),
            itemCount: filtered.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) =>
                _buildMobilePartnerCard(filtered[index]),
          );
        }

        return buildAdminStyledDataTable(
          context: context,
          showCheckboxColumn: true,
          minWidth: constraints.maxWidth,
          horizontalMargin: 14,
          columnSpacing: 16,
          rowHeight: 62,
          columns: const [
            DataColumn(label: AdminTableHeaderText('Code', showSortArrow: true)),
            DataColumn(label: AdminTableHeaderText('Partner')),
            DataColumn(label: AdminTableHeaderText('Contact')),
            DataColumn(label: AdminTableHeaderText('Vehicle & DL')),
            DataColumn(label: AdminTableHeaderText('Location')),
            DataColumn(label: AdminTableHeaderText('Status')),
            DataColumn(numeric: true, label: AdminTableHeaderText('Deliveries')),
            DataColumn(label: Text('')),
          ],
          rows: filtered.map(_buildDataRow).toList(),
        );
      },
    );
  }

  Widget _buildPartnerRowMenu(DeliveryPartner partner) {
    return AdminRowOverflowMenu(
      onSelected: (value) {
        switch (value) {
          case 'details':
            _showPartnerDetailsDialog(partner);
            break;
          case 'edit':
            _showPartnerFormDialog(partner: partner);
            break;
          case 'delete':
            _confirmDeletePartner(partner);
            break;
        }
      },
      items: const [
        AdminRowActionItem(
          value: 'details',
          label: 'View Details',
          icon: Icons.visibility_outlined,
        ),
        AdminRowActionItem(
          value: 'edit',
          label: 'Edit Partner',
          icon: Icons.edit_outlined,
        ),
        AdminRowActionItem(
          value: 'delete',
          label: 'Delete Partner',
          icon: Icons.delete_outline_rounded,
          color: AppTheme.danger,
        ),
      ],
    );
  }

  DataRow _buildDataRow(DeliveryPartner partner) {
    final isSelected = _selectedPartnerIds.contains(partner.id);
    return DataRow(
      selected: isSelected,
      onSelectChanged: (selected) {
        setState(() {
          if (selected == true) {
            _selectedPartnerIds.add(partner.id);
          } else {
            _selectedPartnerIds.remove(partner.id);
          }
        });
      },
      cells: [
        DataCell(
          Text(
            partner.partnerCode.isNotEmpty ? partner.partnerCode : 'N/A',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        DataCell(
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildAvatar(partner, radius: 17),
              const SizedBox(width: 10),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 140),
                child: Text(
                  _displayName(partner),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                partner.formattedPhone,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.textPrimary,
                ),
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 165),
                child: Text(
                  partner.email.isNotEmpty ? partner.email : 'N/A',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 125),
                child: Text(
                  _vehicleLabel(partner),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 2),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 125),
                child: Text(
                  partner.drivingLicenseNumber.isNotEmpty
                      ? 'DL: ${partner.drivingLicenseNumber}'
                      : 'DL: Not provided',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 135),
            child: Text(
              _locationLabel(partner),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ),
        DataCell(_buildStatusBadges(partner)),
        DataCell(
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${partner.completedDeliveries}',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                '${_formatMoney(partner.deliveryChargePerOrder)}/order',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        DataCell(_buildPartnerRowMenu(partner)),
      ],
    );
  }

  Widget _buildMobilePartnerCard(DeliveryPartner partner) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        border: Border.all(color: AppTheme.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _buildAvatar(partner, radius: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName(partner),
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${partner.partnerCode.isNotEmpty ? partner.partnerCode : 'N/A'} • ${partner.formattedPhone}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Edit Partner',
                onPressed: () => _showPartnerFormDialog(partner: partner),
                icon: const Icon(Icons.edit_outlined, size: 18),
                visualDensity: VisualDensity.compact,
              ),
              IconButton(
                tooltip: 'Delete Partner',
                onPressed: () => _confirmDeletePartner(partner),
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  size: 18,
                  color: AppTheme.danger,
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _vehicleLabel(partner),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _locationLabel(partner),
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              _buildBadge(
                partner.isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
                partner.isAvailable ? AppTheme.success : AppTheme.warning,
              ),
              _buildBadge(
                partner.isActive ? 'ACTIVE' : 'INACTIVE',
                partner.isActive ? AppTheme.info : AppTheme.danger,
              ),
              Text(
                '${partner.completedDeliveries} deliveries • ${_formatMoney(partner.deliveryChargePerOrder)}/order',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
              OutlinedButton(
                onPressed: () => _showPartnerDetailsDialog(partner),
                style: AppTheme.outlinedButtonStyle(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                ),
                child: const Text('Details'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadges(DeliveryPartner partner) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildBadge(
          partner.isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
          partner.isAvailable ? AppTheme.success : AppTheme.warning,
        ),
        const SizedBox(height: 4),
        _buildBadge(
          partner.isActive ? 'ACTIVE' : 'INACTIVE',
          partner.isActive ? AppTheme.info : AppTheme.danger,
        ),
      ],
    );
  }

  Widget _buildBadge(String label, Color color) {
    return AdminStatusPill(label: label, color: color);
  }

  Widget _buildAvatar(DeliveryPartner partner, {required double radius}) {
    final imageUrl = partner.profileImage.trim();
    if (imageUrl.isNotEmpty) {
      return CircleAvatar(
        radius: radius,
        backgroundColor: AppTheme.subtleSurface,
        backgroundImage: appNetworkImageProvider(imageUrl),
        onBackgroundImageError: (_, _) {},
      );
    }

    return CircleAvatar(
      radius: radius,
      backgroundColor: AppTheme.primary.withValues(alpha: 0.1),
      child: Text(
        _initials(partner),
        style: TextStyle(
          fontSize: radius * 0.72,
          fontWeight: FontWeight.w700,
          color: AppTheme.primary,
        ),
      ),
    );
  }

  void _showPartnerDetailsDialog(DeliveryPartner partner) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
          contentPadding: const EdgeInsets.all(20),
          title: Row(
            children: [
              _buildAvatar(partner, radius: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _displayName(partner),
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Partner Code: ${partner.partnerCode.isNotEmpty ? partner.partnerCode : 'N/A'}',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildBadge(
                        partner.isAvailable ? 'AVAILABLE' : 'UNAVAILABLE',
                        partner.isAvailable
                            ? AppTheme.success
                            : AppTheme.warning,
                      ),
                      _buildBadge(
                        partner.isActive ? 'ACTIVE' : 'INACTIVE',
                        partner.isActive ? AppTheme.info : AppTheme.danger,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppTheme.subtleSurface,
                      borderRadius:
                          BorderRadius.circular(AppTheme.controlRadius),
                      border: Border.all(color: AppTheme.border),
                    ),
                    child: Column(
                      children: [
                        _detailRow(
                          Icons.phone_outlined,
                          'Phone',
                          partner.formattedPhone,
                        ),
                        _detailRow(
                          Icons.email_outlined,
                          'Email',
                          partner.email.isNotEmpty ? partner.email : 'N/A',
                        ),
                        _detailRow(
                          Icons.location_on_outlined,
                          'Address',
                          '${partner.address.isNotEmpty ? partner.address : 'N/A'}\n${_locationLabel(partner)}',
                        ),
                        _detailRow(
                          Icons.directions_bike_outlined,
                          'Vehicle',
                          _vehicleLabel(partner),
                        ),
                        _detailRow(
                          Icons.badge_outlined,
                          'Driving License',
                          partner.drivingLicenseNumber.isNotEmpty
                              ? partner.drivingLicenseNumber
                              : 'Not provided',
                        ),
                        _detailRow(
                          Icons.payments_outlined,
                          'Deliveries & Earnings',
                          '${partner.completedDeliveries} deliveries • Rating ${partner.rating}\nCharge/order: ${_formatMoney(partner.deliveryChargePerOrder)} • Total: ${_formatMoney(partner.totalEarnings)}',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext),
              style: AppTheme.primaryButtonStyle(),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppTheme.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textSecondary,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeletePartner(DeliveryPartner partner) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          ),
          title: const Text(
            'Delete Delivery Partner?',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          content: Text(
            'Are you sure you want to delete "${_displayName(partner)}" (${partner.partnerCode})? This action cannot be undone.',
            style: const TextStyle(fontSize: 14, color: AppTheme.textSecondary),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.danger,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                ),
              ),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;
    setState(() => _isLoading = true);
    try {
      final deleteFn =
          widget.onDeletePartner ?? AdminService().deleteDeliveryPartner;
      await deleteFn(partner.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted partner ${_displayName(partner)}'),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadPartners();
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Failed to delete partner: ${e.toString().replaceFirst('Exception: ', '')}',
          ),
          backgroundColor: AppTheme.danger,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showPartnerFormDialog({DeliveryPartner? partner}) async {
    final isEditing = partner != null;
    final formKey = GlobalKey<FormState>();
    String firstName = partner?.firstName ?? '';
    String lastName = partner?.lastName ?? '';
    String email = partner?.email ?? '';
    String password = '';
    String countryCode =
        (partner?.countryCode.trim().isNotEmpty == true) ? partner!.countryCode : '+91';
    String mobile = partner?.mobile ?? '';
    String address = partner?.address ?? '';
    String city = partner?.city ?? '';
    String stateName = partner?.state ?? '';
    String pincode = partner?.pincode ?? '';
    String vehicleType = partner?.vehicleType ?? '';
    String vehicleNumber = partner?.vehicleNumber ?? '';
    String drivingLicenseNumber = partner?.drivingLicenseNumber ?? '';
    String deliveryChargePerOrder = partner?.deliveryChargePerOrder ?? '';
    bool isAvailable = partner?.isAvailable ?? true;
    bool isActive = partner?.isActive ?? true;

    Uint8List? pickedImageBytes;
    String? pickedImageName;
    bool isSubmitting = false;
    bool obscurePassword = true;

    final savedPartner = await showDialog<DeliveryPartner>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            Future<void> pickImage() async {
              final picker = ImagePicker();
              final file = await picker.pickImage(source: ImageSource.gallery);
              if (file == null) return;
              final bytes = await file.readAsBytes();
              if (!dialogContext.mounted) return;
              setDialogState(() {
                pickedImageBytes = bytes;
                pickedImageName = file.name;
              });
            }

            Future<void> submit() async {
              if (!formKey.currentState!.validate()) return;
              setDialogState(() => isSubmitting = true);
              try {
                final DeliveryPartner result;
                if (isEditing) {
                  final updateFn =
                      widget.onUpdatePartner ?? AdminService().updateDeliveryPartner;
                  result = await updateFn(
                    deliveryPartnerId: partner.id,
                    firstName: firstName.trim(),
                    address: address.trim(),
                    city: city.trim(),
                    state: stateName.trim(),
                    pincode: pincode.trim(),
                    lastName: lastName.trim(),
                    vehicleType: vehicleType.trim(),
                    vehicleNumber: vehicleNumber.trim(),
                    drivingLicenseNumber: drivingLicenseNumber.trim(),
                    deliveryChargePerOrder: deliveryChargePerOrder.trim(),
                    isAvailable: isAvailable,
                    isActive: isActive,
                    profileImageBytes: pickedImageBytes,
                    profileImageFileName: pickedImageName,
                  );
                } else {
                  final createFn =
                      widget.onCreatePartner ?? AdminService().createDeliveryPartner;
                  result = await createFn(
                    firstName: firstName.trim(),
                    email: email.trim(),
                    mobile: mobile.trim(),
                    password: password,
                    countryCode: countryCode.trim(),
                    address: address.trim(),
                    city: city.trim(),
                    state: stateName.trim(),
                    pincode: pincode.trim(),
                    lastName: lastName.trim(),
                    vehicleType: vehicleType.trim(),
                    vehicleNumber: vehicleNumber.trim(),
                    drivingLicenseNumber: drivingLicenseNumber.trim(),
                    deliveryChargePerOrder: deliveryChargePerOrder.trim(),
                    profileImageBytes: pickedImageBytes,
                    profileImageFileName: pickedImageName,
                  );
                }
                if (!dialogContext.mounted) return;
                Navigator.pop(dialogContext, result);
              } catch (e) {
                if (!dialogContext.mounted) return;
                setDialogState(() => isSubmitting = false);
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(
                    content: Text(
                      e.toString().replaceFirst('Exception: ', ''),
                    ),
                    backgroundColor: AppTheme.danger,
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.cardRadius),
              ),
              title: Text(
                isEditing ? 'Update Delivery Partner' : 'Add Delivery Partner',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              content: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560, maxHeight: 620),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                initialValue: firstName,
                                label: 'First Name *',
                                hint: 'e.g. Suraj',
                                requiredField: true,
                                onChanged: (v) => firstName = v,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                initialValue: lastName,
                                label: 'Last Name',
                                hint: 'Optional',
                                onChanged: (v) => lastName = v,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (!isEditing) ...[
                          Row(
                            children: [
                              Expanded(
                                child: _buildFormField(
                                  initialValue: email,
                                  label: 'Email *',
                                  hint: 'partner@domain.com',
                                  requiredField: true,
                                  keyboardType: TextInputType.emailAddress,
                                  onChanged: (v) => email = v,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  obscureText: obscurePassword,
                                  onChanged: (v) => password = v,
                                  decoration: _fieldDecoration(
                                    label: 'Password *',
                                    hint: 'Minimum 6 chars',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 18,
                                      ),
                                      onPressed: () => setDialogState(
                                        () => obscurePassword = !obscurePassword,
                                      ),
                                    ),
                                  ),
                                  validator: (v) {
                                    if (v == null || v.isEmpty) {
                                      return 'Required';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              SizedBox(
                                width: 110,
                                child: _buildFormField(
                                  initialValue: countryCode,
                                  label: 'Code *',
                                  hint: '+91',
                                  requiredField: true,
                                  onChanged: (v) => countryCode = v,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildFormField(
                                  initialValue: mobile,
                                  label: 'Mobile *',
                                  hint: '9992530001',
                                  requiredField: true,
                                  keyboardType: TextInputType.phone,
                                  onChanged: (v) => mobile = v,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                        ],
                        _buildFormField(
                          initialValue: address,
                          label: 'Address *',
                          hint: 'Street / Locality',
                          requiredField: true,
                          onChanged: (v) => address = v,
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                initialValue: city,
                                label: 'City *',
                                hint: 'e.g. Mohali',
                                requiredField: true,
                                onChanged: (v) => city = v,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                initialValue: stateName,
                                label: 'State *',
                                hint: 'e.g. Punjab',
                                requiredField: true,
                                onChanged: (v) => stateName = v,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                initialValue: pincode,
                                label: 'Pincode *',
                                hint: '140307',
                                requiredField: true,
                                keyboardType: TextInputType.number,
                                onChanged: (v) => pincode = v,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Optional Vehicle & Onboarding Details',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                initialValue: vehicleType,
                                label: 'Vehicle Type',
                                hint: 'e.g. Bike',
                                onChanged: (v) => vehicleType = v,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                initialValue: vehicleNumber,
                                label: 'Vehicle Number',
                                hint: 'e.g. HR245080',
                                onChanged: (v) => vehicleNumber = v,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildFormField(
                                initialValue: drivingLicenseNumber,
                                label: 'Driving License No.',
                                hint: 'Optional',
                                onChanged: (v) => drivingLicenseNumber = v,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildFormField(
                                initialValue: deliveryChargePerOrder,
                                label: 'Charge Per Order',
                                hint: 'e.g. 0.00',
                                keyboardType: TextInputType.number,
                                onChanged: (v) => deliveryChargePerOrder = v,
                              ),
                            ),
                          ],
                        ),
                        if (isEditing) ...[
                          const SizedBox(height: 12),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Available for Deliveries',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: isAvailable,
                            onChanged: (v) =>
                                setDialogState(() => isAvailable = v),
                          ),
                          SwitchListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              'Account Active',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            value: isActive,
                            onChanged: (v) =>
                                setDialogState(() => isActive = v),
                          ),
                        ],
                        const SizedBox(height: 12),
                        OutlinedButton.icon(
                          onPressed: isSubmitting ? null : pickImage,
                          icon: const Icon(Icons.photo_camera_outlined, size: 17),
                          label: Text(
                            pickedImageName != null
                                ? 'Selected: $pickedImageName'
                                : (isEditing &&
                                        partner.profileImage.trim().isNotEmpty)
                                    ? 'Replace Profile Image (Optional)'
                                    : 'Upload Profile Image (Optional)',
                            overflow: TextOverflow.ellipsis,
                          ),
                          style: AppTheme.outlinedButtonStyle(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSubmitting ? null : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: isSubmitting ? null : submit,
                  style: AppTheme.primaryButtonStyle(),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(isEditing ? 'Save Changes' : 'Create Partner'),
                ),
              ],
            );
          },
        );
      },
    );

    if (savedPartner != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Updated partner ${_displayName(savedPartner)}'
                : 'Created partner ${_displayName(savedPartner)} (${savedPartner.partnerCode})',
          ),
          backgroundColor: AppTheme.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadPartners();
    }
  }

  Widget _buildFormField({
    String? initialValue,
    required String label,
    required String hint,
    required ValueChanged<String> onChanged,
    bool requiredField = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      initialValue: initialValue,
      keyboardType: keyboardType,
      onChanged: onChanged,
      decoration: _fieldDecoration(label: label, hint: hint),
      validator: requiredField
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Required';
              }
              return null;
            }
          : null,
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppTheme.subtleSurface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        borderSide: const BorderSide(color: AppTheme.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        borderSide: const BorderSide(color: AppTheme.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        borderSide: const BorderSide(color: AppTheme.primary),
      ),
    );
  }
}
