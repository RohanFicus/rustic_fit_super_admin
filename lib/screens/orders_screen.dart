import 'package:flutter/material.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/tailor_model.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';
import 'package:ruscfit_super_admin/theme/app_theme.dart';
import 'package:ruscfit_super_admin/widgets/admin_table_view.dart';
import 'package:ruscfit_super_admin/widgets/app_network_image.dart';

typedef AssignTailorHandler =
    Future<OrderData> Function({
      required String orderId,
      required String tailorId,
    });

class OrdersScreen extends StatefulWidget {
  final Future<List<OrderData>> Function()? loadOrders;
  final Future<List<Tailor>> Function()? loadTailors;
  final AssignTailorHandler? onAssignTailor;

  const OrdersScreen({
    super.key,
    this.loadOrders,
    this.loadTailors,
    this.onAssignTailor,
  });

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
  final Set<String> _selectedOrderIds = {};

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
      final loader = widget.loadOrders ?? AdminService().getOrders;
      final data = await loader();
      if (!mounted) return;
      setState(() {
        _allOrders = data;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load orders: $e'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _showAssignTailorDialog(OrderData order) async {
    List<Tailor> tailors = [];
    bool loadingTailors = true;
    bool startedFetch = false;

    final selectedTailor = await showDialog<Tailor>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            if (!startedFetch) {
              startedFetch = true;
              final tailorsLoader =
                  widget.loadTailors ?? AdminService().getTailors;
              tailorsLoader()
                  .then((data) {
                    if (!dialogContext.mounted) return;
                    setDialogState(() {
                      tailors = data
                          .where((t) => t.isActive && t.isAvailable)
                          .toList();
                      loadingTailors = false;
                    });
                  })
                  .catchError((e) {
                    if (!dialogContext.mounted) return;
                    setDialogState(() {
                      loadingTailors = false;
                    });
                    ScaffoldMessenger.of(dialogContext).showSnackBar(
                      SnackBar(content: Text('Failed to load tailors: $e')),
                    );
                  });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              title: Text('Assign Tailor for Order ${order.orderNumber}'),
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
                                      backgroundImage: appNetworkImageProvider(
                                        tailor.profileImage,
                                      ),
                                    )
                                  : const CircleAvatar(
                                      backgroundColor: Color(0xFFF3E5F5),
                                      child: Icon(
                                        Icons.person,
                                        color: Color(0xFF6A1B9A),
                                      ),
                                    ),
                              title: Text(
                                '${tailor.firstName} ${tailor.lastName}',
                              ),
                              subtitle: Text(
                                '${tailor.specialization} • Exp: ${tailor.experienceYears}y',
                              ),
                              trailing: const Icon(Icons.chevron_right_rounded),
                              onTap: () {
                                Navigator.pop(dialogContext, tailor);
                              },
                            ),
                          );
                        },
                      ),
                    ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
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
      if (!mounted) return;
      setState(() => _isLoading = true);
      try {
        final assignFn =
            widget.onAssignTailor ?? AdminService().assignTailorToOrder;
        final updatedOrder = await assignFn(
          orderId: order.id,
          tailorId: selectedTailor.userId,
        );

        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Assigned ${selectedTailor.firstName} ${selectedTailor.lastName} to order ${updatedOrder.orderNumber.isNotEmpty ? updatedOrder.orderNumber : order.orderNumber}',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadOrders();
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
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

  Future<void> _showUpdateStatusDialog(OrderData order) async {
    final currentStatus = order.orderStatus;
    String? selectedStatus = currentStatus;

    final statuses = [
      {'value': 'ORDER_CREATED', 'label': 'Ordered (New)'},
      {'value': 'TAILOR_ASSIGNED', 'label': 'Tailor Assigned'},
      {'value': 'ORDER_ASSIGNED', 'label': 'Order Assigned'},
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
                initialValue: statuses.any((s) => s['value'] == selectedStatus)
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
        await AdminService().updateOrder(order.id, {'orderStatus': result});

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
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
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
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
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
                            '${order.customerAddress!.addressLine1}, ${order.customerAddress!.addressLine2}',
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
                                      image: appNetworkImageProvider(
                                        order.product!.productImage,
                                      ),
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
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    Text(
                                      'Code: ${order.product!.productCode}',
                                      style: TextStyle(
                                        color: Colors.grey[600],
                                        fontSize: 12,
                                      ),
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
                        _buildBillingRow(
                          'Delivery Charge',
                          '₹${order.deliveryCharge}',
                        ),
                        _buildBillingRow(
                          'Discount',
                          '-₹${order.discountAmount}',
                        ),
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
      return const Center(
        child: Text('No measurements captured for this order.'),
      );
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
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: m.isVerified
                            ? Colors.green[50]
                            : Colors.orange[50],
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
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                if (m.remarks.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Remarks: ${m.remarks}',
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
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
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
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
      case 'pending':
      case 'new':
        return 'New';
      case 'TAILOR_ASSIGNED':
      case 'ORDER_ASSIGNED':
      case 'assigned':
        return 'Assigned';
      case 'IN_TAILORING':
      case 'stitching':
      case 'STITCHING_STARTED':
        return 'In Tailoring';
      case 'READY_TO_SHIP':
      case 'READY_FOR_DELIVERY':
      case 'ready':
        return 'Ready';
      case 'DELIVERED':
        return 'Delivered';
      case 'CANCELLED':
        return 'Cancelled';
      default:
        return status
            .split('_')
            .where((part) => part.isNotEmpty)
            .map(
              (part) => part[0].toUpperCase() + part.substring(1).toLowerCase(),
            )
            .join(' ');
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'ORDER_CREATED':
      case 'pending':
      case 'new':
        return Colors.blue;
      case 'TAILOR_ASSIGNED':
      case 'TAILOR_ACCEPTED':
      case 'ORDER_ASSIGNED':
      case 'assigned':
        return Colors.orange;
      case 'IN_TAILORING':
      case 'stitching':
      case 'STITCHING_STARTED':
      case 'STITCHING_COMPLETED':
        return Colors.purple;
      case 'READY_TO_SHIP':
      case 'READY_FOR_DELIVERY':
      case 'OUT_FOR_DELIVERY':
      case 'ready':
        return Colors.teal;
      case 'DELIVERED':
      case 'CUSTOMER_CONFIRMED':
      case 'PAYMENT_SUCCESS':
      case 'QC_APPROVED':
        return Colors.green;
      case 'CANCELLED':
      case 'TAILOR_REJECTED':
      case 'ORDER_REJECTED':
      case 'QC_FAILED':
      case 'DELIVERY_FAILED':
      case 'PAYMENT_FAILED':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildStatusBadge(String status) {
    return AdminStatusPill(
      label: _getStatusLabel(status).toUpperCase(),
      color: _statusColor(status),
    );
  }

  bool _matchesOrderFilter(OrderData order, String filter) {
    final dbStatus = order.orderStatus;
    switch (filter) {
      case 'All':
        return true;
      case 'New':
        return dbStatus == 'ORDER_CREATED' ||
            dbStatus == 'pending' ||
            dbStatus == 'new';
      case 'Assigned':
        return dbStatus == 'TAILOR_ASSIGNED' ||
            dbStatus == 'TAILOR_ACCEPTED' ||
            dbStatus == 'ORDER_ASSIGNED' ||
            dbStatus == 'assigned';
      case 'In Tailoring':
        return dbStatus == 'IN_TAILORING' ||
            dbStatus == 'stitching' ||
            dbStatus == 'STITCHING_STARTED' ||
            dbStatus == 'STITCHING_COMPLETED';
      case 'Ready':
        return dbStatus == 'READY_TO_SHIP' ||
            dbStatus == 'READY_FOR_DELIVERY' ||
            dbStatus == 'OUT_FOR_DELIVERY' ||
            dbStatus == 'ready';
      case 'Delivered':
        return dbStatus == 'DELIVERED' || dbStatus == 'CUSTOMER_CONFIRMED';
      default:
        return true;
    }
  }

  IconData _filterTabIcon(String filter) {
    switch (filter) {
      case 'New':
        return Icons.fiber_new_outlined;
      case 'Assigned':
        return Icons.person_pin_outlined;
      case 'In Tailoring':
        return Icons.cut_outlined;
      case 'Ready':
        return Icons.local_shipping_outlined;
      case 'Delivered':
        return Icons.check_circle_outline_rounded;
      default:
        return Icons.format_list_bulleted_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredOrders = _allOrders.where((order) {
      if (!_matchesOrderFilter(order, _selectedFilter)) return false;

      final customerName =
          '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}'
              .toLowerCase();
      final orderNumber = order.orderNumber.toLowerCase();
      final itemDetails = order.product?.productName.toLowerCase() ?? '';

      return _searchQuery.isEmpty ||
          customerName.contains(_searchQuery) ||
          orderNumber.contains(_searchQuery) ||
          itemDetails.contains(_searchQuery);
    }).toList();

    final tabs = _filters.map((filter) {
      final count = _allOrders
          .where((o) => _matchesOrderFilter(o, filter))
          .length;
      return AdminFolderTabItem(
        key: filter,
        label: filter == 'All' ? 'All orders' : filter,
        icon: _filterTabIcon(filter),
        count: count,
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Order Management',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Showing ${filteredOrders.length} of ${_allOrders.length} orders • Track fulfillment & tailor assignments',
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.sectionGap),
        AdminTableCard(
          tabs: tabs,
          selectedTabKey: _selectedFilter,
          onTabSelected: (key) => setState(() => _selectedFilter = key),
          searchController: _searchController,
          searchHint: 'Filter orders by # or customer...',
          searchQuery: _searchQuery,
          hasActiveFilters: _searchQuery.isNotEmpty || _selectedFilter != 'All',
          onClearFilters: () {
            _searchController.clear();
            setState(() => _selectedFilter = 'All');
          },
          actions: [
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _loadOrders,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
              style: AppTheme.pillOutlinedButtonStyle(),
            ),
          ],
          child: _buildOrdersBody(filteredOrders),
        ),
      ],
    );
  }

  Widget _buildOrdersBody(List<OrderData> filteredOrders) {
    if (_isLoading) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(
          child: CircularProgressIndicator(color: AppTheme.primary),
        ),
      );
    }

    if (filteredOrders.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(48),
        child: Center(
          child: Text(
            'No orders found.',
            style: TextStyle(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth < 860) {
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: const EdgeInsets.all(14),
                itemCount: filteredOrders.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) =>
                    _buildMobileOrderCard(filteredOrders[index]),
              );
            }

            return buildAdminStyledDataTable(
              context: context,
              showCheckboxColumn: true,
              minWidth: constraints.maxWidth,
              columns: const [
                DataColumn(
                  label: AdminTableHeaderText('Order #', showSortArrow: true),
                ),
                DataColumn(label: AdminTableHeaderText('Customer')),
                DataColumn(label: AdminTableHeaderText('Item')),
                DataColumn(label: AdminTableHeaderText('Tailor')),
                DataColumn(label: AdminTableHeaderText('Status')),
                DataColumn(
                  numeric: true,
                  label: AdminTableHeaderText('Total'),
                ),
                DataColumn(label: AdminTableHeaderText('Created')),
                DataColumn(label: Text('')),
              ],
              rows: filteredOrders.map(_buildOrderRow).toList(),
            );
          },
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                _selectedOrderIds.isNotEmpty
                    ? '${_selectedOrderIds.length} selected • Showing ${filteredOrders.length} orders'
                    : 'Showing 1 to ${filteredOrders.length} of ${filteredOrders.length} entries',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              if (_selectedOrderIds.isNotEmpty)
                TextButton(
                  onPressed: () => setState(() => _selectedOrderIds.clear()),
                  child: const Text('Clear selection'),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMobileOrderCard(OrderData order) {
    final customerName =
        '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}'
            .trim();
    final customerDisplay = customerName.isEmpty ? 'Unknown' : customerName;
    final rawDate = order.createdAt;
    final dateStr = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'Recent';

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
              Expanded(
                child: Text(
                  order.orderNumber,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              _buildStatusBadge(order.orderStatus),
              _buildOrderRowMenu(order),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '$customerDisplay • ${order.product?.productName ?? 'N/A'}',
            style: const TextStyle(fontSize: 13, color: AppTheme.textPrimary),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
              Text(
                '₹${order.totalAmount}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  color: AppTheme.textPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOrderRowMenu(OrderData order) {
    return AdminRowOverflowMenu(
      onSelected: (value) {
        switch (value) {
          case 'view':
            _showOrderDetailsDialog(order);
            break;
          case 'assign':
            _showAssignTailorDialog(order);
            break;
          case 'status':
            _showUpdateStatusDialog(order);
            break;
        }
      },
      items: const [
        AdminRowActionItem(
          value: 'view',
          label: 'View Details',
          icon: Icons.visibility_outlined,
        ),
        AdminRowActionItem(
          value: 'assign',
          label: 'Assign/Edit Tailor',
          icon: Icons.edit_outlined,
        ),
        AdminRowActionItem(
          value: 'status',
          label: 'Update Order Status',
          icon: Icons.change_circle_outlined,
        ),
      ],
    );
  }

  DataRow _buildOrderRow(OrderData order) {
    final status = order.orderStatus;
    final orderNumber = order.orderNumber;
    final rawDate = order.createdAt;
    final dateStr = rawDate.length >= 10 ? rawDate.substring(0, 10) : 'Recent';

    final customerName =
        '${order.customer?.firstName ?? ''} ${order.customer?.lastName ?? ''}'
            .trim();
    final customerNameDisplay = customerName.isEmpty ? 'Unknown' : customerName;
    final itemDetails = order.product?.productName ?? 'N/A';
    final tailorName = order.tailor != null
        ? '${order.tailor!.firstName} ${order.tailor!.lastName}'.trim()
        : 'Unassigned';
    final isSelected = _selectedOrderIds.contains(order.id);

    return DataRow(
      selected: isSelected,
      onSelectChanged: (selected) {
        setState(() {
          if (selected == true) {
            _selectedOrderIds.add(order.id);
          } else {
            _selectedOrderIds.remove(order.id);
          }
        });
      },
      cells: [
        DataCell(
          Text(
            orderNumber,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        DataCell(
          Text(
            customerNameDisplay,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 13,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        DataCell(
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 160),
            child: Text(
              itemDetails,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppTheme.textSecondary,
              ),
            ),
          ),
        ),
        DataCell(
          tailorName == 'Unassigned'
              ? TextButton(
                  onPressed: () => _showAssignTailorDialog(order),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 30),
                  ),
                  child: const Text(
                    'Assign Now',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppTheme.warning,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : InkWell(
                  onTap: () => _showAssignTailorDialog(order),
                  borderRadius: BorderRadius.circular(4),
                  child: Text(
                    tailorName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.textPrimary,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
        ),
        DataCell(
          InkWell(
            onTap: () => _showUpdateStatusDialog(order),
            borderRadius: BorderRadius.circular(AppTheme.pillRadius),
            child: _buildStatusBadge(status),
          ),
        ),
        DataCell(
          Text(
            '₹${order.totalAmount}',
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppTheme.textPrimary,
            ),
          ),
        ),
        DataCell(
          Text(
            dateStr,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        DataCell(_buildOrderRowMenu(order)),
      ],
    );
  }
}
