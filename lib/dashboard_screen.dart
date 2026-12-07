import 'package:flutter/material.dart';
import 'package:ruscfit_super_admin/services/storage_service.dart';
import 'package:ruscfit_super_admin/theme/app_theme.dart';

import 'login_screen.dart';
import 'screens/banners_screen.dart';
import 'screens/categories_screen.dart';
import 'screens/customers_screen.dart';
import 'screens/dashboard_overview_screen.dart';
import 'screens/delivery_partners_screen.dart';
import 'screens/locations_screen.dart';
import 'screens/measurements_screen.dart';
import 'screens/orders_screen.dart';
import 'screens/products_screen.dart';
import 'screens/sizes_screen.dart';
import 'screens/sub_categories_screen.dart';
import 'screens/tailors_screen.dart';
import 'screens/transactions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  String _selectedMenu = 'Dashboard';
  late AnimationController _contentAnimationController;

  static const List<Map<String, dynamic>> _primaryMenuItems = [
    {'title': 'Dashboard', 'icon': Icons.dashboard_rounded},
    {'title': 'Orders', 'icon': Icons.shopping_bag_rounded},
    {'title': 'Tailors', 'icon': Icons.content_cut_rounded},
    {'title': 'Delivery Partners', 'icon': Icons.local_shipping_rounded},
    {'title': 'Customers', 'icon': Icons.group_rounded},
    {'title': 'Transactions', 'icon': Icons.account_balance_wallet_rounded},
  ];

  static const List<Map<String, dynamic>> _catalogMenuItems = [
    {'title': 'Categories', 'icon': Icons.category_rounded},
    {'title': 'Sub Categories', 'icon': Icons.subdirectory_arrow_right_rounded},
    {'title': 'Products', 'icon': Icons.inventory_2_rounded},
    {'title': 'Measurements', 'icon': Icons.straighten_rounded},
    {'title': 'Sizes', 'icon': Icons.format_size_rounded},
    {'title': 'Locations', 'icon': Icons.location_on_rounded},
    {'title': 'Banners', 'icon': Icons.image_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _contentAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _contentAnimationController.forward();
  }

  @override
  void dispose() {
    _contentAnimationController.dispose();
    super.dispose();
  }

  void _onMenuSelected(String title) {
    if (_selectedMenu == title) return;
    setState(() {
      _selectedMenu = title;
    });
    _contentAnimationController.reset();
    _contentAnimationController.forward();
  }

  Widget _buildSidebar({required bool isDrawer}) {
    return Container(
      width: 236,
      margin: isDrawer
          ? EdgeInsets.zero
          : const EdgeInsets.fromLTRB(14, 14, 0, 14),
      decoration: isDrawer
          ? const BoxDecoration(color: AppTheme.surface)
          : AppTheme.cardDecoration(),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                Hero(
                  tag: 'logo',
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.asset(
                      'assets/images/logo.png',
                      height: 30,
                      width: 30,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) =>
                          AppTheme.darkIconBox(
                            Icons.admin_panel_settings,
                            size: 30,
                            iconSize: 16,
                          ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Ruscfit Admin',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.divider, height: 1),
          const SizedBox(height: 8),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              children: [
                ..._primaryMenuItems.map(
                  (item) => _buildSidebarItem(item, isDrawer: isDrawer),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(12, 14, 12, 6),
                  child: Text(
                    'CATALOG & SETUP',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textSecondary,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                ..._catalogMenuItems.map(
                  (item) => _buildSidebarItem(item, isDrawer: isDrawer),
                ),
              ],
            ),
          ),
          const Divider(color: AppTheme.divider, height: 1),
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppTheme.controlRadius),
              child: InkWell(
                borderRadius: BorderRadius.circular(AppTheme.controlRadius),
                onTap: () async {
                  await StorageService().clearAll();
                  if (mounted) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => const LoginScreen(),
                      ),
                    );
                  }
                },
                child: const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        color: AppTheme.danger,
                        size: 18,
                      ),
                      SizedBox(width: 10),
                      Text(
                        'Logout',
                        style: TextStyle(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w500,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(
    Map<String, dynamic> item, {
    required bool isDrawer,
  }) {
    final title = item['title'] as String;
    final icon = item['icon'] as IconData;
    final isSelected = _selectedMenu == title;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        gradient: isSelected
            ? const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.primaryGradientStart,
                  AppTheme.primaryGradientEnd,
                ],
              )
            : null,
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: AppTheme.primary.withValues(alpha: 0.16),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppTheme.controlRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppTheme.controlRadius),
          onTap: () {
            _onMenuSelected(title);
            if (isDrawer && MediaQuery.of(context).size.width < 1100) {
              Navigator.pop(context);
            }
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(
              children: [
                Icon(
                  icon,
                  color: isSelected ? Colors.white : AppTheme.textSecondary,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected ? Colors.white : const Color(0xFF404040),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBreadcrumbBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pagePaddingDesktop,
        16,
        AppTheme.pagePaddingDesktop,
        0,
      ),
      child: Row(
        children: [
          const Text(
            'Pages',
            style: TextStyle(
              fontSize: 12,
              color: AppTheme.textSecondary,
              fontWeight: FontWeight.w400,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              '/',
              style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
            ),
          ),
          Text(
            _selectedMenu,
            style: const TextStyle(
              fontSize: 12,
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 1100;

    return Scaffold(
      backgroundColor: AppTheme.scaffoldBg,
      appBar: isMobile
          ? AppBar(
              title: Row(
                children: [
                  const Text(
                    'Pages / ',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  Text(
                    _selectedMenu,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              bottom: const PreferredSize(
                preferredSize: Size.fromHeight(1),
                child: Divider(height: 1, color: AppTheme.border),
              ),
            )
          : null,
      drawer: isMobile ? Drawer(child: _buildSidebar(isDrawer: true)) : null,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isMobile) _buildSidebar(isDrawer: false),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (!isMobile) _buildBreadcrumbBar(),
                Expanded(
                  child: FadeTransition(
                    opacity: _contentAnimationController,
                    child: SlideTransition(
                      position:
                          Tween<Offset>(
                            begin: const Offset(0, 0.015),
                            end: Offset.zero,
                          ).animate(
                            CurvedAnimation(
                              parent: _contentAnimationController,
                              curve: Curves.easeOut,
                            ),
                          ),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.all(
                          isMobile
                              ? AppTheme.pagePaddingMobile
                              : AppTheme.pagePaddingDesktop,
                        ),
                        child: _buildCurrentScreen(),
                      ),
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

  Widget _buildCurrentScreen() {
    switch (_selectedMenu) {
      case 'Dashboard':
        return DashboardOverviewScreen(onMenuSelected: _onMenuSelected);
      case 'Orders':
        return const OrdersScreen();
      case 'Tailors':
        return const TailorsScreen();
      case 'Delivery Partners':
        return const DeliveryPartnersScreen();
      case 'Customers':
        return const CustomersScreen();
      case 'Transactions':
        return const TransactionsScreen();
      case 'Categories':
        return const CategoriesScreen();
      case 'Sub Categories':
        return const SubCategoriesScreen();
      case 'Products':
        return const ProductsScreen();
      case 'Measurements':
        return const MeasurementsScreen();
      case 'Sizes':
        return const SizesScreen();
      case 'Locations':
        return const LocationsScreen();
      case 'Banners':
        return const BannersScreen();
      default:
        return DashboardOverviewScreen(onMenuSelected: _onMenuSelected);
    }
  }
}
