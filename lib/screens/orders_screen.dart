import 'package:flutter/material.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/tailor_model.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';
import 'package:ruscfit_super_admin/widgets/app_network_image.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  String _selectedFilter = 'All';
  final List<String> _filters = [
    'All',
    'New',
    'Assigned',
    'In Tailoring',
    'Ready',
    'Delivered',
  ];

  List<OrderData> _allOrders = [];
  bool _isLoading = true;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadOrders();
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

  Future<void> _loadOrders() async {
    setState(() => _isLoading = true);
    try {
      final data = await AdminService().getOrders();
      setState(() {
        _allOrders = data;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load orders: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showAssignTailorDialog(OrderData order) async {
    List<Tailor> tailors = [];
    bool loadingTailors = true;

    final selectedTailor = await showDialog<Tailor>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            if (loadingTailors) {
              AdminService().getTailors().then((data) {
                setDialogState(() {
                  tailors = data.where((t) => t.isActive && t.isAvailable).toList();
                  loadingTailors = false;
                });
              }).catchError((e) {
                setDialogState(() {
                  loadingTailors = false;
                });
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to load tailors: $e')),
                );
              });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text(
                'Assign Tailor for Order ${order.orderNumber}',
              ),
              content: loadingTailors
                  ? const SizedBox(
                      height: 100,
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF6A1B9A),
                        ),
                      ),
                    )
                  : tailors.isEmpty
                      ? const Text('No tailors available.')
                      : SizedBox(
                          width: 400,
                          height: 300,
                          child: ListView.builder(
                            itemCount: tailors.length,
                            itemBuilder: (context, index) {
                              final tailor = tailors[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 4),
                                child: ListTile(
                                  leading: tailor.profileImage.isNotEmpty
                                      ? CircleAvatar(
                                          backgroundImage: appNetworkImageProvider(tailor.profileImage),
                                        )
                                      : const CircleAvatar(
                                          backgroundColor: Color(0xFFF3E5F5),
                                          child: Icon(
                                            Icons.person,
                                            color: Color(0xFF6A1B9A),
                                          ),
                                        ),
                                  title: Text('${tailor.firstName} ${tailor.lastName}'),
                                  subtitle: Text(
                                    '${tailor.specialization} • Exp: ${tailor.experienceYears}y',
                                  ),
                                  trailing: const Icon(Icons.chevron_right_rounded),
                                  onTap: () {
                                    Navigator.pop(context, tailor);
                                  },
                                ),
                              );
                            },
                          ),
                        ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (selectedTailor != null) {
      setState(() => _isLoading = true);
      try {
        await AdminService().updateOrder(order.id, {
          'tailorId': selectedTailor.id,
          'orderStatus': 'ORDER_ASSIGNED',
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Assigned ${selectedTailor.firstName} ${selectedTailor.lastName} to order ${order.orderNumber}',
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        _loadOrders();
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to assign tailor: $e'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  Future<void> _showUpdateStatusDialog(OrderData order) async {
    final currentStatus = order.orderStatus;
    String? selectedStatus = currentStatus;

    final statuses = [
      {'value': 'ORDER_CREATED', 'label': 'Ordered (New)'},
      {'value': 'ORDER_ASSIGNED', 'label': 'Tailor Assigned'},
      {'value': 'IN_TAILORING', 'label': 'In Tailoring'},
      {'value': 'READY_TO_SHIP', 'label': 'Ready to Ship'},
      {'value': 'DELIVERED', 'label': 'Delivered'},
      {'value': 'CANCELLED', 'label': 'Cancelled'},
    ];

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),
          title: Text('Update Status for Order ${order.orderNumber}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Select new order status:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: statuses.any((s) => s['value'] == selectedStatus)
                    ? selectedStatus
                    : statuses.first['value'],
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                items: statuses.map((status) {
                  return DropdownMenuItem<String>(
                    value: status['value'],
                    child: Text(status['label']!),
                  );
                }).toList(),
                onChanged: (val) {
                  selectedStatus = val;
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, selectedStatus),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6A1B9A),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Update'),
            ),
          ],
        );
      },
    );

    if (result != null && result != currentStatus) {
      setState(() => _isLoading = true);
      try {
        await AdminService().updateOrder(order.id, {
          'orderStatus': result,
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Updated order ${order.orderNumber} status to ${_getStatusLabel(result)}',
              ),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
        _loadOrders();
      } catch (e) {
        setState(() => _isLoading = false);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Failed to update status: $e'),
              backgroundColor: Colors.redAccent,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _showOrderDetailsDialog(OrderData order) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Container(
            width: 900,
            height: 650,
            padding: const EdgeInsets.all(24),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left Column: Order Summary Info
                Expanded(
                  flex: 4,
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              order.orderNumber,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF6A1B9A),
                              ),
                            ),
                            _buildStatusBadge(order.orderStatus),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Ordered on: ${order.createdAt.length >= 10 ? order.createdAt.substring(0, 10) : order.createdAt}',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        const Divider(height: 32),

                        // Customer Details
                        const Text(
                          'CUSTOMER DETAILS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                        Text('Email: ${order.customer?.email ?? 'N/A'}'),
                        Text('Phone: ${order.customer?.mobile ?? 'N/A'}'),
                        const Divider(height: 32),

                        // Delivery Address
                        const Text(
                          'DELIVERY ADDRESS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (order.customerAddress != null) ...[
                          Text(
                            '${order.customerAddress!.addressLine1}, ${order.customerAddress!.addressLine2 ?? ''}',
                            style: const TextStyle(fontSize: 14),
                          ),
                          Text(
                            '${order.customerAddress!.city}, ${order.customerAddress!.state} - ${order.customerAddress!.pincode}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ] else
                          const Text('No address specified'),
                        const Divider(height: 32),

                        // Product details
                        const Text(
                          'PRODUCT DETAILS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (order.product != null) ...[
                          Row(
                            children: [
                              if (order.product!.productImage.isNotEmpty)
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    image: DecorationImage(
                                      image: appNetworkImageProvider(order.product!.productImage),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      order.product!.productName,
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    Text(
                                      'Code: ${order.product!.productCode}',
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ] else
                          const Text('No product details'),
                        const Divider(height: 32),

                        // Financial breakdown
                        const Text(
                          'BILLING DETAILS',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildBillingRow('Subtotal', '₹${order.subtotal}'),
                        _buildBillingRow('Delivery Charge', '₹${order.deliveryCharge}'),
                        _buildBillingRow('Discount', '-₹${order.discountAmount}'),
                        _buildBillingRow('Tax Amount', '₹${order.taxAmount}'),
                        const Divider(),
                        _buildBillingRow(
                          'Total Amount',
                          '₹${order.totalAmount}',
                          isTotal: true,
                        ),
                        const SizedBox(height: 12),
                        Text('Payment Method: ${order.paymentMethod}'),
                        Text('Payment Status: ${order.paymentStatus}'),
                      ],
                    ),
                  ),
                ),

                const VerticalDivider(width: 32),

                // Right Column: Measurements & Tracking Timeline Tabs
                Expanded(
                  flex: 5,
                  child: DefaultTabController(
                    length: 2,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const TabBar(
                          labelColor: Color(0xFF6A1B9A),
                          unselectedLabelColor: Colors.grey,
                          indicatorColor: Color(0xFF6A1B9A),
                          tabs: [
                            Tab(text: 'Measurements'),
                            Tab(text: 'Tracking History'),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Expanded(
                          child: TabBarView(
                            children: [
                              // Measurements Tab
                              _buildMeasurementsTab(order),
                              // Tracking History Tab
                              _buildTrackingTab(order),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBillingRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
              fontSize: isTotal ? 16 : 14,
              color: isTotal ? const Color(0xFF6A1B9A) : Colors.black,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMeasurementsTab(OrderData order) {
    if (order.measurements.isEmpty) {
      return const Center(child: Text('No measurements captured for this order.'));
    }

    return ListView.builder(
      itemCount: order.measurements.length,
      itemBuilder: (context, index) {
        final m = order.measurements[index];
        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      m.measurement?.measurementName ?? 'Unknown',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: m.isVerified ? Colors.green[50] : Colors.orange[50],
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        m.isVerified ? 'Verified' : 'Pending Verification',
                        style: TextStyle(
                          color: m.isVerified ? Colors.green : Colors.orange,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      'Value: ',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    Text(
                      '${m.measurementValue} ${m.measurement?.measurementUnit ?? ''}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                  ],
                ),
                if (m.remarks.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Remarks: ${m.remarks}',
                    style: TextStyle(color: Colors.grey[700], fontSize: 12, fontStyle: FontStyle.italic),
                  ),
                ],
                if (m.capturedByUser != null) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Captured by: ${m.capturedByUser!.fullName} (${m.capturedRole})',
                    style: TextStyle(color: Colors.grey[600], fontSize: 11),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTrackingTab(OrderData order) {
    if (order.tracking.isEmpty) {
      return const Center(child: Text('No tracking details available.'));
    }

    return ListView.builder(
      itemCount: order.tracking.length,
      itemBuilder: (context, index) {
        final t = order.tracking[index];
        final isLast = index == order.tracking.length - 1;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(
                    color: Color(0xFF6A1B9A),
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Container(
                    width: 2,
                    height: 50,
                    color: const Color(0xFFE0E0E0),
                  ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    t.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  Text(
                    t.description,
                    style: TextStyle(color: Colors.grey[700], fontSize: 13),
                  ),
                  Text(
                    t.eventTime.length >= 19
                        ? t.eventTime.substring(0, 19).replaceAll('T', ' ')
                        : t.eventTime,
                    style: TextStyle(color: Colors.grey[500], fontSize: 11),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'ORDER_CREATED':
        return 'New';
      case 'ORDER_ASSIGNED':
        return 'Assigned';
      case 'IN_TAILORING':
        return 'In Tailoring';
      case 'READY_TO_SHIP':
        return 'Ready';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status;
    }
  }

  Widget _buildStatusBadge(String status) {
    Color statusColor;
    final label = _getStatusLabel(status);
    switch (status) {
      case 'ORDER_CREATED':
      case 'pending':
      case 'new':
        statusColor = Colors.blue;
        break;
      case 'ORDER_ASSIGNED':
      case 'assigned':
        statusColor = Colors.orange;
        break;
      case 'IN_TAILORING':
      case 'stitching':
        statusColor = Colors.purple;
        break;
      case 'READY_TO_SHIP':
      case 'ready':
        statusColor = Colors.teal;
        break;
      case 'DELIVERED':
        statusColor = Colors.green;
        break;
      case 'CANCELLED':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: statusColor.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: statusColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Filter and search
    List<OrderData> filteredOrders = _allOrders.where((order) {
      final dbStatus = order.orderStatus;
      
      bool statusMatch = false;
      if (_selectedFilter == 'All') {
        statusMatch = true;
      } else if (_selectedFilter == 'New') {
        statusMatch = dbStatus == 'ORDER_CREATED' || dbStatus == 'pending' || dbStatus == 'new';
      } else if (_selectedFilter == 'Assigned') {
        statusMatch = dbStatus == 'ORDER_ASSIGNED' || dbStatus == 'assigned';
      } else if (_selectedFilter == 'In Tailoring') {
        statusMatch = dbStatus == 'IN_TAILORING' || dbStatus == 'stitching';
      } else if (_selectedFilter == 'Ready') {
        statusMatch = dbStatus == 'READY_TO_SHIP' || dbStatus == 'ready';
      } else if (_selectedFilter == 'Delivered') {
        statusMatch = dbStatus == 'DELIVERED';
      }

      final customerName = '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}'.toLowerCase();
      final orderNumber = order.orderNumber.toLowerCase();
      final itemDetails = order.product?.productName.toLowerCase() ?? '';

      final searchMatch =
          _searchQuery.isEmpty ||
          customerName.contains(_searchQuery) ||
          orderNumber.contains(_searchQuery) ||
          itemDetails.contains(_searchQuery);

      return statusMatch && searchMatch;
    }).toList();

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
                  'Order Management',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Total ${filteredOrders.length} orders found',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildSearchBar(context),
              ],
            ),
          ],
        ),
        const SizedBox(height: 25),

        // Filter & Summary Stats
        Wrap(
          spacing: 16,
          runSpacing: 16,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width < 1100
                  ? (MediaQuery.of(context).size.width < 600
                        ? double.infinity
                        : 400)
                  : 600,
              height: 45,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _filters.length,
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = _selectedFilter == filter;
                  return Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilterChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) =>
                          setState(() => _selectedFilter = filter),
                      backgroundColor: Colors.white,
                      selectedColor: const Color(0xFF6A1B9A).withOpacity(0.1),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? const Color(0xFF6A1B9A)
                            : Colors.grey[700],
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                        fontSize: 13,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: BorderSide(
                          color: isSelected
                              ? const Color(0xFF6A1B9A)
                              : Colors.grey[200]!,
                        ),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),

        const SizedBox(height: 25),

        // Orders Table
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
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
                  : filteredOrders.isEmpty
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(50.0),
                            child: Text('No orders found.'),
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
                                  dataRowHeight: 72,
                                  horizontalMargin: 24,
                                  columnSpacing: 24,
                                  headingRowColor: MaterialStateProperty.all(
                                    Colors.grey[50],
                                  ),
                                  columns: const [
                                    DataColumn(
                                      label: Text(
                                        'ORDER INFO',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'CUSTOMER',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'ITEM DETAILS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'ASSIGNED TAILOR',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'STATUS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'AMOUNT',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                    DataColumn(
                                      label: Text(
                                        'ACTIONS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                  rows: filteredOrders
                                      .map((order) => _buildOrderRow(order))
                                      .toList(),
                                ),
                              ),
                            );
                          },
                        ),
              // Pagination Placeholder
              Padding(
                padding: const EdgeInsets.all(20),
                child: Wrap(
                  spacing: 20,
                  runSpacing: 20,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Showing 1 to ${filteredOrders.length} of ${filteredOrders.length} entries',
                      style: TextStyle(color: Colors.grey[600], fontSize: 13),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildPageButton(Icons.chevron_left_rounded, false),
                        const SizedBox(width: 8),
                        _buildPageNumber(1, true),
                        const SizedBox(width: 8),
                        _buildPageButton(Icons.chevron_right_rounded, true),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width < 600 ? double.infinity : 320,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: TextField(
        controller: _searchController,
        decoration: const InputDecoration(
          hintText: 'Search by Order ID or Name...',
          hintStyle: TextStyle(fontSize: 14, color: Colors.grey),
          prefixIcon: Icon(Icons.search_rounded, color: Colors.grey, size: 20),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  DataRow _buildOrderRow(OrderData order) {
    Color statusColor;
    final status = order.orderStatus;
    switch (status) {
      case 'ORDER_CREATED':
      case 'pending':
      case 'new':
        statusColor = Colors.blue;
        break;
      case 'ORDER_ASSIGNED':
      case 'assigned':
        statusColor = Colors.orange;
        break;
      case 'IN_TAILORING':
      case 'stitching':
        statusColor = Colors.purple;
        break;
      case 'READY_TO_SHIP':
      case 'ready':
        statusColor = Colors.teal;
        break;
      case 'DELIVERED':
        statusColor = Colors.green;
        break;
      case 'CANCELLED':
        statusColor = Colors.red;
        break;
      default:
        statusColor = Colors.grey;
    }

    final orderNumber = order.orderNumber;
    final rawDate = order.createdAt;
    final dateStr = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'Recent';

    final customerName = '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}'.trim();
    final customerNameDisplay = customerName.isEmpty ? 'Unknown' : customerName;

    final itemDetails = order.product?.productName ?? 'N/A';

    final tailorName = order.tailor != null
        ? '${order.tailor!.firstName} ${order.tailor!.lastName}'
        : 'Unassigned';

    final amount = order.totalAmount;

    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                orderNumber,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF6A1B9A),
                ),
              ),
              Text(
                dateStr,
                style: TextStyle(fontSize: 11, color: Colors.grey[500]),
              ),
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 14,
                backgroundColor: const Color(0xFFF3E5F5),
                child: Text(
                  customerNameDisplay.isNotEmpty ? customerNameDisplay[0] : 'U',
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF6A1B9A),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                customerNameDisplay,
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                itemDetails,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          tailorName == 'Unassigned'
              ? TextButton(
                  onPressed: () => _showAssignTailorDialog(order),
                  child: const Text(
                    'Assign Now',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              : InkWell(
                  onTap: () => _showAssignTailorDialog(order),
                  borderRadius: BorderRadius.circular(4),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person_outline_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          tailorName,
                          style: const TextStyle(
                            fontSize: 13,
                            decoration: TextDecoration.underline,
                            color: Color(0xFF6A1B9A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
        DataCell(
          InkWell(
            onTap: () => _showUpdateStatusDialog(order),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: statusColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _getStatusLabel(status),
                    style: TextStyle(
                      color: statusColor,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    Icons.arrow_drop_down_rounded,
                    color: statusColor,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ),
        DataCell(
          Text('₹$amount', style: const TextStyle(fontWeight: FontWeight.bold)),
        ),
        DataCell(
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => _showOrderDetailsDialog(order),
                tooltip: 'View',
              ),
              IconButton(
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => _showAssignTailorDialog(order),
                tooltip: 'Assign/Edit Tailor',
              ),
              IconButton(
                icon: const Icon(
                  Icons.change_circle_outlined,
                  size: 20,
                  color: Colors.grey,
                ),
                onPressed: () => _showUpdateStatusDialog(order),
                tooltip: 'Update Order Status',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPageButton(IconData icon, bool enabled) {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Icon(
        icon,
        size: 18,
        color: enabled ? Colors.black87 : Colors.grey[300],
      ),
    );
  }

  Widget _buildPageNumber(int number, bool isSelected) {
    return Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFF6A1B9A) : Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isSelected ? const Color(0xFF6A1B9A) : Colors.grey[200]!,
        ),
      ),
      child: Text(
        '$number',
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.black87,
          fontWeight: FontWeight.bold,
          fontSize: 13,
        ),
      ),
    );
  }
}
