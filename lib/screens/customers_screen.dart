import 'package:flutter/material.dart';

import '../models/customer_model.dart';
import '../services/admin_service.dart';
import '../widgets/app_network_image.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  List<Customer> _customers = [];
  bool _isLoading = true;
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
    setState(() => _isLoading = true);
    try {
      final data = await AdminService().getCustomers();
      setState(() {
        _customers = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load customers: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleStatus(Customer customer, bool val) async {
    // Optional status toggling logic placeholder
  }

  @override
  Widget build(BuildContext context) {
    var filteredCustomers = _customers.where((cust) {
      final fullName = cust.fullName.toLowerCase();
      final email = cust.email.toLowerCase();
      final phone = cust.mobile.toLowerCase();
      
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
      filteredCustomers.sort((a, b) {
        final spendA = double.tryParse(a.totalSpend) ?? 0.0;
        final spendB = double.tryParse(b.totalSpend) ?? 0.0;
        return spendB.compareTo(spendA);
      });
    } else if (_selectedSort == 'ORDERS_DESC') {
      filteredCustomers.sort((a, b) => b.totalOrders.compareTo(a.totalOrders));
    } else if (_selectedSort == 'NAME_ASC') {
      filteredCustomers.sort((a, b) => a.fullName.compareTo(b.fullName));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 20,
          runSpacing: 20,
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Customer Directory',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Manage user profiles, activity history, and registered addresses',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            Container(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : 320,
              height: 45,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search by Name, Email or Phone...',
                  hintStyle: TextStyle(fontSize: 13, color: Colors.grey),
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    color: Colors.grey,
                    size: 18,
                  ),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        
        // Search & Filter Controls Bar
        Wrap(
          spacing: 15,
          runSpacing: 15,
          children: [
            _buildFilterDropdown<String>(
              label: 'Gender',
              icon: Icons.people_outline_rounded,
              value: _selectedGender,
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('All Genders')),
                DropdownMenuItem(value: 'MALE', child: Text('Male')),
                DropdownMenuItem(value: 'FEMALE', child: Text('Female')),
                DropdownMenuItem(value: 'OTHER', child: Text('Other')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedGender = val;
                  });
                }
              },
            ),
            _buildFilterDropdown<String>(
              label: 'Status',
              icon: Icons.toggle_on_outlined,
              value: _selectedStatus,
              items: const [
                DropdownMenuItem(value: 'ALL', child: Text('All Status')),
                DropdownMenuItem(value: 'ACTIVE', child: Text('Active Only')),
                DropdownMenuItem(value: 'INACTIVE', child: Text('Inactive Only')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedStatus = val;
                  });
                }
              },
            ),
            _buildFilterDropdown<String>(
              label: 'Sort By',
              icon: Icons.sort_rounded,
              value: _selectedSort,
              items: const [
                DropdownMenuItem(value: 'DEFAULT', child: Text('Sort: Default')),
                DropdownMenuItem(value: 'SPEND_DESC', child: Text('Sort: Total Spend')),
                DropdownMenuItem(value: 'ORDERS_DESC', child: Text('Sort: Total Orders')),
                DropdownMenuItem(value: 'NAME_ASC', child: Text('Sort: Name (A-Z)')),
              ],
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedSort = val;
                  });
                }
              },
            ),
          ],
        ),
        const SizedBox(height: 30),

        // Customer Table
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.02),
                blurRadius: 15,
                offset: const Offset(0, 8),
              ),
            ],
            border: Border.all(color: Colors.grey[100]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _isLoading
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(50.0),
                        child: CircularProgressIndicator(
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    )
                  : filteredCustomers.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(50.0),
                            child: Text('No customers found.'),
                          ),
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            return SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: ConstrainedBox(
                                constraints: BoxConstraints(
                                  minWidth: constraints.maxWidth,
                                ),
                                child: DataTable(
                                  headingRowHeight: 56,
                                  dataRowMinHeight: 76,
                                  dataRowMaxHeight: 76,
                                  horizontalMargin: 24,
                                  columns: const [
                                    DataColumn(
                                      label: Text(
                                        'Customer Info',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Email Address',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Contact',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Total Spend',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Orders',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'Status',
                                        style: TextStyle(fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                    DataColumn(label: Text('')),
                                  ],
                                  rows: filteredCustomers.map((customer) {
                                    final initials = customer.firstName.isNotEmpty
                                        ? customer.firstName[0].toUpperCase()
                                        : 'U';
                                    return DataRow(
                                      cells: [
                                        DataCell(
                                          Row(
                                            children: [
                                              CircleAvatar(
                                                radius: 20,
                                                backgroundColor: const Color(0xFFE3F2FD),
                                                backgroundImage: customer.profileImage.isNotEmpty
                                                    ? appNetworkImageProvider(customer.profileImage)
                                                    : null,
                                                child: customer.profileImage.isEmpty
                                                    ? Text(
                                                        initials,
                                                        style: const TextStyle(
                                                          color: Color(0xFF6A1B9A),
                                                          fontWeight: FontWeight.bold,
                                                        ),
                                                      )
                                                    : null,
                                              ),
                                              const SizedBox(width: 12),
                                              Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                mainAxisAlignment: MainAxisAlignment.center,
                                                children: [
                                                  Text(
                                                    customer.fullName,
                                                    style: const TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                  if (customer.gender.isNotEmpty)
                                                    Text(
                                                      customer.gender.toUpperCase(),
                                                      style: TextStyle(
                                                        color: Colors.grey[500],
                                                        fontSize: 10,
                                                      ),
                                                    ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            customer.email.isNotEmpty ? customer.email : 'N/A',
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            customer.mobile.isNotEmpty
                                                ? '${customer.countryCode} ${customer.mobile}'
                                                : 'N/A',
                                          ),
                                        ),
                                        DataCell(
                                          Text(
                                            '₹${customer.totalSpend}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[100],
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              '${customer.totalOrders} Orders',
                                              style: const TextStyle(
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: customer.isActive
                                                  ? Colors.green.withOpacity(0.1)
                                                  : Colors.red.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(6),
                                            ),
                                            child: Text(
                                              customer.isActive ? 'ACTIVE' : 'INACTIVE',
                                              style: TextStyle(
                                                color: customer.isActive
                                                    ? Colors.green
                                                    : Colors.red,
                                                fontSize: 10,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ),
                                        DataCell(
                                          IconButton(
                                            icon: const Icon(
                                              Icons.visibility_outlined,
                                              color: Color(0xFF6A1B9A),
                                              size: 20,
                                            ),
                                            onPressed: () => _showCustomerDetailsDialog(customer),
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            );
                          },
                        ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
    required String label,
    required IconData icon,
  }) {
    return Container(
      width: 180,
      child: DropdownButtonFormField<T>(
        value: value,
        items: items,
        onChanged: onChanged,
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, size: 16, color: const Color(0xFF6A1B9A)),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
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
            borderSide: const BorderSide(color: Color(0xFF6A1B9A), width: 1.5),
          ),
        ),
      ),
    );
  }

  void _showCustomerDetailsDialog(Customer customer) {
    final name = customer.fullName;
    final email = customer.email.isNotEmpty ? customer.email : 'N/A';
    final phone = customer.mobile.isNotEmpty
        ? '${customer.countryCode} ${customer.mobile}'
        : 'N/A';
    final rawDate = customer.createdAt;
    final joinedDate = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'Recent';

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return FadeTransition(
          opacity: anim1,
          child: AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            contentPadding: EdgeInsets.zero,
            content: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: const BoxConstraints(maxWidth: 550, maxHeight: 750),
              child: Column(
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        height: 120,
                        decoration: const BoxDecoration(
                          color: Color(0xFFF3E5F5),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(20),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 20,
                        right: 20,
                        child: IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF6A1B9A)),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 60),
                        child: CircleAvatar(
                          radius: 50,
                          backgroundColor: Colors.white,
                          child: CircleAvatar(
                            radius: 46,
                            backgroundColor: const Color(0xFFE3F2FD),
                            backgroundImage: customer.profileImage.isNotEmpty
                                ? appNetworkImageProvider(customer.profileImage)
                                : null,
                            child: customer.profileImage.isEmpty
                                ? Text(
                                    name.isNotEmpty ? name[0].toUpperCase() : 'U',
                                    style: const TextStyle(
                                      fontSize: 36,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF6A1B9A),
                                    ),
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (customer.gender.isNotEmpty)
                    Text(
                      'Gender: ${customer.gender} | DOB: ${customer.dateOfBirth}',
                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                    ),
                  const SizedBox(height: 20),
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
                            Icons.monetization_on_outlined,
                            'Loyalty Points',
                            '${customer.loyaltyPoints} Points (Spend: ₹${customer.totalSpend})',
                          ),
                          _detailItem(
                            Icons.calendar_today_rounded,
                            'Registration Date',
                            joinedDate,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Saved Addresses',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          const SizedBox(height: 10),
                          if (customer.addresses.isEmpty)
                            const Text(
                              'No registered addresses found.',
                              style: TextStyle(color: Colors.grey, fontSize: 13),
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
                                        ? const Color(0xFF6A1B9A).withOpacity(0.3)
                                        : Colors.grey[200]!,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          address.addressType.toUpperCase(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                            color: Color(0xFF6A1B9A),
                                          ),
                                        ),
                                        if (address.isDefault)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFF6A1B9A).withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: const Text(
                                              'DEFAULT',
                                              style: TextStyle(
                                                color: Color(0xFF6A1B9A),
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
                                      style: TextStyle(color: Colors.grey[700], fontSize: 12),
                                    ),
                                  ],
                                ),
                              );
                            }),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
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
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: const Color(0xFF6A1B9A)),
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
