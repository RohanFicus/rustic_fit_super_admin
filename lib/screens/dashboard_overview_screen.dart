import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ruscfit_super_admin/models/dashboard_model.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';
import 'package:ruscfit_super_admin/theme/app_theme.dart';

class DashboardOverviewScreen extends StatefulWidget {
  final Function(String) onMenuSelected;
  final Future<DashboardData> Function()? loadDashboard;
  final Future<List<OrderData>> Function()? loadRecentOrders;

  const DashboardOverviewScreen({
    super.key,
    required this.onMenuSelected,
    this.loadDashboard,
    this.loadRecentOrders,
  });

  @override
  State<DashboardOverviewScreen> createState() =>
      _DashboardOverviewScreenState();
}

class _StatusStage {
  final String title;
  final Color color;
  final IconData icon;
  final List<String> statuses;

  const _StatusStage({
    required this.title,
    required this.color,
    required this.icon,
    required this.statuses,
  });
}

class _DashboardOverviewScreenState extends State<DashboardOverviewScreen>
    with SingleTickerProviderStateMixin {
  static const List<_StatusStage> _statusStages = [
    _StatusStage(
      title: 'Order & Payment',
      color: AppTheme.info,
      icon: Icons.receipt_long_rounded,
      statuses: [
        'ORDER_CREATED',
        'PAYMENT_PENDING',
        'PAYMENT_SUCCESS',
        'PAYMENT_FAILED',
        'ADMIN_REVIEW',
        'ADMIN_APPROVED',
        'ORDER_REJECTED',
      ],
    ),
    _StatusStage(
      title: 'Measurements',
      color: Colors.indigo,
      icon: Icons.straighten_rounded,
      statuses: [
        'MEASUREMENT_REQUIRED',
        'MEASUREMENT_SUBMITTED',
        'MEASUREMENT_VERIFIED',
      ],
    ),
    _StatusStage(
      title: 'Raw Cloth Pickup',
      color: AppTheme.warning,
      icon: Icons.inventory_rounded,
      statuses: [
        'RAW_CLOTH_PICKUP_ASSIGNED',
        'RAW_CLOTH_PICKUP_ACCEPTED',
        'RAW_CLOTH_PICKED',
        'RAW_CLOTH_DELIVERED_TO_TAILOR',
      ],
    ),
    _StatusStage(
      title: 'Tailoring',
      color: AppTheme.primary,
      icon: Icons.content_cut_rounded,
      statuses: [
        'TAILOR_ASSIGNED',
        'TAILOR_ACCEPTED',
        'TAILOR_REJECTED',
        'STITCHING_STARTED',
        'STITCHING_COMPLETED',
      ],
    ),
    _StatusStage(
      title: 'Quality Check',
      color: Colors.cyan,
      icon: Icons.verified_rounded,
      statuses: ['QUALITY_CHECK', 'QC_APPROVED', 'QC_FAILED'],
    ),
    _StatusStage(
      title: 'Alterations',
      color: Colors.deepOrange,
      icon: Icons.build_circle_rounded,
      statuses: [
        'ALTERATION_REQUIRED',
        'ALTERATION_ASSIGNED',
        'ALTERATION_IN_PROGRESS',
        'ALTERATION_COMPLETED',
      ],
    ),
    _StatusStage(
      title: 'Delivery & Completion',
      color: AppTheme.success,
      icon: Icons.local_shipping_rounded,
      statuses: [
        'READY_FOR_DELIVERY',
        'FINISHED_CLOTH_PICKUP_ASSIGNED',
        'FINISHED_CLOTH_PICKUP_ACCEPTED',
        'FINISHED_CLOTH_PICKED',
        'OUT_FOR_DELIVERY',
        'DELIVERY_FAILED',
        'DELIVERED',
        'CUSTOMER_CONFIRMED',
      ],
    ),
    _StatusStage(
      title: 'Cancelled',
      color: AppTheme.danger,
      icon: Icons.cancel_rounded,
      statuses: ['CANCELLED'],
    ),
  ];

  late AnimationController _staggerController;
  bool _isLoading = true;
  String? _errorMessage;
  DashboardData? _dashboard;
  List<OrderData> _recentOrders = [];
  bool _showAllStatuses = false;

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _loadDashboardData();
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  Future<void> _loadDashboardData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dashboardFetcher =
          widget.loadDashboard ?? AdminService().getDashboard;
      final ordersFetcher =
          widget.loadRecentOrders ?? AdminService().getOrders;

      final results = await Future.wait<dynamic>([
        dashboardFetcher(),
        ordersFetcher().catchError((_) => <OrderData>[]),
      ]);

      if (!mounted) return;
      final dashboard = results[0] as DashboardData;
      final orders = results[1] as List<OrderData>;

      setState(() {
        _dashboard = dashboard;
        _recentOrders = orders.take(5).toList();
        _isLoading = false;
      });

      _staggerController.forward(from: 0);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to load dashboard data: $_errorMessage'),
          backgroundColor: AppTheme.danger,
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

  String _formatStatusLabel(String rawStatus) {
    return rawStatus
        .split('_')
        .where((part) => part.isNotEmpty)
        .map((part) {
          if (part == 'QC') return 'QC';
          return part[0].toUpperCase() + part.substring(1).toLowerCase();
        })
        .join(' ');
  }

  Color _colorForStatus(String status) {
    for (final stage in _statusStages) {
      if (stage.statuses.contains(status)) {
        if (status.contains('FAILED') || status.contains('REJECTED')) {
          return AppTheme.danger;
        }
        if (status == 'DELIVERED' ||
            status == 'CUSTOMER_CONFIRMED' ||
            status == 'QC_APPROVED' ||
            status == 'PAYMENT_SUCCESS') {
          return AppTheme.success;
        }
        return stage.color;
      }
    }
    return Colors.grey;
  }

  Color _colorForPaymentStatus(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'SUCCESS':
      case 'COMPLETED':
        return AppTheme.success;
      case 'PENDING':
      case 'PARTIAL':
        return AppTheme.warning;
      case 'FAILED':
      case 'REFUNDED':
        return AppTheme.danger;
      default:
        return Colors.blueGrey;
    }
  }

  Future<void> _copyReportSummary() async {
    final data = _dashboard;
    if (data == null) return;

    final lines = <String>[
      'Ruscfit Super Admin - Dashboard Report',
      'Customers: ${data.activeCustomers}/${data.customers} active',
      'Products: ${data.activeProducts}/${data.products} active',
      'Tailors: ${data.activeTailors}/${data.tailors} active',
      'Delivery Partners: ${data.activeDeliveryPartners}/${data.deliveryPartners} active',
      'Total Orders: ${data.orders}',
      'Paid Revenue: ${_formatCurrency(data.totalPaidAmount)}',
      'Pending Balance: ${_formatCurrency(data.totalBalanceAmount)}',
      'Active Stitching Tasks: ${data.activeStitchingTasks}',
      'Completed Stitching Tasks: ${data.completedStitchingTasks}',
      'Active Delivery Tasks: ${data.activeDeliveryTasks}',
      'Pending Alterations: ${data.pendingAlterations}',
      'Active Alterations: ${data.activeAlterations}',
    ];

    await Clipboard.setData(ClipboardData(text: lines.join('\n')));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Dashboard summary copied to clipboard.'),
        backgroundColor: AppTheme.success,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  List<Map<String, dynamic>> _buildKpiItems(DashboardData data) {
    return [
      {
        'title': 'Total Orders',
        'value': '${data.orders}',
        'highlight': '${data.totalPaymentOrders} Tracked',
        'suffix': ' in payments',
        'highlightColor': AppTheme.info,
        'icon': Icons.shopping_bag_rounded,
        'menu': 'Orders',
      },
      {
        'title': 'Revenue Collected',
        'value': _formatCurrency(data.totalPaidAmount),
        'highlight': '${_formatCurrency(data.totalBalanceAmount)} Pending',
        'suffix': ' balance',
        'highlightColor': data.totalBalanceAmount > 0
            ? AppTheme.warning
            : AppTheme.success,
        'icon': Icons.account_balance_wallet_rounded,
        'menu': 'Transactions',
      },
      {
        'title': 'Customers',
        'value': '${data.customers}',
        'highlight': '${data.activeCustomers}/${data.customers} Active',
        'suffix': ' accounts',
        'highlightColor': AppTheme.success,
        'icon': Icons.group_rounded,
        'menu': 'Customers',
      },
      {
        'title': 'Products',
        'value': '${data.products}',
        'highlight': '${data.activeProducts}/${data.products} Active',
        'suffix': ' in catalog',
        'highlightColor': AppTheme.success,
        'icon': Icons.inventory_2_rounded,
        'menu': 'Products',
      },
      {
        'title': 'Tailors',
        'value': '${data.tailors}',
        'highlight': '${data.activeTailors}/${data.tailors} Active',
        'suffix': ' available',
        'highlightColor': AppTheme.success,
        'icon': Icons.content_cut_rounded,
        'menu': 'Tailors',
      },
      {
        'title': 'Delivery Partners',
        'value': '${data.deliveryPartners}',
        'highlight':
            '${data.activeDeliveryPartners}/${data.deliveryPartners} Active',
        'suffix': ' on roster',
        'highlightColor': AppTheme.success,
        'icon': Icons.local_shipping_rounded,
        'menu': 'Delivery Partners',
      },
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildHeader(),
        const SizedBox(height: AppTheme.sectionGap),
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(50.0),
              child: CircularProgressIndicator(color: AppTheme.primary),
            ),
          )
        else if (_dashboard == null)
          _buildErrorCard()
        else
          _buildDashboardContent(_dashboard!),
      ],
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 680;
        const titleBlock = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Dashboard Overview',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
                letterSpacing: -0.3,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Store counts, payment collection, operations, and order pipeline.',
              style: TextStyle(fontSize: 13, color: AppTheme.textSecondary),
            ),
          ],
        );

        final actions = Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            OutlinedButton.icon(
              onPressed: _isLoading ? null : _loadDashboardData,
              icon: const Icon(Icons.refresh_rounded, size: 16),
              label: const Text('Refresh'),
              style: AppTheme.outlinedButtonStyle(),
            ),
            ElevatedButton.icon(
              onPressed: _dashboard == null ? null : _copyReportSummary,
              icon: const Icon(Icons.download_rounded, size: 16),
              label: const Text('Copy Report'),
              style: AppTheme.primaryButtonStyle(),
            ),
          ],
        );

        if (isCompact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 12),
              actions,
            ],
          );
        }

        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Expanded(child: titleBlock),
            const SizedBox(width: 16),
            actions,
          ],
        );
      },
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 42,
            color: AppTheme.danger,
          ),
          const SizedBox(height: 10),
          const Text(
            'Unable to load dashboard metrics',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadDashboardData,
            icon: const Icon(Icons.refresh_rounded, size: 16),
            label: const Text('Try Again'),
            style: AppTheme.primaryButtonStyle(),
          ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(DashboardData data) {
    final kpis = _buildKpiItems(data);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Primary KPI Cards
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth > 1240
                ? 4
                : (constraints.maxWidth > 900
                      ? 3
                      : (constraints.maxWidth > 540 ? 2 : 1));

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: AppTheme.sectionGap,
                mainAxisSpacing: AppTheme.sectionGap,
                mainAxisExtent: 122,
              ),
              itemCount: kpis.length,
              itemBuilder: (context, index) =>
                  _buildMetricCard(kpis[index], index, kpis.length),
            );
          },
        ),
        const SizedBox(height: AppTheme.sectionGap),

        // 2. Operations & Payments Split Row
        LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth > 950) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: _buildOperationsCard(data)),
                  const SizedBox(width: AppTheme.sectionGap),
                  Expanded(child: _buildPaymentsCard(data)),
                ],
              );
            }
            return Column(
              children: [
                _buildOperationsCard(data),
                const SizedBox(height: AppTheme.sectionGap),
                _buildPaymentsCard(data),
              ],
            );
          },
        ),
        const SizedBox(height: AppTheme.sectionGap),

        // 3. Orders by Status Pipeline
        _buildOrderStatusPipelineCard(data),
        const SizedBox(height: AppTheme.sectionGap),

        // 4. Recent Orders Table
        _buildRecentOrdersCard(),
      ],
    );
  }

  Widget _buildMetricCard(
    Map<String, dynamic> metric,
    int index,
    int totalCount,
  ) {
    final animation = CurvedAnimation(
      parent: _staggerController,
      curve: Interval(
        (index / totalCount) * 0.4,
        ((index + 1) / totalCount) * 0.4 + 0.6,
        curve: Curves.easeOutCubic,
      ),
    );

    return FadeTransition(
      opacity: animation,
      child: Material(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.cardRadius),
          onTap: () => widget.onMenuSelected(metric['menu'] as String),
          child: Container(
            padding: const EdgeInsets.all(AppTheme.cardPadding),
            decoration: AppTheme.cardDecoration(
              backgroundColor: Colors.transparent,
            ),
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
                            metric['title'] as String,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            metric['value'] as String,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textPrimary,
                              letterSpacing: -0.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    AppTheme.darkIconBox(metric['icon'] as IconData),
                  ],
                ),
                const Divider(height: 14, color: AppTheme.divider),
                Text.rich(
                  overflow: TextOverflow.ellipsis,
                  TextSpan(
                    children: [
                      TextSpan(
                        text: metric['highlight'] as String,
                        style: TextStyle(
                          color: metric['highlightColor'] as Color,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      TextSpan(
                        text: metric['suffix'] as String,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCardHeader({
    required String title,
    String? subtitle,
    Widget? trailing,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.textPrimary,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }

  Widget _buildCardFooter(String text) {
    return Column(
      children: [
        const Divider(height: 20, color: AppTheme.divider),
        Row(
          children: [
            const Icon(
              Icons.schedule_rounded,
              size: 13,
              color: AppTheme.textSecondary,
            ),
            const SizedBox(width: 6),
            Text(
              text,
              style: const TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildOperationsCard(DashboardData data) {
    final tasks = [
      {
        'label': 'Active Stitching Tasks',
        'count': data.activeStitchingTasks,
        'icon': Icons.content_cut_rounded,
        'color': AppTheme.primary,
      },
      {
        'label': 'Completed Stitching',
        'count': data.completedStitchingTasks,
        'icon': Icons.task_alt_rounded,
        'color': AppTheme.success,
      },
      {
        'label': 'Active Delivery Tasks',
        'count': data.activeDeliveryTasks,
        'icon': Icons.local_shipping_rounded,
        'color': AppTheme.info,
      },
      {
        'label': 'Pending Alterations',
        'count': data.pendingAlterations,
        'icon': Icons.pending_actions_rounded,
        'color': AppTheme.warning,
      },
      {
        'label': 'Active Alterations',
        'count': data.activeAlterations,
        'icon': Icons.build_circle_rounded,
        'color': Colors.deepOrange,
      },
    ];

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            title: 'Operations & Tasks',
            subtitle: 'Live stitching, delivery, and alteration workload',
          ),
          const SizedBox(height: 14),
          LayoutBuilder(
            builder: (context, constraints) {
              final tileWidth = constraints.maxWidth > 420
                  ? (constraints.maxWidth - 10) / 2
                  : constraints.maxWidth;
              return Wrap(
                spacing: 10,
                runSpacing: 10,
                children: tasks.map((task) {
                  final color = task['color'] as Color;
                  return SizedBox(
                    width: tileWidth,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.subtleSurface,
                        borderRadius: BorderRadius.circular(
                          AppTheme.controlRadius,
                        ),
                        border: Border.all(color: AppTheme.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(7),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              task['icon'] as IconData,
                              color: color,
                              size: 16,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${task['count']}',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textPrimary,
                                  ),
                                ),
                                Text(
                                  task['label'] as String,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          _buildCardFooter('Synced from admin dashboard'),
        ],
      ),
    );
  }

  Widget _buildPaymentsCard(DashboardData data) {
    final totalValue = data.totalOrderValue;
    final paidRatio = totalValue > 0
        ? (data.totalPaidAmount / totalValue).clamp(0.0, 1.0)
        : 0.0;
    final paidPercent = (paidRatio * 100).toStringAsFixed(0);

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            title: 'Payments Summary',
            subtitle: 'Collected revenue vs outstanding balance',
            trailing: TextButton(
              onPressed: () => widget.onMenuSelected('Transactions'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: const Text('Transactions'),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppTheme.subtleSurface,
              borderRadius: BorderRadius.circular(AppTheme.controlRadius),
              border: Border.all(color: AppTheme.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Collection Progress ($paidPercent%)',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                    Text(
                      'Total: ${_formatCurrency(totalValue)}',
                      style: const TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: paidRatio,
                    minHeight: 7,
                    backgroundColor: const Color(0xFFE5E7EB),
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppTheme.success,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 14,
                  runSpacing: 4,
                  children: [
                    Text(
                      'Paid: ${_formatCurrency(data.totalPaidAmount)}',
                      style: const TextStyle(
                        color: AppTheme.success,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      'Balance: ${_formatCurrency(data.totalBalanceAmount)}',
                      style: const TextStyle(
                        color: AppTheme.warning,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (data.payments.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'No payment records available.',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            )
          else
            Column(
              children: data.payments.map((payment) {
                final color = _colorForPaymentStatus(payment.status);
                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.surface,
                    borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                    border: Border.all(color: AppTheme.border),
                  ),
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 6,
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              payment.status,
                              style: TextStyle(
                                color: color,
                                fontWeight: FontWeight.w700,
                                fontSize: 10,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${payment.orders} ${payment.orders == 1 ? 'order' : 'orders'}',
                            style: const TextStyle(
                              color: AppTheme.textSecondary,
                              fontWeight: FontWeight.w500,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Paid: ${_formatCurrency(payment.paidAmount)}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                              color: AppTheme.textPrimary,
                            ),
                          ),
                          Text(
                            'Balance: ${_formatCurrency(payment.balanceAmount)}',
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          _buildCardFooter('$paidPercent% of total order value collected'),
        ],
      ),
    );
  }

  Widget _buildOrderStatusPipelineCard(DashboardData data) {
    final statusesMap = data.ordersByStatus;
    final knownKeys = _statusStages.expand((s) => s.statuses).toSet();
    final extraKeys =
        statusesMap.keys.where((key) => !knownKeys.contains(key)).toList();

    final stagesToDisplay = [
      ..._statusStages,
      if (extraKeys.isNotEmpty)
        _StatusStage(
          title: 'Other',
          color: Colors.grey,
          icon: Icons.more_horiz_rounded,
          statuses: extraKeys,
        ),
    ];

    final nonZeroTotal = statusesMap.values.where((count) => count > 0).length;

    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 10,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Orders by Status Pipeline',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '$nonZeroTotal active ${nonZeroTotal == 1 ? 'status' : 'statuses'} • ${statusesMap.length} total tracked',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: Text('Active ($nonZeroTotal)'),
                    selected: !_showAllStatuses,
                    selectedColor: AppTheme.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: !_showAllStatuses
                          ? Colors.white
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _showAllStatuses = false),
                  ),
                  ChoiceChip(
                    label: Text('All (${statusesMap.length})'),
                    selected: _showAllStatuses,
                    selectedColor: AppTheme.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: _showAllStatuses
                          ? Colors.white
                          : AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                    onSelected: (_) => setState(() => _showAllStatuses = true),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: stagesToDisplay.map((stage) {
              final stageTotal = stage.statuses.fold<int>(
                0,
                (sum, key) => sum + (statusesMap[key] ?? 0),
              );
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: stageTotal > 0
                      ? stage.color.withValues(alpha: 0.08)
                      : AppTheme.subtleSurface,
                  borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                  border: Border.all(
                    color: stageTotal > 0
                        ? stage.color.withValues(alpha: 0.3)
                        : AppTheme.border,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      stage.icon,
                      size: 14,
                      color: stageTotal > 0
                          ? stage.color
                          : AppTheme.textSecondary,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      stage.title,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: stageTotal > 0
                            ? AppTheme.textPrimary
                            : AppTheme.textSecondary,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 1,
                      ),
                      decoration: BoxDecoration(
                        color: stageTotal > 0
                            ? stage.color
                            : const Color(0xFFE5E7EB),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$stageTotal',
                        style: TextStyle(
                          color: stageTotal > 0
                              ? Colors.white
                              : AppTheme.textSecondary,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
          const Divider(height: 24, color: AppTheme.divider),
          if (statusesMap.isEmpty)
            const Text(
              'No order status breakdown available.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            )
          else if (!_showAllStatuses && nonZeroTotal == 0)
            const Text(
              'All order status counters are currently 0. Switch to "All" to inspect all statuses.',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: stagesToDisplay.map((stage) {
                final stageKeys = stage.statuses.where((key) {
                  if (!statusesMap.containsKey(key)) return false;
                  return _showAllStatuses || (statusesMap[key] ?? 0) > 0;
                }).toList();

                if (stageKeys.isEmpty) return const SizedBox.shrink();

                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.title.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textSecondary,
                          letterSpacing: 0.7,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: stageKeys.map((statusKey) {
                          final count = statusesMap[statusKey] ?? 0;
                          final color = _colorForStatus(statusKey);
                          final isNonZero = count > 0;
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: isNonZero
                                  ? color.withValues(alpha: 0.08)
                                  : AppTheme.subtleSurface,
                              borderRadius: BorderRadius.circular(
                                AppTheme.controlRadius,
                              ),
                              border: Border.all(
                                color: isNonZero
                                    ? color.withValues(alpha: 0.3)
                                    : AppTheme.border,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  _formatStatusLabel(statusKey),
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isNonZero
                                        ? FontWeight.w600
                                        : FontWeight.w400,
                                    color: isNonZero
                                        ? AppTheme.textPrimary
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '$count',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: isNonZero
                                        ? color
                                        : AppTheme.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildRecentOrdersCard() {
    return Container(
      padding: const EdgeInsets.all(AppTheme.cardPadding),
      decoration: AppTheme.cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCardHeader(
            title: 'Recent Orders',
            subtitle: 'Latest customer orders across the platform',
            trailing: TextButton.icon(
              onPressed: () => widget.onMenuSelected('Orders'),
              icon: const Icon(Icons.arrow_forward_rounded, size: 16),
              label: const Text('View All Orders'),
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.textPrimary,
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          _recentOrders.isEmpty
              ? const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20.0),
                    child: Text(
                      'No recent orders.',
                      style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: 13,
                      ),
                    ),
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
                          headingRowHeight: 44,
                          dataRowMinHeight: 54,
                          dataRowMaxHeight: 62,
                          horizontalMargin: 16,
                          columnSpacing: 28,
                          headingRowColor: WidgetStateProperty.all(
                            AppTheme.subtleSurface,
                          ),
                          columns: const [
                            DataColumn(
                              label: Text(
                                'ORDER ID',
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
                                'CUSTOMER',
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
                                'PRODUCT',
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
                                'AMOUNT',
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
                          rows: _recentOrders.map(_buildOrderRow).toList(),
                        ),
                      ),
                    );
                  },
                ),
        ],
      ),
    );
  }

  DataRow _buildOrderRow(OrderData order) {
    final statusColor = _colorForStatus(order.orderStatus);
    final dateStr =
        order.createdAt.length >= 10 ? order.createdAt.substring(0, 10) : 'Recent';
    final customerName = (order.customer?.fullName ?? '').isNotEmpty
        ? order.customer!.fullName
        : 'Unknown';
    final productName = order.product?.productName.isNotEmpty == true
        ? order.product!.productName
        : 'Custom Order';
    final amountValue = double.tryParse(order.totalAmount) ?? 0.0;

    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                order.orderNumber.isNotEmpty ? order.orderNumber : order.id,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  color: AppTheme.textPrimary,
                ),
              ),
              Text(
                dateStr,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        DataCell(
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                backgroundColor: AppTheme.subtleSurface,
                child: Text(
                  customerName[0].toUpperCase(),
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                customerName,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        DataCell(Text(productName, style: const TextStyle(fontSize: 13))),
        DataCell(
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              _formatStatusLabel(order.orderStatus),
              style: TextStyle(
                color: statusColor,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
        DataCell(
          Text(
            _formatCurrency(amountValue),
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ),
        DataCell(
          IconButton(
            icon: const Icon(
              Icons.open_in_new_rounded,
              size: 18,
              color: AppTheme.textSecondary,
            ),
            onPressed: () => widget.onMenuSelected('Orders'),
            tooltip: 'Open Orders',
          ),
        ),
      ],
    );
  }
}
