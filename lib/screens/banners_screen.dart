import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/product_model.dart';
import '../services/admin_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_network_image.dart';

typedef PickBannerImageHandler = Future<({Uint8List bytes, String fileName})?> Function();

typedef UploadBannerImageHandler = Future<Product?> Function({
  required String productId,
  required List<int> bannerImageBytes,
  required String bannerImageFileName,
  int? bannerDisplayOrder,
  String? bannerTitle,
  String? bannerSubtitle,
});

typedef BannerUpdateProductHandler = Future<Product> Function({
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

class BannersScreen extends StatefulWidget {
  final Future<List<Product>> Function()? loadBannerProducts;
  final Future<List<Product>> Function()? loadAllProducts;
  final BannerUpdateProductHandler? onUpdateProduct;
  final UploadBannerImageHandler? onUploadBannerImage;
  final PickBannerImageHandler? pickBannerImage;

  const BannersScreen({
    super.key,
    this.loadBannerProducts,
    this.loadAllProducts,
    this.onUpdateProduct,
    this.onUploadBannerImage,
    this.pickBannerImage,
  });

  @override
  State<BannersScreen> createState() => _BannersScreenState();
}

class _BannersScreenState extends State<BannersScreen> {
  static const Color _primaryColor = AppTheme.primary;

  List<Product> _bannerProducts = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    try {
      final loader =
          widget.loadBannerProducts ?? AdminService().getBannerProducts;
      final data = List<Product>.from(await loader());
      data.sort((a, b) {
        final orderCmp = a.bannerDisplayOrder.compareTo(b.bannerDisplayOrder);
        if (orderCmp != 0) return orderCmp;
        return a.productName.compareTo(b.productName);
      });

      if (!mounted) return;
      setState(() {
        _bannerProducts = data;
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
          content: Text('Failed to load banners: $message'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  String _formatPrice(String rawPrice) {
    final value = double.tryParse(rawPrice) ?? 0.0;
    return value.toStringAsFixed(2);
  }

  Future<void> _submitProductBannerUpdate({
    required Product product,
    required bool isBanner,
    required int bannerDisplayOrder,
    String? bannerImageUrl,
    String? bannerTitle,
    String? bannerSubtitle,
  }) async {
    final updateFn = widget.onUpdateProduct ?? AdminService().updateProduct;
    final sizesJson = jsonEncode(
      product.productSize.map((s) => {'sizeId': s.sizeId}).toList(),
    );
    final measurementsJson = jsonEncode(
      product.productMeasurements
          .map((m) => {'measurementId': m.measurementId})
          .toList(),
    );

    await updateFn(
      productId: product.id,
      categoryId: product.categoryId,
      subCategoryId: product.subCategoryId,
      productName: product.productName,
      description: product.description,
      productPrice: double.tryParse(product.productPrice) ?? 0.0,
      stitchingPrice: double.tryParse(product.stitchingPrice) ?? 0.0,
      fabricDetails: product.fabricDetails,
      estimatedDeliveryDays: product.estimatedDeliveryDays,
      productSizesJson: sizesJson,
      productMeasurementsJson: measurementsJson,
      productType: product.productType,
      isActive: product.isActive,
      isFeatured: product.isFeatured,
      featuredDisplayOrder: product.featuredDisplayOrder,
      isBanner: isBanner,
      bannerDisplayOrder: bannerDisplayOrder,
      bannerImageUrl: bannerImageUrl,
      bannerTitle: bannerTitle,
      bannerSubtitle: bannerSubtitle,
    );
  }

  Future<void> _confirmRemoveBanner(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Remove Banner?'),
        content: Text(
          'Remove "${product.bannerTitle ?? product.productName}" from Home Slider Banners? '
          'The product "${product.productName}" will remain in the Product Catalog.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      setState(() => _isLoading = true);
      try {
        await _submitProductBannerUpdate(
          product: product,
          isBanner: false,
          bannerDisplayOrder: 0,
        );
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Removed "${product.productName}" from Home Slider Banners.',
            ),
            backgroundColor: Colors.green,
            behavior: SnackBarBehavior.floating,
          ),
        );
        _loadBanners();
      } catch (e) {
        if (!mounted) return;
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to remove banner: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _showBannerFormDialog({Product? existingBanner}) async {
    final isEditing = existingBanner != null;
    List<Product> catalogProducts = isEditing ? [existingBanner] : [];
    bool loadingProducts = !isEditing;
    String? loadError;

    Product? selectedProduct = existingBanner;
    final orderController = TextEditingController(
      text: isEditing
          ? existingBanner.bannerDisplayOrder.toString()
          : '${_bannerProducts.length + 1}',
    );
    final titleController = TextEditingController(
      text: isEditing ? (existingBanner.bannerTitle ?? '') : '',
    );
    final subtitleController = TextEditingController(
      text: isEditing ? (existingBanner.bannerSubtitle ?? '') : '',
    );
    final imageUrlController = TextEditingController(
      text: isEditing ? (existingBanner.bannerImageUrl ?? '') : '',
    );
    Uint8List? pickedBannerBytes;
    String? pickedBannerFileName;
    final picker = ImagePicker();
    bool isSaving = false;
    bool startedFetch = false;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (dialogContext, setDialogState) {
            if (!isEditing && !startedFetch) {
              startedFetch = true;
              final productsLoader =
                  widget.loadAllProducts ?? AdminService().getProducts;
              productsLoader().then((products) {
                if (!dialogContext.mounted) return;
                final sorted = List<Product>.from(products)
                  ..sort((a, b) {
                    if (a.isBanner != b.isBanner) {
                      return a.isBanner ? 1 : -1;
                    }
                    return a.productName.compareTo(b.productName);
                  });
                setDialogState(() {
                  catalogProducts = sorted;
                  selectedProduct = sorted.isNotEmpty
                      ? sorted.firstWhere(
                          (p) => !p.isBanner,
                          orElse: () => sorted.first,
                        )
                      : null;
                  loadingProducts = false;
                });
              }).catchError((e) {
                if (!dialogContext.mounted) return;
                setDialogState(() {
                  loadingProducts = false;
                  loadError = e.toString().replaceFirst('Exception: ', '');
                });
              });
            }

            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: Text(
                isEditing ? 'Edit Banner Settings' : 'Add Product Banner',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                width: 520,
                child: loadingProducts
                    ? const SizedBox(
                        height: 120,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: _primaryColor,
                          ),
                        ),
                      )
                    : loadError != null
                        ? Text(
                            'Failed to load products: $loadError',
                            style: const TextStyle(color: Colors.redAccent),
                          )
                        : catalogProducts.isEmpty
                            ? const Text(
                                'No catalog products available to promote as a banner.',
                              )
                            : SingleChildScrollView(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (isEditing) ...[
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.grey[50],
                                          borderRadius:
                                              BorderRadius.circular(10),
                                          border: Border.all(
                                            color: Colors.grey[200]!,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            const Icon(
                                              Icons.inventory_2_outlined,
                                              color: _primaryColor,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                '${existingBanner.productName} (${existingBanner.productCode})',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w600,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                    ] else ...[
                                      DropdownButtonFormField<String>(
                                        initialValue: selectedProduct?.id,
                                        isExpanded: true,
                                        decoration: InputDecoration(
                                          labelText: 'Select Product',
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                            horizontal: 14,
                                            vertical: 12,
                                          ),
                                        ),
                                        items: catalogProducts.map((p) {
                                          final suffix = p.isBanner
                                              ? ' (Current Banner)'
                                              : '';
                                          return DropdownMenuItem<String>(
                                            value: p.id,
                                            child: Text(
                                              '${p.productName} (${p.productCode})$suffix',
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        }).toList(),
                                        onChanged: (id) {
                                          if (id == null) return;
                                          final picked = catalogProducts
                                              .firstWhere((p) => p.id == id);
                                          setDialogState(() {
                                            selectedProduct = picked;
                                            if (picked.bannerTitle != null &&
                                                titleController.text.isEmpty) {
                                              titleController.text =
                                                  picked.bannerTitle!;
                                            }
                                            if (picked.bannerSubtitle != null &&
                                                subtitleController
                                                    .text.isEmpty) {
                                              subtitleController.text =
                                                  picked.bannerSubtitle!;
                                            }
                                            if (picked.bannerImageUrl != null &&
                                                imageUrlController
                                                    .text.isEmpty) {
                                              imageUrlController.text =
                                                  picked.bannerImageUrl!;
                                            }
                                          });
                                        },
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                    TextField(
                                      controller: orderController,
                                      keyboardType: TextInputType.number,
                                      decoration: InputDecoration(
                                        labelText: 'Banner Display Order',
                                        hintText: '1',
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    TextField(
                                      controller: titleController,
                                      decoration: InputDecoration(
                                        labelText: 'Banner Title',
                                        hintText: 'e.g. Royal Oxford Collection 1',
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    TextField(
                                      controller: subtitleController,
                                      decoration: InputDecoration(
                                        labelText: 'Banner Subtitle',
                                        hintText:
                                            'e.g. Redefine Your Everyday Elegance',
                                        border: OutlineInputBorder(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 14),
                                    Row(
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: isSaving
                                              ? null
                                              : () async {
                                                  ({
                                                    Uint8List bytes,
                                                    String fileName,
                                                  })? picked;
                                                  if (widget.pickBannerImage !=
                                                      null) {
                                                    picked = await widget
                                                        .pickBannerImage!();
                                                  } else {
                                                    final file = await picker
                                                        .pickImage(
                                                          source:
                                                              ImageSource
                                                                  .gallery,
                                                          imageQuality: 85,
                                                        );
                                                    if (file != null) {
                                                      picked = (
                                                        bytes: await file
                                                            .readAsBytes(),
                                                        fileName: file.name,
                                                      );
                                                    }
                                                  }
                                                  if (picked != null &&
                                                      dialogContext.mounted) {
                                                    setDialogState(() {
                                                      pickedBannerBytes =
                                                          picked!.bytes;
                                                      pickedBannerFileName =
                                                          picked.fileName;
                                                    });
                                                  }
                                                },
                                          icon: const Icon(
                                            Icons.upload_file_rounded,
                                            size: 16,
                                          ),
                                          label: const Text(
                                            'Upload Banner Image',
                                            style: TextStyle(fontSize: 12),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: _primaryColor,
                                            foregroundColor: Colors.white,
                                          ),
                                        ),
                                        if (pickedBannerBytes != null) ...[
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Text(
                                              pickedBannerFileName ??
                                                  'Selected file',
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            tooltip: 'Clear Selected Image',
                                            icon: const Icon(
                                              Icons.close_rounded,
                                              size: 18,
                                            ),
                                            onPressed: () {
                                              setDialogState(() {
                                                pickedBannerBytes = null;
                                                pickedBannerFileName = null;
                                              });
                                            },
                                          ),
                                        ],
                                      ],
                                    ),
                                    if (pickedBannerBytes != null) ...[
                                      const SizedBox(height: 10),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(10),
                                        child: Image.memory(
                                          pickedBannerBytes!,
                                          height: 120,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ] else ...[
                                      const SizedBox(height: 12),
                                      TextField(
                                        controller: imageUrlController,
                                        keyboardType: TextInputType.url,
                                        decoration: InputDecoration(
                                          labelText: 'Or Banner Image URL',
                                          hintText: 'https://...',
                                          border: OutlineInputBorder(
                                            borderRadius:
                                                BorderRadius.circular(10),
                                          ),
                                        ),
                                      ),
                                      ValueListenableBuilder<TextEditingValue>(
                                        valueListenable: imageUrlController,
                                        builder: (context, value, _) {
                                          final url = value.text.trim();
                                          final uri = Uri.tryParse(url);
                                          final isValidHttp = url.isNotEmpty &&
                                              uri != null &&
                                              (uri.isScheme('http') ||
                                                  uri.isScheme('https')) &&
                                              uri.host.isNotEmpty;
                                          if (!isValidHttp) {
                                            return const SizedBox.shrink();
                                          }
                                          return Padding(
                                            padding:
                                                const EdgeInsets.only(top: 12),
                                            child: ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              child: SizedBox(
                                                height: 120,
                                                width: double.infinity,
                                                child: AppNetworkImage(
                                                  imageUrl: url,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ),
              ),
              actions: [
                TextButton(
                  onPressed:
                      isSaving ? null : () => Navigator.pop(dialogContext, false),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: isSaving ||
                          loadingProducts ||
                          loadError != null ||
                          selectedProduct == null
                      ? null
                      : () async {
                          final parsedOrder =
                              int.tryParse(orderController.text.trim());
                          if (parsedOrder == null || parsedOrder < 0) {
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Banner display order must be a non-negative number',
                                ),
                              ),
                            );
                            return;
                          }

                          final trimmedUrl = imageUrlController.text.trim();
                          if (pickedBannerBytes == null &&
                              trimmedUrl.isNotEmpty) {
                            final uri = Uri.tryParse(trimmedUrl);
                            if (uri == null ||
                                !(uri.isScheme('http') ||
                                    uri.isScheme('https')) ||
                                uri.host.isEmpty) {
                              ScaffoldMessenger.of(dialogContext).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Please enter a valid http/https Banner Image URL',
                                  ),
                                ),
                              );
                              return;
                            }
                          }

                          setDialogState(() => isSaving = true);
                          try {
                            final targetProduct = selectedProduct!;
                            final trimmedTitle = titleController.text.trim();
                            final trimmedSubtitle =
                                subtitleController.text.trim();

                            if (pickedBannerBytes != null) {
                              if (!targetProduct.isBanner) {
                                await _submitProductBannerUpdate(
                                  product: targetProduct,
                                  isBanner: true,
                                  bannerDisplayOrder: parsedOrder,
                                  bannerTitle: trimmedTitle,
                                  bannerSubtitle: trimmedSubtitle,
                                );
                              }
                              final uploadFn = widget.onUploadBannerImage ??
                                  AdminService().updateProductBannerImage;
                              await uploadFn(
                                productId: targetProduct.id,
                                bannerImageBytes: pickedBannerBytes!,
                                bannerImageFileName:
                                    pickedBannerFileName ?? 'banner.png',
                                bannerDisplayOrder: parsedOrder,
                                bannerTitle: trimmedTitle,
                                bannerSubtitle: trimmedSubtitle,
                              );
                            } else {
                              await _submitProductBannerUpdate(
                                product: targetProduct,
                                isBanner: true,
                                bannerDisplayOrder: parsedOrder,
                                bannerImageUrl: trimmedUrl,
                                bannerTitle: trimmedTitle,
                                bannerSubtitle: trimmedSubtitle,
                              );
                            }
                            if (dialogContext.mounted) {
                              Navigator.pop(dialogContext, true);
                            }
                          } catch (e) {
                            if (!dialogContext.mounted) return;
                            setDialogState(() => isSaving = false);
                            ScaffoldMessenger.of(dialogContext).showSnackBar(
                              SnackBar(
                                content: Text('Failed to save banner: $e'),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    isSaving
                        ? 'Saving...'
                        : (isEditing ? 'Save Changes' : 'Add Banner'),
                  ),
                ),
              ],
            );
          },
        );
      },
    );

    if (saved == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isEditing
                ? 'Banner updated successfully.'
                : 'Product added to Home Slider Banners.',
          ),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
      _loadBanners();
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  'Home Slider Banners',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  !_isLoading && _errorMessage == null
                      ? '${_bannerProducts.length} active banner ${_bannerProducts.length == 1 ? 'product' : 'products'} configured'
                      : 'Manage product-linked promotional banners',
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
                  onPressed: _isLoading ? null : _loadBanners,
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Refresh'),
                  style: AppTheme.outlinedButtonStyle(),
                ),
                ElevatedButton.icon(
                  onPressed: _isLoading ? null : () => _showBannerFormDialog(),
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: const Text('Add Banner'),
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
        if (_isLoading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(50.0),
              child: CircularProgressIndicator(color: _primaryColor),
            ),
          )
        else if (_errorMessage != null && _bannerProducts.isEmpty)
          _buildErrorCard()
        else if (_bannerProducts.isEmpty)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(50.0),
              child: Text(
                'No banner products configured. Click "Add Banner" to promote a product.',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final narrow = constraints.maxWidth < 760;
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 580,
                  mainAxisExtent: narrow ? 280 : 300,
                  crossAxisSpacing: 20,
                  mainAxisSpacing: 20,
                ),
                itemCount: _bannerProducts.length,
                itemBuilder: (context, index) =>
                    _buildBannerCard(_bannerProducts[index]),
              );
            },
          ),
      ],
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
            'Unable to load banners',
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
            onPressed: _loadBanners,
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

  Widget _buildBadge(String label, Color bgColor, {Color textColor = Colors.white}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildBannerCard(Product product) {
    final displayImageUrl =
        (product.bannerImageUrl != null && product.bannerImageUrl!.isNotEmpty)
            ? product.bannerImageUrl!
            : product.productImage;
    final title = (product.bannerTitle != null &&
            product.bannerTitle!.isNotEmpty)
        ? product.bannerTitle!
        : product.productName;
    final subtitle = product.bannerSubtitle ?? '';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: displayImageUrl.isNotEmpty
                ? AppNetworkImage(
                    imageUrl: displayImageUrl,
                    fit: BoxFit.cover,
                    errorWidget: const Center(
                      child: Icon(
                        Icons.broken_image_rounded,
                        size: 40,
                        color: Colors.grey,
                      ),
                    ),
                  )
                : Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: Icon(
                        Icons.image_outlined,
                        size: 44,
                        color: Colors.grey,
                      ),
                    ),
                  ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.25),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.85),
                  ],
                  stops: const [0.0, 0.4, 1.0],
                ),
              ),
            ),
          ),
          Positioned(
            top: 12,
            left: 12,
            right: 96,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                _buildBadge(
                  'ORDER #${product.bannerDisplayOrder}',
                  Colors.indigo,
                ),
                _buildBadge(
                  product.isActive ? 'ACTIVE' : 'DISABLED',
                  product.isActive ? Colors.green : Colors.red,
                ),
                if (product.isFeatured)
                  _buildBadge(
                    'FEATURED #${product.featuredDisplayOrder}',
                    Colors.amber[800]!,
                  ),
              ],
            ),
          ),
          Positioned(
            top: 10,
            right: 10,
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 17,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Edit Banner',
                    icon: const Icon(
                      Icons.edit_outlined,
                      color: _primaryColor,
                      size: 18,
                    ),
                    onPressed: () =>
                        _showBannerFormDialog(existingBanner: product),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.white,
                  radius: 17,
                  child: IconButton(
                    padding: EdgeInsets.zero,
                    tooltip: 'Remove Banner',
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: 18,
                    ),
                    onPressed: () => _confirmRemoveBanner(product),
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '${product.productName} (${product.productCode})',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Text(
                        '${product.categoryName} / ${product.subCategoryName} • ₹${_formatPrice(product.displayPrice)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
