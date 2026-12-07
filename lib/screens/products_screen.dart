import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../models/sub_category_model.dart';
import '../models/size_model.dart';
import '../models/measurement_model.dart';
import '../models/product_model.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';

typedef CreateProductHandler = Future<Product> Function({
  required String categoryId,
  required String subCategoryId,
  required String productName,
  required String description,
  required double productPrice,
  required double stitchingPrice,
  required String fabricDetails,
  required int estimatedDeliveryDays,
  required String productSizesJson,
  required String productMeasurementsJson,
  required String productType,
  required List<int> productImageBytes,
  required String productImageFileName,
  required List<List<int>> galleryImagesBytes,
  required List<String> galleryImagesFileNames,
  bool? isFeatured,
  bool? isBanner,
  int? featuredDisplayOrder,
  int? bannerDisplayOrder,
  String? bannerImageUrl,
  String? bannerTitle,
  String? bannerSubtitle,
});

typedef UpdateProductHandler = Future<Product> Function({
  required String productId,
  required String categoryId,
  required String subCategoryId,
  required String productName,
  required String description,
  required double productPrice,
  required double stitchingPrice,
  required String fabricDetails,
  required int estimatedDeliveryDays,
  required String productSizesJson,
  required String productMeasurementsJson,
  required String productType,
  List<int>? productImageBytes,
  String? productImageFileName,
  List<List<int>>? galleryImagesBytes,
  List<String>? galleryImagesFileNames,
  bool? isActive,
  bool? isFeatured,
  bool? isBanner,
  int? featuredDisplayOrder,
  int? bannerDisplayOrder,
  String? bannerImageUrl,
  String? bannerTitle,
  String? bannerSubtitle,
});

typedef PickProductBannerImageHandler = Future<({Uint8List bytes, String fileName})?> Function();

typedef UploadProductBannerImageHandler = Future<Product?> Function({
  required String productId,
  required List<int> bannerImageBytes,
  required String bannerImageFileName,
  int? bannerDisplayOrder,
  String? bannerTitle,
  String? bannerSubtitle,
});

class ProductsScreen extends StatefulWidget {
  final Future<List<Product>> Function()? loadProducts;
  final Future<List<Category>> Function()? loadCategories;
  final Future<List<SubCategory>> Function()? loadSubCategories;
  final Future<List<SizeData>> Function()? loadSizes;
  final Future<List<Measurement>> Function()? loadMeasurements;
  final CreateProductHandler? onCreateProduct;
  final UpdateProductHandler? onUpdateProduct;
  final UploadProductBannerImageHandler? onUploadBannerImage;
  final PickProductBannerImageHandler? pickBannerImage;

  const ProductsScreen({
    super.key,
    this.loadProducts,
    this.loadCategories,
    this.loadSubCategories,
    this.loadSizes,
    this.loadMeasurements,
    this.onCreateProduct,
    this.onUpdateProduct,
    this.onUploadBannerImage,
    this.pickBannerImage,
  });

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  static const Color _primaryColor = AppTheme.primary;

  List<Product> _products = [];
  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  List<SizeData> _availableSizes = [];
  List<Measurement> _availableMeasurements = [];
  bool _isLoading = true;
  String? _errorMessage;

  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  String _selectedTypeFilter = 'ALL'; // ALL, READY_MADE, STITCHING_SERVICE
  String _selectedTagFilter = 'ALL'; // ALL, FEATURED, BANNER, AVAILABLE, UNAVAILABLE

  @override
  void initState() {
    super.initState();
    _loadData();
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

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final admin = AdminService();
      final productsFuture = (widget.loadProducts ?? admin.getProducts)();
      final categoriesFuture =
          (widget.loadCategories ?? admin.getCategories)().catchError(
            (_) => <Category>[],
          );
      final subCategoriesFuture =
          (widget.loadSubCategories ?? admin.getSubCategories)().catchError(
            (_) => <SubCategory>[],
          );
      final sizesFuture =
          (widget.loadSizes ?? admin.getSizes)().catchError((_) => <SizeData>[]);
      final measurementsFuture =
          (widget.loadMeasurements ?? admin.getMeasurements)().catchError(
            (_) => <Measurement>[],
          );

      final results = await Future.wait<dynamic>([
        productsFuture,
        categoriesFuture,
        subCategoriesFuture,
        sizesFuture,
        measurementsFuture,
      ]);

      if (!mounted) return;
      setState(() {
        _products = results[0] as List<Product>;
        _categories = results[1] as List<Category>;
        _subCategories = results[2] as List<SubCategory>;
        _availableSizes = results[3] as List<SizeData>;
        _availableMeasurements = results[4] as List<Measurement>;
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
          content: Text('Failed to load catalog data: $message'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _toggleProductEnabled(Product product, bool value) async {
    try {
      final sizesJson = jsonEncode(
        product.productSize.map((s) => {'sizeId': s.sizeId}).toList(),
      );
      final measurementsJson = jsonEncode(
        product.productMeasurements
            .map((m) => {'measurementId': m.measurementId})
            .toList(),
      );

      await AdminService().updateProduct(
        productId: product.id,
        categoryId: product.categoryId,
        subCategoryId: product.subCategoryId,
        productName: product.productName,
        description: product.description,
        productPrice: double.tryParse(product.productPrice) ?? 0.0,
        stitchingPrice: double.tryParse(product.stitchingPrice) ?? 899.0,
        fabricDetails: product.fabricDetails,
        estimatedDeliveryDays: product.estimatedDeliveryDays,
        productSizesJson: sizesJson,
        productMeasurementsJson: measurementsJson,
        productType: product.productType,
        isActive: value,
      );
      _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to update product status: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  List<Product> get _filteredProducts {
    return _products.where((product) {
      final matchesType = _selectedTypeFilter == 'ALL' ||
          product.productType.toUpperCase() == _selectedTypeFilter;
      if (!matchesType) return false;

      final matchesTag = switch (_selectedTagFilter) {
        'FEATURED' => product.isFeatured,
        'BANNER' => product.isBanner,
        'AVAILABLE' => product.availability,
        'UNAVAILABLE' => !product.availability,
        _ => true,
      };
      if (!matchesTag) return false;

      if (_searchQuery.isEmpty) return true;

      return product.productName.toLowerCase().contains(_searchQuery) ||
          product.productCode.toLowerCase().contains(_searchQuery) ||
          product.categoryName.toLowerCase().contains(_searchQuery) ||
          product.subCategoryName.toLowerCase().contains(_searchQuery) ||
          product.fabricDetails.toLowerCase().contains(_searchQuery);
    }).toList();
  }

  String _formatPrice(String rawPrice) {
    final value = double.tryParse(rawPrice) ?? 0.0;
    return value.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts = _filteredProducts;
    final featuredCount = _products.where((p) => p.isFeatured).length;
    final bannerCount = _products.where((p) => p.isBanner).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 720;
            final titleBlock = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Product Catalog',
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
                      ? 'Loading catalog...'
                      : 'Showing ${filteredProducts.length} of ${_products.length} products • $featuredCount Featured • $bannerCount Banners',
                  style: const TextStyle(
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
                  onPressed: _isLoading ? null : _loadData,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                  style: AppTheme.outlinedButtonStyle(),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showProductDialog(),
                  icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                  label: const Text('Add New Product'),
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
                Expanded(child: titleBlock),
                const SizedBox(width: 16),
                actions,
              ],
            );
          },
        ),
        const SizedBox(height: AppTheme.sectionGap),

        // Search and Filter Controls
        _buildFilterBar(context),
        const SizedBox(height: AppTheme.sectionGap),

        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(50.0),
              child: CircularProgressIndicator(color: _primaryColor),
            ),
          )
        else if (_errorMessage != null && _products.isEmpty)
          _buildErrorCard()
        else if (filteredProducts.isEmpty)
          Center(
            child: Padding(
              padding: const EdgeInsets.all(50.0),
              child: Text(
                _products.isEmpty
                    ? 'No products registered in catalog.'
                    : 'No products match the selected filters.',
                style: TextStyle(color: Colors.grey[600]),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final isMobile = constraints.maxWidth < 600;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 470,
                  mainAxisExtent: isMobile ? 375 : 390,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  return _buildProductCard(filteredProducts[index]);
                },
              );
            },
          ),
      ],
    );
  }

  Widget _buildFilterBar(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 14,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Container(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : 320,
              height: 44,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey[200]!),
              ),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: 'Search name, code, fabric, category...',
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
              children: [
                _buildFilterChip(
                  label: 'All Types',
                  selected: _selectedTypeFilter == 'ALL',
                  onTap: () => setState(() => _selectedTypeFilter = 'ALL'),
                ),
                _buildFilterChip(
                  label: 'Ready-Made',
                  selected: _selectedTypeFilter == 'READY_MADE',
                  onTap: () =>
                      setState(() => _selectedTypeFilter = 'READY_MADE'),
                ),
                _buildFilterChip(
                  label: 'Stitching Service',
                  selected: _selectedTypeFilter == 'STITCHING_SERVICE',
                  onTap: () =>
                      setState(() => _selectedTypeFilter = 'STITCHING_SERVICE'),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildFilterChip(
              label: 'All Tags',
              selected: _selectedTagFilter == 'ALL',
              onTap: () => setState(() => _selectedTagFilter = 'ALL'),
            ),
            _buildFilterChip(
              label: 'Featured',
              selected: _selectedTagFilter == 'FEATURED',
              onTap: () => setState(() => _selectedTagFilter = 'FEATURED'),
            ),
            _buildFilterChip(
              label: 'Banner',
              selected: _selectedTagFilter == 'BANNER',
              onTap: () => setState(() => _selectedTagFilter = 'BANNER'),
            ),
            _buildFilterChip(
              label: 'Available',
              selected: _selectedTagFilter == 'AVAILABLE',
              onTap: () => setState(() => _selectedTagFilter = 'AVAILABLE'),
            ),
            _buildFilterChip(
              label: 'Unavailable',
              selected: _selectedTagFilter == 'UNAVAILABLE',
              onTap: () => setState(() => _selectedTagFilter = 'UNAVAILABLE'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      selectedColor: AppTheme.primary,
      checkmarkColor: Colors.white,
      labelStyle: TextStyle(
        color: selected ? Colors.white : AppTheme.textPrimary,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        fontSize: 12,
      ),
      onSelected: (_) => onTap(),
    );
  }

  Widget _buildErrorCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(36),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 44,
            color: Colors.redAccent,
          ),
          const SizedBox(height: 12),
          const Text(
            'Unable to load products',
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
            onPressed: _loadData,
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

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 9,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProductCard(Product product) {
    final isEnabled = product.isActive;
    final isMobile = MediaQuery.of(context).size.width < 600;
    final typeLabel = product.isReadyMade ? 'READY MADE' : 'STITCHING';
    final typeColor = product.isReadyMade ? Colors.teal : Colors.deepPurple;

    return Material(
      color: isEnabled ? AppTheme.surface : AppTheme.subtleSurface,
      borderRadius: BorderRadius.circular(AppTheme.cardRadius),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        onTap: () => _showProductDetailsDialog(product),
        child: Container(
          padding: EdgeInsets.all(isMobile ? 12 : AppTheme.cardPadding),
          decoration: AppTheme.cardDecoration(
            backgroundColor: Colors.transparent,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: isMobile ? 96 : 114,
                        height: double.infinity,
                        color: Colors.grey[100],
                        child: product.productImage.isNotEmpty
                            ? AppNetworkImage(
                                imageUrl: product.productImage,
                                fit: BoxFit.cover,
                              )
                            : const Center(
                                child: Icon(
                                  Icons.image_outlined,
                                  color: Colors.grey,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Wrap(
                                  spacing: 5,
                                  runSpacing: 4,
                                  children: [
                                    if (product.categoryName.isNotEmpty)
                                      _buildBadge(
                                        product.categoryName.toUpperCase(),
                                        _primaryColor,
                                      ),
                                    _buildBadge(typeLabel, typeColor),
                                    if (product.isFeatured)
                                      _buildBadge(
                                        'FEATURED #${product.featuredDisplayOrder}',
                                        Colors.amber[800]!,
                                      ),
                                    if (product.isBanner)
                                      _buildBadge(
                                        'BANNER #${product.bannerDisplayOrder}',
                                        Colors.indigo,
                                      ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                padding: EdgeInsets.zero,
                                onSelected: (val) {
                                  if (val == 'view') {
                                    _showProductDetailsDialog(product);
                                  } else if (val == 'edit') {
                                    _showProductDialog(product: product);
                                  } else if (val == 'delete') {
                                    _confirmDelete(product);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(
                                    value: 'view',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.visibility_outlined,
                                          size: 16,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'View Details',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'edit',
                                    child: Row(
                                      children: [
                                        Icon(Icons.edit_outlined, size: 16),
                                        SizedBox(width: 8),
                                        Text(
                                          'Edit',
                                          style: TextStyle(fontSize: 13),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuItem(
                                    value: 'delete',
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.delete_outline,
                                          size: 16,
                                          color: Colors.red,
                                        ),
                                        SizedBox(width: 8),
                                        Text(
                                          'Delete',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                                icon: const Icon(
                                  Icons.more_vert,
                                  color: Colors.grey,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.productName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            '${product.productCode} • ${product.subCategoryName}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                '₹${_formatPrice(product.displayPrice)}',
                                style: const TextStyle(
                                  color: _primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              _buildBadge(
                                product.isTaxInclusive
                                    ? 'Incl. Tax'
                                    : 'Excl. Tax',
                                product.isTaxInclusive
                                    ? Colors.green
                                    : Colors.blueGrey,
                              ),
                              if (product.advancePercentValue > 0)
                                _buildBadge(
                                  'Adv ${product.advancePercentValue.toStringAsFixed(0)}%',
                                  Colors.orange[800]!,
                                ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            product.isReadyMade
                                ? 'Product: ₹${_formatPrice(product.productPrice)} • Order #${product.displayOrder}'
                                : 'Stitching: ₹${_formatPrice(product.stitchingPrice)} • Order #${product.displayOrder}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 18),
              Wrap(
                spacing: 12,
                runSpacing: 4,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    'Fabric: ${product.fabricDetails}',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  Text(
                    'Est: ${product.estimatedDeliveryDays}d • ${product.productImageGallery.length} imgs • ${product.productMeasurements.length} meas',
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                ],
              ),
              if (product.productSize.isNotEmpty) ...[
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: product.productSize.map((size) {
                      return Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[300]!),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          size.sizeCode,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Wrap(
                    spacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        isEnabled ? 'ACTIVE' : 'DISABLED',
                        style: TextStyle(
                          color: isEnabled ? Colors.green : Colors.red,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      _buildBadge(
                        product.availability ? 'AVAILABLE' : 'UNAVAILABLE',
                        product.availability ? Colors.green : Colors.redAccent,
                      ),
                    ],
                  ),
                  Transform.scale(
                    scale: 0.72,
                    child: Switch(
                      value: isEnabled,
                      onChanged: (val) => _toggleProductEnabled(product, val),
                      activeThumbColor: _primaryColor,
                      activeTrackColor: _primaryColor.withValues(alpha: 0.35),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showProductDetailsDialog(Product product) {
    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780, maxHeight: 760),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.productName,
                              style: const TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${product.productCode} • ${product.categoryName} / ${product.subCategoryName}',
                              style: TextStyle(
                                color: Colors.grey[600],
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
                  Expanded(
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Images row
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey[100],
                                  child: product.productImage.isNotEmpty
                                      ? AppNetworkImage(
                                          imageUrl: product.productImage,
                                          fit: BoxFit.cover,
                                        )
                                      : const Icon(Icons.image_outlined),
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _buildBadge(
                                          product.productType,
                                          product.isReadyMade
                                              ? Colors.teal
                                              : Colors.deepPurple,
                                        ),
                                        _buildBadge(
                                          product.isActive
                                              ? 'ACTIVE'
                                              : 'DISABLED',
                                          product.isActive
                                              ? Colors.green
                                              : Colors.red,
                                        ),
                                        _buildBadge(
                                          product.availability
                                              ? 'AVAILABLE'
                                              : 'UNAVAILABLE',
                                          product.availability
                                              ? Colors.green
                                              : Colors.redAccent,
                                        ),
                                        if (product.isFeatured)
                                          _buildBadge(
                                            'FEATURED #${product.featuredDisplayOrder}',
                                            Colors.amber[800]!,
                                          ),
                                        if (product.isBanner)
                                          _buildBadge(
                                            'BANNER #${product.bannerDisplayOrder}',
                                            Colors.indigo,
                                          ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      product.description.isNotEmpty
                                          ? product.description
                                          : 'No description provided.',
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 13,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          if (product.productImageGallery.isNotEmpty) ...[
                            const SizedBox(height: 18),
                            Text(
                              'GALLERY (${product.productImageGallery.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            SizedBox(
                              height: 76,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: product.productImageGallery.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, index) {
                                  final item =
                                      product.productImageGallery[index];
                                  return ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      width: 76,
                                      height: 76,
                                      color: Colors.grey[100],
                                      child: AppNetworkImage(
                                        imageUrl: item.imageUrl,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                          if (product.isBanner) ...[
                            const SizedBox(height: 18),
                            Container(
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.indigo.withValues(alpha: 0.05),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.indigo.withValues(alpha: 0.2),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'BANNER CONFIGURATION (ORDER #${product.bannerDisplayOrder})',
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.indigo,
                                      letterSpacing: 0.8,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  if (product.bannerImageUrl != null) ...[
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: SizedBox(
                                        height: 120,
                                        width: double.infinity,
                                        child: AppNetworkImage(
                                          imageUrl: product.bannerImageUrl!,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                  ],
                                  if (product.bannerTitle != null)
                                    Text(
                                      product.bannerTitle!,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                  if (product.bannerSubtitle != null)
                                    Text(
                                      product.bannerSubtitle!,
                                      style: TextStyle(
                                        color: Colors.grey[700],
                                        fontSize: 12,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          const Divider(height: 28),
                          Text(
                            'PRICING & FULFILLMENT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[600],
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _buildDetailRow(
                            'Selling Price',
                            '₹${_formatPrice(product.displayPrice)}',
                            highlight: true,
                          ),
                          _buildDetailRow(
                            'Product Price',
                            '₹${_formatPrice(product.productPrice)}',
                          ),
                          _buildDetailRow(
                            'Stitching Price',
                            '₹${_formatPrice(product.stitchingPrice)}',
                          ),
                          _buildDetailRow(
                            'Advance Percentage',
                            '${product.advancePercentValue.toStringAsFixed(2)}%',
                          ),
                          _buildDetailRow(
                            'Tax Mode',
                            product.isTaxInclusive
                                ? 'Tax Inclusive'
                                : 'Tax Exclusive',
                          ),
                          _buildDetailRow(
                            'Fabric Details',
                            product.fabricDetails,
                          ),
                          _buildDetailRow(
                            'Estimated Delivery',
                            '${product.estimatedDeliveryDays} days',
                          ),
                          _buildDetailRow(
                            'Custom Measurement Required',
                            product.isCustomMeasurementRequired ? 'Yes' : 'No',
                          ),
                          _buildDetailRow(
                            'Display Order',
                            '#${product.displayOrder}',
                          ),
                          if (product.productSize.isNotEmpty) ...[
                            const Divider(height: 24),
                            Text(
                              'SIZES (${product.productSize.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: product.productSize.map((s) {
                                return Chip(
                                  label: Text('${s.sizeCode} (${s.sizeName})'),
                                  backgroundColor: Colors.grey[100],
                                  labelStyle: const TextStyle(fontSize: 12),
                                );
                              }).toList(),
                            ),
                          ],
                          if (product.productMeasurements.isNotEmpty) ...[
                            const Divider(height: 24),
                            Text(
                              'MEASUREMENTS (${product.productMeasurements.length})',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey[600],
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: product.productMeasurements.map((m) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[50],
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey[300]!,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        '${m.measurementName} (${m.measurementUnit})',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      _buildBadge(
                                        m.isRequired ? 'REQUIRED' : 'OPTIONAL',
                                        m.isRequired
                                            ? Colors.deepOrange
                                            : Colors.grey,
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const Divider(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Close'),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(context);
                          _showProductDialog(product: product);
                        },
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit Product'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _primaryColor,
                          foregroundColor: Colors.white,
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

  Widget _buildDetailRow(String label, String value, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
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

  void _showProductDialog({Product? product}) {
    final isEditing = product != null;
    final nameController = TextEditingController(
      text: isEditing ? product.productName : '',
    );
    final priceController = TextEditingController(
      text: isEditing ? product.productPrice : '0',
    );
    final stitchingPriceController = TextEditingController(
      text: isEditing ? product.stitchingPrice : '899',
    );
    final descController = TextEditingController(
      text: isEditing ? product.description : '',
    );
    final fabricController = TextEditingController(
      text: isEditing ? product.fabricDetails : '',
    );
    final estDeliveryDaysController = TextEditingController(
      text: isEditing ? product.estimatedDeliveryDays.toString() : '6',
    );
    final featuredDisplayOrderController = TextEditingController(
      text: isEditing ? product.featuredDisplayOrder.toString() : '0',
    );
    final bannerDisplayOrderController = TextEditingController(
      text: isEditing ? product.bannerDisplayOrder.toString() : '0',
    );
    final bannerImageUrlController = TextEditingController(
      text: isEditing ? (product.bannerImageUrl ?? '') : '',
    );
    final bannerTitleController = TextEditingController(
      text: isEditing ? (product.bannerTitle ?? '') : '',
    );
    final bannerSubtitleController = TextEditingController(
      text: isEditing ? (product.bannerSubtitle ?? '') : '',
    );

    bool isFeatured = isEditing ? product.isFeatured : false;
    bool isBanner = isEditing ? product.isBanner : false;

    String? selectedCategoryId = isEditing
        ? product.categoryId
        : (_categories.isNotEmpty ? _categories.first.id : null);

    String? selectedSubCategoryId = isEditing ? product.subCategoryId : null;

    String selectedProductType =
        isEditing ? product.productType : 'STITCHING_SERVICE';

    List<String> selectedSizeIds = isEditing
        ? product.productSize.map((s) => s.sizeId).toList()
        : [];

    List<String> selectedMeasurementIds = isEditing
        ? product.productMeasurements.map((m) => m.measurementId).toList()
        : [];

    Uint8List? mainImageBytes;
    String? mainImageFileName;
    List<Uint8List> galleryImages = [];
    List<String> galleryImageFileNames = [];
    Uint8List? bannerImageBytes;
    String? bannerImageFileName;

    final ImagePicker picker = ImagePicker();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => Container(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: CurvedAnimation(
            parent: anim1,
            curve: Curves.easeOutBack,
          ).value.clamp(0.8, 1.0),
          child: FadeTransition(
            opacity: anim1,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.zero,
              content: StatefulBuilder(
                builder: (context, setDialogState) {
                  final filteredSubCategories = _subCategories
                      .where((sc) => sc.categoryId == selectedCategoryId)
                      .toList();

                  if (selectedSubCategoryId != null &&
                      !filteredSubCategories
                          .any((sc) => sc.id == selectedSubCategoryId)) {
                    selectedSubCategoryId = null;
                  }
                  if (selectedSubCategoryId == null &&
                      filteredSubCategories.isNotEmpty) {
                    selectedSubCategoryId = filteredSubCategories.first.id;
                  }

                  return Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    constraints: const BoxConstraints(
                      maxWidth: 800,
                      maxHeight: 850,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: const BoxDecoration(
                            color: _primaryColor,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.inventory_2_rounded,
                                color: Colors.white,
                                size: 28,
                              ),
                              const SizedBox(width: 16),
                              Text(
                                isEditing
                                    ? 'Edit Catalog Product'
                                    : 'Add Catalog Product',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdownField<String>(
                                        label: 'Product Type',
                                        value: selectedProductType,
                                        items: const [
                                          DropdownMenuItem(
                                            value: 'STITCHING_SERVICE',
                                            child: Text('Stitching Service'),
                                          ),
                                          DropdownMenuItem(
                                            value: 'READY_MADE',
                                            child: Text('Ready-made Clothing'),
                                          ),
                                        ],
                                        onChanged: (val) {
                                          if (val != null) {
                                            setDialogState(() {
                                              selectedProductType = val;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDropdownField<String>(
                                        label: 'Category',
                                        value: selectedCategoryId,
                                        items: _categories.map((cat) {
                                          return DropdownMenuItem(
                                            value: cat.id,
                                            child: Text(cat.categoryName),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          if (val != null) {
                                            setDialogState(() {
                                              selectedCategoryId = val;
                                              selectedSubCategoryId = null;
                                            });
                                          }
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDropdownField<String>(
                                        label: 'Sub-Category',
                                        value: selectedSubCategoryId,
                                        items:
                                            filteredSubCategories.map((scat) {
                                          return DropdownMenuItem(
                                            value: scat.id,
                                            child: Text(scat.subCategoryName),
                                          );
                                        }).toList(),
                                        onChanged: (val) {
                                          setDialogState(() {
                                            selectedSubCategoryId = val;
                                          });
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.shopping_bag_outlined,
                                        'Product Name',
                                        'e.g. Men\'s Premium Shirt',
                                        nameController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.edit_note_outlined,
                                        'Fabric Details',
                                        'e.g. Cotton Blend',
                                        fabricController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.currency_rupee,
                                        'Product Price',
                                        '0.00',
                                        priceController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.cut_outlined,
                                        'Stitching Price',
                                        '899.00',
                                        stitchingPriceController,
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: _buildDialogField(
                                        Icons.local_shipping_outlined,
                                        'Est. Delivery Days',
                                        '6',
                                        estDeliveryDaysController,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                _buildDialogField(
                                  Icons.description_outlined,
                                  'Description',
                                  'Describe the product features...',
                                  descController,
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Available Sizes',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _availableSizes.map((sizeData) {
                                    final isSelected =
                                        selectedSizeIds.contains(sizeData.id);
                                    return FilterChip(
                                      label: Text(sizeData.sizeCode),
                                      selected: isSelected,
                                      onSelected: (val) {
                                        setDialogState(() {
                                          if (val) {
                                            selectedSizeIds.add(sizeData.id);
                                          } else {
                                            selectedSizeIds.remove(sizeData.id);
                                          }
                                        });
                                      },
                                      selectedColor:
                                          _primaryColor.withValues(alpha: 0.1),
                                      checkmarkColor: _primaryColor,
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Measurement Parameters Required',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _availableMeasurements.map((meas) {
                                    final isSelected = selectedMeasurementIds
                                        .contains(meas.id);
                                    return FilterChip(
                                      label: Text(meas.measurementName),
                                      selected: isSelected,
                                      onSelected: (val) {
                                        setDialogState(() {
                                          if (val) {
                                            selectedMeasurementIds
                                                .add(meas.id);
                                          } else {
                                            selectedMeasurementIds
                                                .remove(meas.id);
                                          }
                                        });
                                      },
                                      selectedColor:
                                          _primaryColor.withValues(alpha: 0.1),
                                      checkmarkColor: _primaryColor,
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 24),
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Product Main Image',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          if (mainImageBytes != null)
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: Image.memory(
                                                mainImageBytes!,
                                                height: 120,
                                                width: 120,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          else if (isEditing &&
                                              product.productImage.isNotEmpty)
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: AppNetworkImage(
                                                imageUrl: product.productImage,
                                                height: 120,
                                                width: 120,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          else
                                            Container(
                                              height: 120,
                                              width: 120,
                                              decoration: BoxDecoration(
                                                color: Colors.grey[200],
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: const Icon(
                                                Icons.image_outlined,
                                                size: 40,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          const SizedBox(height: 8),
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              final XFile? file =
                                                  await picker.pickImage(
                                                    source: ImageSource.gallery,
                                                  );
                                              if (file != null) {
                                                final bytes =
                                                    await file.readAsBytes();
                                                setDialogState(() {
                                                  mainImageBytes = bytes;
                                                  mainImageFileName = file.name;
                                                });
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.photo_library_outlined,
                                              size: 16,
                                            ),
                                            label: const Text(
                                              'Select Main Image',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _primaryColor,
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Product Gallery Images',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(height: 12),
                                          if (galleryImages.isNotEmpty)
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children:
                                                  galleryImages.map((bytes) {
                                                return ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(6),
                                                  child: Image.memory(
                                                    bytes,
                                                    height: 50,
                                                    width: 50,
                                                    fit: BoxFit.cover,
                                                  ),
                                                );
                                              }).toList(),
                                            )
                                          else
                                            Container(
                                              height: 50,
                                              alignment: Alignment.centerLeft,
                                              child: Text(
                                                'No gallery images selected.',
                                                style: TextStyle(
                                                  color: Colors.grey[500],
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                          const SizedBox(height: 8),
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              final List<XFile> files =
                                                  await picker.pickMultiImage();
                                              if (files.isNotEmpty) {
                                                final allBytes = <Uint8List>[];
                                                final allNames = <String>[];
                                                for (final file in files) {
                                                  allBytes.add(
                                                    await file.readAsBytes(),
                                                  );
                                                  allNames.add(file.name);
                                                }
                                                setDialogState(() {
                                                  galleryImages = allBytes;
                                                  galleryImageFileNames =
                                                      allNames;
                                                });
                                              }
                                            },
                                            icon: const Icon(
                                              Icons.collections_outlined,
                                              size: 16,
                                            ),
                                            label: const Text(
                                              'Select Gallery',
                                              style: TextStyle(fontSize: 11),
                                            ),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: _primaryColor,
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                _buildPromotionSettingsSection(
                                  isFeatured: isFeatured,
                                  onFeaturedChanged: (val) {
                                    setDialogState(() => isFeatured = val);
                                  },
                                  featuredDisplayOrderController:
                                      featuredDisplayOrderController,
                                  isBanner: isBanner,
                                  onBannerChanged: (val) {
                                    setDialogState(() => isBanner = val);
                                  },
                                  bannerDisplayOrderController:
                                      bannerDisplayOrderController,
                                  bannerTitleController: bannerTitleController,
                                  bannerSubtitleController:
                                      bannerSubtitleController,
                                  bannerImageUrlController:
                                      bannerImageUrlController,
                                  bannerImageBytes: bannerImageBytes,
                                  bannerImageFileName: bannerImageFileName,
                                  onPickBannerImage: () async {
                                    ({Uint8List bytes, String fileName})? picked;
                                    if (widget.pickBannerImage != null) {
                                      picked = await widget.pickBannerImage!();
                                    } else {
                                      final file = await picker.pickImage(
                                        source: ImageSource.gallery,
                                        imageQuality: 85,
                                      );
                                      if (file != null) {
                                        picked = (
                                          bytes: await file.readAsBytes(),
                                          fileName: file.name,
                                        );
                                      }
                                    }
                                    if (picked != null && context.mounted) {
                                      setDialogState(() {
                                        bannerImageBytes = picked!.bytes;
                                        bannerImageFileName = picked.fileName;
                                      });
                                    }
                                  },
                                  onClearBannerImage: () {
                                    setDialogState(() {
                                      bannerImageBytes = null;
                                      bannerImageFileName = null;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const Divider(height: 1),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: Text(
                                  'Cancel',
                                  style: TextStyle(color: Colors.grey[600]),
                                ),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () async {
                                  if (nameController.text.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please enter product name',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  if (selectedSubCategoryId == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please select sub-category',
                                        ),
                                      ),
                                    );
                                    return;
                                  }
                                  if (!isEditing && mainImageBytes == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Please select a main product image',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  final parsedFeaturedOrder = int.tryParse(
                                    featuredDisplayOrderController.text.trim(),
                                  );
                                  if (isFeatured &&
                                      (parsedFeaturedOrder == null ||
                                          parsedFeaturedOrder < 0)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Featured display order must be a non-negative number',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  final parsedBannerOrder = int.tryParse(
                                    bannerDisplayOrderController.text.trim(),
                                  );
                                  if (isBanner &&
                                      (parsedBannerOrder == null ||
                                          parsedBannerOrder < 0)) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(
                                          'Banner display order must be a non-negative number',
                                        ),
                                      ),
                                    );
                                    return;
                                  }

                                  final trimmedBannerUrl =
                                      bannerImageUrlController.text.trim();
                                  if (isBanner &&
                                      bannerImageBytes == null &&
                                      trimmedBannerUrl.isNotEmpty) {
                                    final parsedUri = Uri.tryParse(
                                      trimmedBannerUrl,
                                    );
                                    if (parsedUri == null ||
                                        !(parsedUri.isScheme('http') ||
                                            parsedUri.isScheme('https')) ||
                                        parsedUri.host.isEmpty) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Please enter a valid http/https Banner Image URL',
                                          ),
                                        ),
                                      );
                                      return;
                                    }
                                  }

                                  try {
                                    final sizesJson = jsonEncode(
                                      selectedSizeIds
                                          .map((id) => {'sizeId': id})
                                          .toList(),
                                    );
                                    final measurementsJson = jsonEncode(
                                      selectedMeasurementIds
                                          .map((id) => {'measurementId': id})
                                          .toList(),
                                    );

                                    final featuredOrderToSend = isFeatured
                                        ? (parsedFeaturedOrder ?? 0)
                                        : 0;
                                    final bannerOrderToSend = isBanner
                                        ? (parsedBannerOrder ?? 0)
                                        : 0;
                                    final bannerUrlToSend =
                                        isBanner && bannerImageBytes == null
                                            ? trimmedBannerUrl
                                            : null;
                                    final bannerTitleToSend = isBanner
                                        ? bannerTitleController.text.trim()
                                        : null;
                                    final bannerSubtitleToSend = isBanner
                                        ? bannerSubtitleController.text.trim()
                                        : null;

                                    late final Product savedProduct;
                                    if (isEditing) {
                                      final updateFn = widget.onUpdateProduct ??
                                          AdminService().updateProduct;
                                      savedProduct = await updateFn(
                                        productId: product.id,
                                        categoryId: selectedCategoryId!,
                                        subCategoryId: selectedSubCategoryId!,
                                        productName: nameController.text.trim(),
                                        description: descController.text.trim(),
                                        productPrice: double.tryParse(
                                              priceController.text,
                                            ) ??
                                            0.0,
                                        stitchingPrice: double.tryParse(
                                              stitchingPriceController.text,
                                            ) ??
                                            899.0,
                                        fabricDetails:
                                            fabricController.text.trim(),
                                        estimatedDeliveryDays: int.tryParse(
                                              estDeliveryDaysController.text,
                                            ) ??
                                            6,
                                        productSizesJson: sizesJson,
                                        productMeasurementsJson:
                                            measurementsJson,
                                        productType: selectedProductType,
                                        productImageBytes: mainImageBytes,
                                        productImageFileName: mainImageFileName,
                                        galleryImagesBytes:
                                            galleryImages.isNotEmpty
                                                ? galleryImages
                                                : null,
                                        galleryImagesFileNames:
                                            galleryImageFileNames.isNotEmpty
                                                ? galleryImageFileNames
                                                : null,
                                        isFeatured: isFeatured,
                                        isBanner: isBanner,
                                        featuredDisplayOrder:
                                            featuredOrderToSend,
                                        bannerDisplayOrder: bannerOrderToSend,
                                        bannerImageUrl: bannerUrlToSend,
                                        bannerTitle: bannerTitleToSend,
                                        bannerSubtitle: bannerSubtitleToSend,
                                      );
                                    } else {
                                      final createFn = widget.onCreateProduct ??
                                          AdminService().createProduct;
                                      savedProduct = await createFn(
                                        categoryId: selectedCategoryId!,
                                        subCategoryId: selectedSubCategoryId!,
                                        productName: nameController.text.trim(),
                                        description: descController.text.trim(),
                                        productPrice: double.tryParse(
                                              priceController.text,
                                            ) ??
                                            0.0,
                                        stitchingPrice: double.tryParse(
                                              stitchingPriceController.text,
                                            ) ??
                                            899.0,
                                        fabricDetails:
                                            fabricController.text.trim(),
                                        estimatedDeliveryDays: int.tryParse(
                                              estDeliveryDaysController.text,
                                            ) ??
                                            6,
                                        productSizesJson: sizesJson,
                                        productMeasurementsJson:
                                            measurementsJson,
                                        productType: selectedProductType,
                                        productImageBytes: mainImageBytes!,
                                        productImageFileName:
                                            mainImageFileName ?? 'image.png',
                                        galleryImagesBytes: galleryImages,
                                        galleryImagesFileNames:
                                            galleryImageFileNames,
                                        isFeatured: isFeatured,
                                        isBanner: isBanner,
                                        featuredDisplayOrder:
                                            featuredOrderToSend,
                                        bannerDisplayOrder: bannerOrderToSend,
                                        bannerImageUrl: bannerUrlToSend,
                                        bannerTitle: bannerTitleToSend,
                                        bannerSubtitle: bannerSubtitleToSend,
                                      );
                                    }

                                    if (isBanner && bannerImageBytes != null) {
                                      final uploadBannerFn =
                                          widget.onUploadBannerImage ??
                                              AdminService()
                                                  .updateProductBannerImage;
                                      await uploadBannerFn(
                                        productId: savedProduct.id,
                                        bannerImageBytes: bannerImageBytes!,
                                        bannerImageFileName:
                                            bannerImageFileName ?? 'banner.png',
                                        bannerDisplayOrder: bannerOrderToSend,
                                        bannerTitle: bannerTitleToSend,
                                        bannerSubtitle: bannerSubtitleToSend,
                                      );
                                    }
                                    _loadData();
                                    if (context.mounted) Navigator.pop(context);
                                  } catch (e) {
                                    if (!context.mounted) return;
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'Failed to save product: $e',
                                        ),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: _primaryColor,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  isEditing ? 'Save Changes' : 'Create Product',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPromotionSettingsSection({
    required bool isFeatured,
    required ValueChanged<bool> onFeaturedChanged,
    required TextEditingController featuredDisplayOrderController,
    required bool isBanner,
    required ValueChanged<bool> onBannerChanged,
    required TextEditingController bannerDisplayOrderController,
    required TextEditingController bannerTitleController,
    required TextEditingController bannerSubtitleController,
    required TextEditingController bannerImageUrlController,
    required Uint8List? bannerImageBytes,
    required String? bannerImageFileName,
    required VoidCallback onPickBannerImage,
    required VoidCallback onClearBannerImage,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Featured & Banner Settings',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF333333),
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Mark as Featured',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Text(
              'Highlight this product in featured sections',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            value: isFeatured,
            activeThumbColor: _primaryColor,
            activeTrackColor: _primaryColor.withValues(alpha: 0.35),
            onChanged: onFeaturedChanged,
          ),
          if (isFeatured) ...[
            const SizedBox(height: 8),
            _buildDialogField(
              Icons.format_list_numbered_rounded,
              'Featured Display Order',
              '0',
              featuredDisplayOrderController,
              keyboardType: TextInputType.number,
            ),
          ],
          const Divider(height: 20),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text(
              'Use as Banner',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
            ),
            subtitle: Text(
              'Show this product as a promotional home banner',
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
            value: isBanner,
            activeThumbColor: _primaryColor,
            activeTrackColor: _primaryColor.withValues(alpha: 0.35),
            onChanged: onBannerChanged,
          ),
          if (isBanner) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: _buildDialogField(
                    Icons.format_list_numbered_rounded,
                    'Banner Display Order',
                    '0',
                    bannerDisplayOrderController,
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 2,
                  child: _buildDialogField(
                    Icons.title_rounded,
                    'Banner Title',
                    'e.g. Seasonal collection',
                    bannerTitleController,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildDialogField(
              Icons.subtitles_outlined,
              'Banner Subtitle',
              'e.g. Explore the collection',
              bannerSubtitleController,
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                ElevatedButton.icon(
                  onPressed: onPickBannerImage,
                  icon: const Icon(Icons.upload_file_rounded, size: 16),
                  label: const Text(
                    'Upload Banner Image',
                    style: TextStyle(fontSize: 12),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                  ),
                ),
                if (bannerImageBytes != null) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      bannerImageFileName ?? 'Selected file',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Clear Banner Image',
                    icon: const Icon(Icons.close_rounded, size: 18),
                    onPressed: onClearBannerImage,
                  ),
                ],
              ],
            ),
            if (bannerImageBytes != null) ...[
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.memory(
                  bannerImageBytes,
                  height: 110,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ] else ...[
              const SizedBox(height: 12),
              _buildDialogField(
                Icons.link_rounded,
                'Banner Image URL',
                'https://...',
                bannerImageUrlController,
                keyboardType: TextInputType.url,
              ),
              ValueListenableBuilder<TextEditingValue>(
                valueListenable: bannerImageUrlController,
                builder: (context, value, _) {
                  final url = value.text.trim();
                  final uri = Uri.tryParse(url);
                  final isValidHttp = url.isNotEmpty &&
                      uri != null &&
                      (uri.isScheme('http') || uri.isScheme('https')) &&
                      uri.host.isNotEmpty;
                  if (!isValidHttp) return const SizedBox.shrink();
                  return Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: SizedBox(
                        height: 110,
                        width: double.infinity,
                        child: AppNetworkImage(imageUrl: url, fit: BoxFit.cover),
                      ),
                    ),
                  );
                },
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildDropdownField<T>({
    required String label,
    required T? value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<T>(
          initialValue: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          items: items,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildDialogField(
    IconData icon,
    String label,
    String hint,
    TextEditingController ctrl, {
    TextInputType? keyboardType,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Color(0xFF333333),
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: ctrl,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: _primaryColor.withValues(alpha: 0.5),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _primaryColor, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }

  void _confirmDelete(Product product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Product?'),
        content: Text(
          'Are you sure you want to delete "${product.productName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await AdminService().deleteProduct(product.id);
                _loadData();
                if (context.mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete product: $e'),
                      backgroundColor: Colors.redAccent,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
