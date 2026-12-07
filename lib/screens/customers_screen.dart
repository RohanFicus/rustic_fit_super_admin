import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';

class CustomersScreen extends StatefulWidget {
  final Future<List<Customer>> Function()? loadCustomers;

  const CustomersScreen({super.key, this.loadCustomers});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  static const Color _primaryColor = AppTheme.primary;

  List<Customer> _customers = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedGender = 'ALL';
  String _selectedStatus = 'ALL';
  String _selectedSort = 'DEFAULT';

  @override
  void initState() {
    super.initState();
    _loadCustomers();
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

  Future<void> _loadCustomers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final loader = widget.loadCustomers ?? AdminService().getCustomers;
      final data = await loader();
      if (!mounted) return;
      setState(() {
        _customers = data;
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
          content: Text('Failed to load customers: $message'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatCurrency(double amount) {
    final isNegative = amount < 0;
    final fixed = amount.abs().toStringAsFixed(2);
    final parts = fixed.split('.');
    final intPart = parts[0];
    final decPart = parts[1];

    final buffer = StringBuffer();
    if (intPart.length <= 3) {
      buffer.write(intPart);
    } else {
      final lastThree = intPart.substring(intPart.length - 3);
      var remaining = intPart.substring(0, intPart.length - 3);
      final groups = <String>[];
      while (remaining.length > 2) {
        groups.insert(0, remaining.substring(remaining.length - 2));
        remaining = remaining.substring(0, remaining.length - 2);
      }
      if (remaining.isNotEmpty) {
        groups.insert(0, remaining);
      }
      buffer.write(groups.join(','));
      buffer.write(',');
      buffer.write(lastThree);
    }

    return '${isNegative ? '-' : ''}₹$buffer.$decPart';
  }

  String _displayName(Customer customer) {
    final full = customer.fullName.trim();
    return full.isNotEmpty ? full : 'Unnamed Customer';
  }

  String _initials(Customer customer) {
    final full = customer.fullName.trim();
    if (full.isNotEmpty) {
      final parts = full.split(RegExp(r'\s+'));
      if (parts.length >= 2 && parts[1].isNotEmpty) {
        return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      }
      return full[0].toUpperCase();
    }
    if (customer.email.trim().isNotEmpty) {
      return customer.email.trim()[0].toUpperCase();
    }
    return 'C';
  }

  String _formatPhone(Customer customer) {
    if (customer.mobile.trim().isEmpty) return 'N/A';
    final code = customer.countryCode.trim();
    return code.isNotEmpty
        ? '$code ${customer.mobile.trim()}'
        : customer.mobile.trim();
  }

  bool get _hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _selectedGender != 'ALL' ||
      _selectedStatus != 'ALL' ||
      _selectedSort != 'DEFAULT';

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _selectedGender = 'ALL';
      _selectedStatus = 'ALL';
      _selectedSort = 'DEFAULT';
    });
  }

  List<Customer> get _filteredCustomers {
    final list = _customers.where((cust) {
      final fullName = cust.fullName.toLowerCase();
      final email = cust.email.toLowerCase();
      final phone = '${cust.countryCode} ${cust.mobile}'.toLowerCase();

      final matchesSearch = _searchQuery.isEmpty ||
          fullName.contains(_searchQuery) ||
          email.contains(_searchQuery) ||
          phone.contains(_searchQuery);

      final matchesGender = _selectedGender == 'ALL' ||
          cust.gender.toUpperCase() == _selectedGender;

      final matchesStatus = _selectedStatus == 'ALL' ||
          (cust.isActive == (_selectedStatus == 'ACTIVE'));

      return matchesSearch && matchesGender && matchesStatus;
    }).toList();

    if (_selectedSort == 'SPEND_DESC') {
      list.sort((a, b) {
        final spendA = double.tryParse(a.totalSpend) ?? 0.0;
        final spendB = double.tryParse(b.totalSpend) ?? 0.0;
        return spendB.compareTo(spendA);
      });
    } else if (_selectedSort == 'ORDERS_DESC') {
      list.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
    } else if (_selectedSort == 'NAME_ASC') {
      list.sort(
        (a, b) => _displayName(a)
            .toLowerCase()
            .compareTo(_displayName(b).toLowerCase()),
      );
    }

    return list;
  }

  @override
  Widget build(BuildContext context) {
    final filteredCustomers = _filteredCustomers;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(context, filteredCustomers.length),
        const SizedBox(height: AppTheme.sectionGap),

        if (!_isLoading && _errorMessage == null) ...[
          _buildSummaryCards(),
          const SizedBox(height: AppTheme.sectionGap),
        ],

        _buildFilterBar(),
        const SizedBox(height: AppTheme.sectionGap),

        Container(
          decoration: AppTheme.cardDecoration(),
          child: _buildBody(filteredCustomers),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, int filteredCount) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 720;
        final searchWidth = isCompact ? constraints.maxWidth : 300.0;

        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Customer Directory',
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
                  ? 'Manage user profiles, activity history, and registered addresses'
                  : 'Showing $filteredCount of ${_customers.length} customers • Manage profiles & addresses',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        );

        final controlsSection = Wrap(
          spacing: 10,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: searchWidth,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                border: Border.all(color: AppTheme.border),
              ),
              child: TextField(
                controller: _searchController,
                style: const TextStyle(fontSize: 13),
                decoration: InputDecoration(
                  hintText: 'Search by Name, Email or Phone...',
                  hintStyle: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.textSecondary,
                    size: 18,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 16),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 10),
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _loadCustomers,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
              style: AppTheme.outlinedButtonStyle(),
            ),
          ],
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleSection,
              const SizedBox(height: 16),
              controlsSection,
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(child: titleSection),
            const SizedBox(width: 20),
            controlsSection,
          ],
        );
      },
    );
  }

  Widget _buildSummaryCards() {
    final activeCount = _customers.where((c) => c.isActive).length;
    final totalSpend = _customers.fold<double>(
      0.0,
      (sum, c) => sum + (double.tryParse(c.totalSpend) ?? 0.0),
    );
    final totalOrders = _customers.fold<int>(
      0,
      (sum, c) => sum + c.totalOrders,
    );

    final cards = [
      {
        'title': 'Total Customers',
        'value': '${_customers.length}',
        'badge': '$activeCount Active',
        'suffix': ' accounts',
        'icon': Icons.group_rounded,
        'color': AppTheme.info,
      },
      {
        'title': 'Active Profiles',
        'value': '$activeCount',
        'badge': '${_customers.length - activeCount} Inactive',
        'suffix': ' profiles',
        'icon': Icons.verified_user_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Customer Spend',
        'value': _formatCurrency(totalSpend),
        'badge': 'Lifetime',
        'suffix': ' total spend',
        'icon': Icons.account_balance_wallet_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Total Orders',
        'value': '$totalOrders',
        'badge': 'Placed',
        'suffix': ' by customers',
        'icon': Icons.shopping_bag_rounded,
        'color': AppTheme.info,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1100
            ? 4
            : (constraints.maxWidth > 320 ? 2 : 1);

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            mainAxisExtent: constraints.maxWidth < 500 ? 124 : 122,
          ),
          itemCount: cards.length,
          itemBuilder: (context, index) {
            final card = cards[index];
            final color = card['color'] as Color;
            return Container(
              padding: const EdgeInsets.all(AppTheme.cardPadding),
              decoration: AppTheme.cardDecoration(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              card['title'] as String,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppTheme.textSecondary,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              card['value'] as String,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                                letterSpacing: -0.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      AppTheme.darkIconBox(
                        card['icon'] as IconData,
                        size: 38,
                        iconSize: 18,
                      ),
                    ],
                  ),
                  const Divider(height: 12, color: AppTheme.divider),
                  Text.rich(
                    overflow: TextOverflow.ellipsis,
                    TextSpan(
                      children: [
                        TextSpan(
                          text: card['badge'] as String,
                          style: TextStyle(
                            color: color,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        TextSpan(
                          text: card['suffix'] as String,
                          style: const TextStyle(
                            color: AppTheme.textSecondary,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildFilterBar() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final double fieldWidth = maxWidth < 480
            ? maxWidth
            : (maxWidth < 760 ? (maxWidth - 12) / 2 : 220.0);

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _buildFilterDropdown<String>(
              width: fieldWidth,
              label: 'Gender',
              icon: Icons.people_outline_rounded,
              value: _selectedGender,
              items: const [
                DropdownMenuItem(
                  value: 'ALL',
                  child: Text(
                    'All Genders',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'MALE',
                  child: Text(
                    'Male',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'FEMALE',
                  child: Text(
                    'Female',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'OTHER',
                  child: Text(
                    'Other',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedGender = val);
                }
              },
            ),
            _buildFilterDropdown<String>(
              width: fieldWidth,
              label: 'Status',
              icon: Icons.toggle_on_outlined,
              value: _selectedStatus,
              items: const [
                DropdownMenuItem(
                  value: 'ALL',
                  child: Text(
                    'All Status',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'ACTIVE',
                  child: Text(
                    'Active Only',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'INACTIVE',
                  child: Text(
                    'Inactive Only',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedStatus = val);
                }
              },
            ),
            _buildFilterDropdown<String>(
              width: fieldWidth,
              label: 'Sort By',
              icon: Icons.sort_rounded,
              value: _selectedSort,
              items: const [
                DropdownMenuItem(
                  value: 'DEFAULT',
                  child: Text(
                    'Default',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'SPEND_DESC',
                  child: Text(
                    'Total Spend',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'ORDERS_DESC',
                  child: Text(
                    'Total Orders',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
                DropdownMenuItem(
                  value: 'NAME_ASC',
                  child: Text(
                    'Name (A-Z)',
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                  ),
                ),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() => _selectedSort = val);
                }
              },
            ),
            if (_hasActiveFilters)
              TextButton.icon(
                onPressed: _resetFilters,
                icon: const Icon(Icons.restart_alt_rounded, size: 18),
                label: const Text('Reset Filters'),
                style: TextButton.styleFrom(foregroundColor: _primaryColor),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFilterDropdown<T>({
    required double width,
    required T value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required String label,
    required IconData icon,
  }) {
    return SizedBox(
      width: width,
      child: DropdownButtonFormField<T>(
        initialValue: value,
        isExpanded: true,
        items: items,
        onChanged: onChanged,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF1A1A1A),
          fontWeight: FontWeight.w500,
        ),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          prefixIcon: Icon(icon, size: 17, color: _primaryColor),
          filled: true,
          fillColor: Colors.white,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 11,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.grey[200]!),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: _primaryColor, width: 1.5),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(List<Customer> filteredCustomers) {
    if (_isLoading) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(50.0),
          child: CircularProgressIndicator(color: _primaryColor),
        ),
      );
    }

    if (_errorMessage != null && _customers.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          children: [
            const Icon(
              Icons.error_outline_rounded,
              size: 44,
              color: Colors.redAccent,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load customers',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _loadCustomers,
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: _primaryColor,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      );
    }

    if (filteredCustomers.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(50.0),
          child: Column(
            children: [
              Icon(
                Icons.person_search_rounded,
                size: 42,
                color: Colors.grey[400],
              ),
              const SizedBox(height: 10),
              Text(
                _customers.isEmpty
                    ? 'No customers registered yet.'
                    : 'No customers match the current filters.',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 780) {
          return _buildMobileCustomerList(filteredCustomers);
        }
        return _buildDesktopCustomerTable(
          filteredCustomers,
          constraints.maxWidth,
        );
      },
    );
  }

  Widget _buildDesktopCustomerTable(
    List<Customer> customers,
    double minWidth,
  ) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: ConstrainedBox(
        constraints: BoxConstraints(minWidth: minWidth),
        child: DataTable(
          headingRowHeight: 46,
          dataRowMinHeight: 62,
          dataRowMaxHeight: 70,
          horizontalMargin: 16,
          columnSpacing: 24,
          headingRowColor: WidgetStateProperty.all(AppTheme.subtleSurface),
          columns: const [
            DataColumn(
              label: Text(
                'CUSTOMER INFO',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'EMAIL ADDRESS',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'CONTACT',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'TOTAL SPEND',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'ORDERS',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'STATUS',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            DataColumn(
              label: Text(
                'ACTION',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
          rows: customers.map(_buildCustomerRow).toList(),
        ),
      ),
    );
  }

  DataRow _buildCustomerRow(Customer customer) {
    final name = _displayName(customer);
    final hasName = customer.fullName.trim().isNotEmpty;
    final initials = _initials(customer);
    final spend = double.tryParse(customer.totalSpend) ?? 0.0;

    return DataRow(
      cells: [
        DataCell(
          Row(
            children: [
              _buildAvatar(customer, initials, radius: 20),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: TextStyle(
                      fontWeight: hasName ? FontWeight.bold : FontWeight.w500,
                      fontStyle: hasName ? FontStyle.normal : FontStyle.italic,
                      color: hasName ? const Color(0xFF1A1A1A) : Colors.grey[600],
                    ),
                  ),
                  if (customer.gender.isNotEmpty)
                    Text(
                      customer.gender.toUpperCase(),
                      style: TextStyle(color: Colors.grey[500], fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
        ),
        DataCell(
          Text(
            customer.email.trim().isNotEmpty ? customer.email.trim() : 'N/A',
            style: TextStyle(
              color: customer.email.trim().isNotEmpty
                  ? const Color(0xFF1A1A1A)
                  : Colors.grey[500],
            ),
          ),
        ),
        DataCell(Text(_formatPhone(customer))),
        DataCell(
          Text(
            _formatCurrency(spend),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              '${customer.totalOrders} ${customer.totalOrders == 1 ? 'Order' : 'Orders'}',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        DataCell(_buildStatusBadge(customer.isActive)),
        DataCell(
          IconButton(
            tooltip: 'View Customer Details',
            icon: const Icon(
              Icons.visibility_outlined,
              color: _primaryColor,
              size: 20,
            ),
            onPressed: () => _showCustomerDetailsDialog(customer),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileCustomerList(List<Customer> customers) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(14),
      itemCount: customers.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final customer = customers[index];
        final name = _displayName(customer);
        final hasName = customer.fullName.trim().isNotEmpty;
        final spend = double.tryParse(customer.totalSpend) ?? 0.0;

        return InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _showCustomerDetailsDialog(customer),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    _buildAvatar(customer, _initials(customer), radius: 22),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontWeight:
                                  hasName ? FontWeight.bold : FontWeight.w500,
                              fontStyle:
                                  hasName ? FontStyle.normal : FontStyle.italic,
                              fontSize: 15,
                              color: hasName
                                  ? const Color(0xFF1A1A1A)
                                  : Colors.grey[600],
                            ),
                          ),
                          if (customer.gender.isNotEmpty)
                            Text(
                              customer.gender.toUpperCase(),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 11,
                              ),
                            ),
                        ],
                      ),
                    ),
                    _buildStatusBadge(customer.isActive),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.alternate_email_rounded,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        customer.email.trim().isNotEmpty
                            ? customer.email.trim()
                            : 'N/A',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.phone_android_rounded,
                      size: 14,
                      color: Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      _formatPhone(customer),
                      style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                    ),
                  ],
                ),
                const Divider(height: 20),
                Wrap(
                  spacing: 10,
                  runSpacing: 8,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildMetaChip(
                          _formatCurrency(spend),
                          _primaryColor,
                        ),
                        _buildMetaChip(
                          '${customer.totalOrders} ${customer.totalOrders == 1 ? 'Order' : 'Orders'}',
                          Colors.blueGrey,
                        ),
                        _buildMetaChip(
                          '${customer.loyaltyPoints} Pts',
                          Colors.teal,
                        ),
                      ],
                    ),
                    TextButton.icon(
                      onPressed: () => _showCustomerDetailsDialog(customer),
                      icon: const Icon(Icons.visibility_outlined, size: 16),
                      label: const Text('View'),
                      style: TextButton.styleFrom(
                        foregroundColor: _primaryColor,
                        padding: const EdgeInsets.symmetric(horizontal: 10),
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
  }

  Widget _buildAvatar(
    Customer customer,
    String initials, {
    required double radius,
  }) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFE3F2FD),
      backgroundImage: customer.profileImage.isNotEmpty
          ? appNetworkImageProvider(customer.profileImage)
          : null,
      child: customer.profileImage.isEmpty
          ? Text(
              initials,
              style: const TextStyle(
                color: _primaryColor,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }

  Widget _buildStatusBadge(bool isActive) {
    final color = isActive ? Colors.green : Colors.red;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        isActive ? 'ACTIVE' : 'INACTIVE',
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildMetaChip(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _showCustomerDetailsDialog(Customer customer) {
    final name = _displayName(customer);
    final email =
        customer.email.trim().isNotEmpty ? customer.email.trim() : 'N/A';
    final phone = _formatPhone(customer);
    final spend = double.tryParse(customer.totalSpend) ?? 0.0;
    final rawDate = customer.createdAt;
    final joinedDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'Recent';

    final metaParts = <String>[
      if (customer.gender.trim().isNotEmpty)
        'Gender: ${customer.gender.trim().toUpperCase()}',
      if (customer.dateOfBirth.trim().isNotEmpty)
        'DOB: ${customer.dateOfBirth.trim()}',
    ];

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        final screenSize = MediaQuery.of(context).size;
        return FadeTransition(
          opacity: anim1,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: screenSize.width * 0.9,
              constraints: BoxConstraints(
                maxWidth: 550,
                maxHeight: screenSize.height * 0.85,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 110,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 12,
                        right: 12,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: _primaryColor),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 52),
                        child: CircleAvatar(
                          radius: 48,
                          backgroundColor: Colors.white,
                          child: _buildAvatar(
                            customer,
                            _initials(customer),
                            radius: 44,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Text(
                      name,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  if (metaParts.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      metaParts.join(' • '),
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _buildStatusBadge(customer.isActive),
                  const SizedBox(height: 16),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _detailItem(
                            Icons.alternate_email_rounded,
                            'Email Address',
                            email,
                          ),
                          _detailItem(
                            Icons.phone_android_rounded,
                            'Phone Number',
                            phone,
                          ),
                          _detailItem(
                            Icons.shopping_bag_outlined,
                            'Order Summary',
                            '${customer.totalOrders} Orders • Spend: ${_formatCurrency(spend)}',
                          ),
                          _detailItem(
                            Icons.monetization_on_outlined,
                            'Loyalty Points',
                            '${customer.loyaltyPoints} Points',
                          ),
                          _detailItem(
                            Icons.calendar_today_rounded,
                            'Registration Date',
                            joinedDate,
                          ),
                          const SizedBox(height: 18),
                          Text(
                            'Saved Addresses (${customer.addresses.length})',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 10),
                          if (customer.addresses.isEmpty)
                            const Text(
                              'No registered addresses found.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            )
                          else
                            ...customer.addresses.map((address) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: address.isDefault
                                        ? _primaryColor.withValues(alpha: 0.3)
                                        : Colors.grey[200]!,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          address.addressType.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                            color: _primaryColor,
                                          ),
                                        ),
                                        if (address.isDefault)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: _primaryColor.withValues(
                                                alpha: 0.1,
                                              ),
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              'DEFAULT',
                                              style: TextStyle(
                                                color: _primaryColor,
                                                fontSize: 8,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      address.formattedAddress,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }),
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: _primaryColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Colors.grey[500],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
