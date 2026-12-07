import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ruscfit_super_admin/models/order_model.dart';
import 'package:ruscfit_super_admin/models/payment_attempt_model.dart';
import 'package:ruscfit_super_admin/services/admin_service.dart';
import 'package:ruscfit_super_admin/theme/app_theme.dart';

class TransactionsScreen extends StatefulWidget {
  final Future<List<PaymentAttempt>> Function()? loadPaymentAttempts;
  final Future<List<OrderData>> Function()? loadOrders;

  const TransactionsScreen({
    super.key,
    this.loadPaymentAttempts,
    this.loadOrders,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  static const Color _primaryColor = AppTheme.primary;

  List<PaymentAttempt> _attempts = [];
  Map<String, OrderData> _ordersById = {};
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedPaymentStatus = 'ALL';
  String _selectedOrderPaymentStatus = 'ALL';
  String _selectedPlan = 'ALL';
  bool _showAdvancedFilters = false;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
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

  Future<void> _loadTransactions() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final attemptsFetcher =
          widget.loadPaymentAttempts ?? AdminService().getPaymentAttempts;
      final ordersFetcher = widget.loadOrders ?? AdminService().getOrders;

      final attemptsFuture = attemptsFetcher();
      final ordersFuture = ordersFetcher().catchError((_) => <OrderData>[]);

      final results = await Future.wait<dynamic>([
        attemptsFuture,
        ordersFuture,
      ]);

      if (!mounted) return;
      final attempts = results[0] as List<PaymentAttempt>;
      final orders = results[1] as List<OrderData>;
      final ordersMap = <String, OrderData>{
        for (final order in orders)
          if (order.id.isNotEmpty) order.id: order,
      };

      setState(() {
        _attempts = attempts;
        _ordersById = ordersMap;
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
          content: Text('Failed to load transactions: $message'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatCurrency(double amount, {String currency = 'INR'}) {
    final symbol = currency.toUpperCase() == 'INR' ? '₹' : '$currency ';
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

    return '${isNegative ? '-' : ''}$symbol$buffer.$decPart';
  }

  String _shortUuid(String id) {
    if (id.isEmpty) return 'N/A';
    return id.length > 8 ? '${id.substring(0, 8)}...' : id;
  }

  String _resolvedOrderLabel(PaymentAttempt attempt) {
    final order = _ordersById[attempt.orderId];
    if (order != null && order.orderNumber.isNotEmpty) {
      return order.orderNumber;
    }
    return _shortUuid(attempt.orderId);
  }

  String _resolvedCustomerLabel(PaymentAttempt attempt) {
    final order = _ordersById[attempt.orderId];
    final fullName = order?.customer?.fullName.trim() ?? '';
    if (fullName.isNotEmpty) {
      return fullName;
    }
    return _shortUuid(attempt.customerId);
  }

  List<String> get _availablePaymentStatuses {
    final statuses = <String>{'ALL'};
    for (final a in _attempts) {
      if (a.paymentStatus.isNotEmpty) {
        statuses.add(a.paymentStatus.toUpperCase());
      }
    }
    return statuses.toList();
  }

  List<String> get _availableOrderPaymentStatuses {
    final statuses = <String>{'ALL'};
    for (final a in _attempts) {
      if (a.orderPaymentStatus.isNotEmpty) {
        statuses.add(a.orderPaymentStatus.toUpperCase());
      }
    }
    return statuses.toList();
  }

  List<String> get _availablePlans {
    final plans = <String>{'ALL'};
    for (final a in _attempts) {
      if (a.paymentPlan.isNotEmpty) {
        plans.add(a.paymentPlan.toUpperCase());
      }
    }
    return plans.toList();
  }

  List<PaymentAttempt> get _filteredAttempts {
    return _attempts.where((attempt) {
      final statusMatch = _selectedPaymentStatus == 'ALL' ||
          attempt.paymentStatus.toUpperCase() == _selectedPaymentStatus;
      final orderStatusMatch = _selectedOrderPaymentStatus == 'ALL' ||
          attempt.orderPaymentStatus.toUpperCase() ==
              _selectedOrderPaymentStatus;
      final planMatch = _selectedPlan == 'ALL' ||
          attempt.paymentPlan.toUpperCase() == _selectedPlan;

      if (!statusMatch || !orderStatusMatch || !planMatch) {
        return false;
      }

      if (_searchQuery.isEmpty) return true;

      final orderNum = _resolvedOrderLabel(attempt).toLowerCase();
      final customerName = _resolvedCustomerLabel(attempt).toLowerCase();
      return attempt.paymentReference.toLowerCase().contains(_searchQuery) ||
          attempt.paymentId.toLowerCase().contains(_searchQuery) ||
          attempt.orderId.toLowerCase().contains(_searchQuery) ||
          attempt.customerId.toLowerCase().contains(_searchQuery) ||
          attempt.gatewayOrderId.toLowerCase().contains(_searchQuery) ||
          (attempt.gatewayPaymentId?.toLowerCase().contains(_searchQuery) ??
              false) ||
          orderNum.contains(_searchQuery) ||
          customerName.contains(_searchQuery);
    }).toList();
  }

  Map<String, double> _computeOrderDeduplicatedTotals(
    List<PaymentAttempt> attempts,
  ) {
    final seenOrderIds = <String>{};
    double collected = 0.0;
    double balance = 0.0;
    double attempted = 0.0;

    for (final a in attempts) {
      attempted += a.amount;
      final key = a.orderId.isNotEmpty ? a.orderId : a.paymentId;
      if (seenOrderIds.add(key)) {
        collected += a.paidAmount;
        balance += a.balanceAmount;
      }
    }

    return {
      'attempted': attempted,
      'collected': collected,
      'balance': balance,
    };
  }

  Color _colorForStatus(String status) {
    switch (status.toUpperCase()) {
      case 'PAID':
      case 'SUCCESS':
      case 'COMPLETED':
        return Colors.green;
      case 'CREATED':
      case 'INITIATED':
        return Colors.blue;
      case 'PENDING':
      case 'PARTIAL':
        return Colors.orange;
      case 'FAILED':
      case 'CANCELLED':
      case 'REFUNDED':
        return Colors.red;
      default:
        return Colors.blueGrey;
    }
  }

  IconData _getPaymentIcon(String method) {
    final upper = method.toUpperCase();
    if (upper.contains('CARD')) return Icons.credit_card_rounded;
    if (upper.contains('UPI')) return Icons.account_balance_wallet_rounded;
    if (upper.contains('CASH') || upper.contains('COD')) {
      return Icons.payments_rounded;
    }
    if (upper.contains('ONLINE')) return Icons.public_rounded;
    return Icons.account_balance_rounded;
  }

  String _escapeCsv(String value) {
    if (value.contains(',') || value.contains('"') || value.contains('\n')) {
      return '"${value.replaceAll('"', '""')}"';
    }
    return value;
  }

  Future<void> _exportCsv(List<PaymentAttempt> rows) async {
    if (rows.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No transactions to export.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final buffer = StringBuffer();
    buffer.writeln(
      'paymentId,orderId,orderNumber,customerId,customerName,paymentReference,'
      'paymentMethod,paymentStatus,orderPaymentStatus,paymentType,paymentPlan,'
      'currency,amount,totalAmount,paidAmount,balanceAmount,requiredAdvance,'
      'gatewayOrderId,gatewayPaymentId',
    );

    for (final a in rows) {
      final values = [
        a.paymentId,
        a.orderId,
        _resolvedOrderLabel(a),
        a.customerId,
        _resolvedCustomerLabel(a),
        a.paymentReference,
        a.paymentMethod,
        a.paymentStatus,
        a.orderPaymentStatus,
        a.paymentType,
        a.paymentPlan,
        a.currency,
        a.amount.toStringAsFixed(2),
        a.totalAmount.toStringAsFixed(2),
        a.paidAmount.toStringAsFixed(2),
        a.balanceAmount.toStringAsFixed(2),
        a.requiredAdvance.toStringAsFixed(2),
        a.gatewayOrderId,
        a.gatewayPaymentId ?? '',
      ];
      buffer.writeln(values.map(_escapeCsv).join(','));
    }

    await Clipboard.setData(ClipboardData(text: buffer.toString()));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Copied ${rows.length} payment ${rows.length == 1 ? 'attempt' : 'attempts'} as CSV to clipboard.',
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _copyToClipboard(String label, String value) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showAttemptDetailsDialog(PaymentAttempt attempt) {
    final attemptColor = _colorForStatus(attempt.paymentStatus);
    final orderPayColor = _colorForStatus(attempt.orderPaymentStatus);

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 620, maxHeight: 720),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Payment Attempt Details',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              attempt.paymentReference,
                              style: const TextStyle(
                                color: _primaryColor,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const Divider(height: 24),
                  Flexible(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              _buildStatusPill(
                                'Attempt: ${attempt.paymentStatus}',
                                attemptColor,
                              ),
                              _buildStatusPill(
                                'Order Payment: ${attempt.orderPaymentStatus}',
                                orderPayColor,
                              ),
                              _buildStatusPill(
                                '${attempt.paymentMethod} • ${attempt.paymentPlan}',
                                Colors.blueGrey,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _buildDetailSectionTitle('FINANCIALS (${attempt.currency})'),
                          const SizedBox(height: 8),
                          _buildDetailRow(
                            'Attempt Amount',
                            _formatCurrency(
                              attempt.amount,
                              currency: attempt.currency,
                            ),
                            highlight: true,
                          ),
                          _buildDetailRow(
                            'Order Total Amount',
                            _formatCurrency(
                              attempt.totalAmount,
                              currency: attempt.currency,
                            ),
                          ),
                          _buildDetailRow(
                            'Paid Amount',
                            _formatCurrency(
                              attempt.paidAmount,
                              currency: attempt.currency,
                            ),
                          ),
                          _buildDetailRow(
                            'Balance Amount',
                            _formatCurrency(
                              attempt.balanceAmount,
                              currency: attempt.currency,
                            ),
                          ),
                          _buildDetailRow(
                            'Required Advance',
                            _formatCurrency(
                              attempt.requiredAdvance,
                              currency: attempt.currency,
                            ),
                          ),
                          _buildDetailRow('Payment Type', attempt.paymentType),
                          _buildDetailRow('Payment Plan', attempt.paymentPlan),
                          const Divider(height: 24),
                          _buildDetailSectionTitle('REFERENCES & IDS'),
                          const SizedBox(height: 8),
                          _buildCopyableIdRow('Payment ID', attempt.paymentId),
                          _buildCopyableIdRow(
                            'Payment Reference',
                            attempt.paymentReference,
                          ),
                          _buildCopyableIdRow(
                            'Order',
                            '${_resolvedOrderLabel(attempt)} (${attempt.orderId})',
                            copyValue: attempt.orderId,
                          ),
                          _buildCopyableIdRow(
                            'Customer',
                            '${_resolvedCustomerLabel(attempt)} (${attempt.customerId})',
                            copyValue: attempt.customerId,
                          ),
                          _buildCopyableIdRow(
                            'Gateway Order ID',
                            attempt.gatewayOrderId,
                          ),
                          _buildCopyableIdRow(
                            'Gateway Payment ID',
                            attempt.gatewayPaymentId ?? 'Not captured yet',
                            copyValue: attempt.gatewayPaymentId,
                          ),
                          if (attempt.createdAt != null)
                            _buildDetailRow('Created At', attempt.createdAt!),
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

  Widget _buildDetailSectionTitle(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.bold,
        color: Colors.grey[600],
        letterSpacing: 0.9,
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey[700], fontSize: 13)),
          Text(
            value,
            style: TextStyle(
              fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
              fontSize: highlight ? 15 : 13,
              color: highlight ? _primaryColor : const Color(0xFF1A1A1A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCopyableIdRow(
    String label,
    String displayValue, {
    String? copyValue,
  }) {
    final effectiveCopy = copyValue ?? displayValue;
    final canCopy = copyValue != null ? copyValue.isNotEmpty : displayValue.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: TextStyle(color: Colors.grey[700], fontSize: 13),
            ),
          ),
          Expanded(
            child: Text(
              displayValue,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ),
          if (canCopy)
            IconButton(
              icon: const Icon(Icons.copy_rounded, size: 16, color: Colors.grey),
              tooltip: 'Copy $label',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
              onPressed: () => _copyToClipboard(label, effectiveCopy),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredAttempts;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 760;
            const titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Transaction History',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Monitor payment attempts, gateway references, and order balances',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            );

            final actions = Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _isLoading ? null : _loadTransactions,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                  style: AppTheme.outlinedButtonStyle(),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      _showAdvancedFilters = !_showAdvancedFilters;
                    });
                  },
                  icon: Icon(
                    _showAdvancedFilters
                        ? Icons.filter_alt_off_rounded
                        : Icons.filter_list_rounded,
                    size: 16,
                  ),
                  label: const Text('Filters'),
                  style: AppTheme.outlinedButtonStyle().copyWith(
                    backgroundColor: WidgetStatePropertyAll(
                      _showAdvancedFilters
                          ? AppTheme.primary.withValues(alpha: 0.06)
                          : AppTheme.surface,
                    ),
                  ),
                ),
                SizedBox(
                  width: isMobile ? double.infinity : null,
                  child: ElevatedButton.icon(
                    onPressed: _isLoading ? null : () => _exportCsv(filtered),
                    icon: const Icon(Icons.download_rounded, size: 16),
                    label: const Text('Export CSV'),
                    style: AppTheme.primaryButtonStyle(),
                  ),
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
        ),
        const SizedBox(height: AppTheme.sectionGap),

        if (!_isLoading && _errorMessage == null) ...[
          _buildSummaryCards(),
          const SizedBox(height: AppTheme.sectionGap),
        ],

        // Search & Filter Bar
        _buildFilterControls(context),
        const SizedBox(height: AppTheme.sectionGap),

        // Transactions Table / States
        Container(
          decoration: AppTheme.cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(50.0),
                    child: CircularProgressIndicator(color: _primaryColor),
                  ),
                )
              else if (_errorMessage != null && _attempts.isEmpty)
                _buildErrorState()
              else if (filtered.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(50.0),
                    child: Text(
                      _attempts.isEmpty
                          ? 'No transactions recorded.'
                          : 'No payment attempts match the current filters.',
                      style: const TextStyle(color: AppTheme.textSecondary),
                    ),
                  ),
                )
              else
                LayoutBuilder(
                  builder: (context, constraints) {
                    return SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minWidth: constraints.maxWidth,
                        ),
                        child: DataTable(
                          headingRowHeight: 46,
                          dataRowMinHeight: 60,
                          dataRowMaxHeight: 70,
                          horizontalMargin: 16,
                          columnSpacing: 24,
                          headingRowColor: WidgetStateProperty.all(
                            AppTheme.subtleSurface,
                          ),
                          columns: const [
                            DataColumn(
                              label: Text(
                                'PAYMENT REF & GATEWAY',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ORDER & CUSTOMER',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'METHOD & PLAN',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ATTEMPT STATUS',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ORDER PAYMENT',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'AMOUNT & BALANCE',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                            DataColumn(
                              label: Text(
                                'ACTION',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                            ),
                          ],
                          rows: filtered.map(_buildTxnRow).toList(),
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

  Widget _buildSummaryCards() {
    final totals = _computeOrderDeduplicatedTotals(_attempts);
    final paidCount = _attempts
        .where((a) => a.paymentStatus.toUpperCase() == 'PAID')
        .length;
    final createdCount = _attempts
        .where((a) => a.paymentStatus.toUpperCase() == 'CREATED')
        .length;

    final cards = [
      {
        'title': 'Total Attempts',
        'value': '${_attempts.length}',
        'badge': '$paidCount Paid • $createdCount Created',
        'suffix': ' attempts',
        'icon': Icons.receipt_long_rounded,
        'color': AppTheme.info,
      },
      {
        'title': 'Attempted Volume',
        'value': _formatCurrency(totals['attempted'] ?? 0.0),
        'badge': '${_attempts.length} records',
        'suffix': ' total volume',
        'icon': Icons.swap_horiz_rounded,
        'color': AppTheme.textPrimary,
      },
      {
        'title': 'Collected Revenue',
        'value': _formatCurrency(totals['collected'] ?? 0.0),
        'badge': '$paidCount Settled',
        'suffix': ' payments',
        'icon': Icons.check_circle_outline_rounded,
        'color': AppTheme.success,
      },
      {
        'title': 'Pending Balance',
        'value': _formatCurrency(totals['balance'] ?? 0.0),
        'badge': 'Outstanding',
        'suffix': ' across orders',
        'icon': Icons.pending_actions_rounded,
        'color': AppTheme.warning,
      },
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 1200
            ? 4
            : (constraints.maxWidth > 540 ? 2 : 1);
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: AppTheme.sectionGap,
            mainAxisSpacing: AppTheme.sectionGap,
            mainAxisExtent: 122,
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

  Widget _buildFilterControls(BuildContext context) {
    final statuses = _availablePaymentStatuses;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : 340,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search ref, gateway ID, order or customer...',
                  hintStyle: const TextStyle(fontSize: 13, color: Colors.grey),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Colors.grey,
                    size: 20,
                  ),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear_rounded, size: 18),
                          onPressed: () => _searchController.clear(),
                        )
                      : null,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 11),
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: statuses.map((status) {
                final isSelected = _selectedPaymentStatus == status;
                return ChoiceChip(
                  label: Text(status == 'ALL' ? 'All' : status),
                  selected: isSelected,
                  selectedColor: AppTheme.primary,
                  checkmarkColor: Colors.white,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : AppTheme.textPrimary,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                    fontSize: 12,
                  ),
                  onSelected: (_) {
                    setState(() => _selectedPaymentStatus = status);
                  },
                );
              }).toList(),
            ),
          ],
        ),
        if (_showAdvancedFilters) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Wrap(
              spacing: 16,
              runSpacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                _buildDropdownFilter(
                  label: 'Order Payment Status',
                  value: _selectedOrderPaymentStatus,
                  items: _availableOrderPaymentStatuses,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedOrderPaymentStatus = val);
                    }
                  },
                ),
                _buildDropdownFilter(
                  label: 'Payment Plan',
                  value: _selectedPlan,
                  items: _availablePlans,
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedPlan = val);
                    }
                  },
                ),
                TextButton.icon(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      _selectedPaymentStatus = 'ALL';
                      _selectedOrderPaymentStatus = 'ALL';
                      _selectedPlan = 'ALL';
                    });
                  },
                  icon: const Icon(Icons.restart_alt_rounded, size: 18),
                  label: const Text('Reset Filters'),
                  style: TextButton.styleFrom(foregroundColor: _primaryColor),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownFilter({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final safeValue = items.contains(value) ? value : 'ALL';
    return SizedBox(
      width: 210,
      child: DropdownButtonFormField<String>(
        initialValue: safeValue,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontSize: 12),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 8,
          ),
          isDense: true,
        ),
        items: items
            .map(
              (item) => DropdownMenuItem<String>(
                value: item,
                child: Text(
                  item == 'ALL' ? 'All' : item,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            )
            .toList(),
        onChanged: onChanged,
      ),
    );
  }

  Widget _buildErrorState() {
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
            'Unable to load payment attempts',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          if (_errorMessage != null) ...[
            const SizedBox(height: 6),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey[600], fontSize: 13),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: _loadTransactions,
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

  Widget _buildStatusPill(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  DataRow _buildTxnRow(PaymentAttempt attempt) {
    final attemptColor = _colorForStatus(attempt.paymentStatus);
    final orderPayColor = _colorForStatus(attempt.orderPaymentStatus);

    final gatewayLine = attempt.gatewayPaymentId != null
        ? 'Pay: ${attempt.gatewayPaymentId}'
        : (attempt.gatewayOrderId.isNotEmpty
            ? 'GW: ${attempt.gatewayOrderId}'
            : 'No Gateway ID');

    return DataRow(
      cells: [
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                attempt.paymentReference.isNotEmpty
                    ? attempt.paymentReference
                    : _shortUuid(attempt.paymentId),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: _primaryColor,
                ),
              ),
              Text(
                gatewayLine,
                style: TextStyle(color: Colors.blue[700], fontSize: 11),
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
                _resolvedOrderLabel(attempt),
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              Text(
                _resolvedCustomerLabel(attempt),
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
            ],
          ),
        ),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _getPaymentIcon(attempt.paymentMethod),
                    size: 15,
                    color: Colors.grey[700],
                  ),
                  const SizedBox(width: 6),
                  Text(
                    attempt.paymentMethod,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              Text(
                '${attempt.paymentType} • ${attempt.paymentPlan}',
                style: TextStyle(color: Colors.grey[600], fontSize: 11),
              ),
            ],
          ),
        ),
        DataCell(_buildStatusPill(attempt.paymentStatus, attemptColor)),
        DataCell(_buildStatusPill(attempt.orderPaymentStatus, orderPayColor)),
        DataCell(
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _formatCurrency(attempt.amount, currency: attempt.currency),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF333333),
                ),
              ),
              Text(
                attempt.balanceAmount > 0
                    ? 'Bal: ${_formatCurrency(attempt.balanceAmount, currency: attempt.currency)}'
                    : 'Paid: ${_formatCurrency(attempt.paidAmount, currency: attempt.currency)}',
                style: TextStyle(
                  fontSize: 11,
                  color: attempt.balanceAmount > 0
                      ? Colors.orange[700]
                      : Colors.green[700],
                ),
              ),
            ],
          ),
        ),
        DataCell(
          IconButton(
            icon: const Icon(
              Icons.visibility_outlined,
              size: 20,
              color: Colors.grey,
            ),
            onPressed: () => _showAttemptDetailsDialog(attempt),
            tooltip: 'View Details',
          ),
        ),
      ],
    );
  }
}
