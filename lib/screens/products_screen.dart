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

class ProductsScreen extends StatefulWidget {
  const ProductsScreen({super.key});

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  List<Product> _products = [];
  List<Category> _categories = [];
  List<SubCategory> _subCategories = [];
  List<SizeData> _availableSizes = [];
  List<Measurement> _availableMeasurements = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final productsData = await AdminService().getProducts();
      final categoriesData = await AdminService().getCategories();
      final subCategoriesData = await AdminService().getSubCategories();
      final sizesData = await AdminService().getSizes();
      final measurementsData = await AdminService().getMeasurements();

      setState(() {
        _products = productsData;
        _categories = categoriesData;
        _subCategories = subCategoriesData;
        _availableSizes = sizesData;
        _availableMeasurements = measurementsData;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load catalog data: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleProductEnabled(Product product, bool value) async {
    try {
      final List<Map<String, String>> sizesPayload = product.productSize
          .map((s) => {'sizeId': s.sizeId})
          .toList();
      final String sizesJson = jsonEncode(sizesPayload);

      final List<Map<String, String>> measurementsPayload = product.productMeasurements
          .map((m) => {'measurementId': m.measurementId})
          .toList();
      final String measurementsJson = jsonEncode(measurementsPayload);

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

  @override
  Widget build(BuildContext context) {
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
                  'Product Catalog',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333),
                  ),
                ),
                Text(
                  'Manage stitchable garments, custom pricing, and size parameters',
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                ),
              ],
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : null,
              child: ElevatedButton.icon(
                onPressed: () => _showProductDialog(),
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                label: const Text('Add New Product'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF6A1B9A),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 30),
        _isLoading
            ? const Center(
                child: Padding(
                  padding: EdgeInsets.all(50.0),
                  child: CircularProgressIndicator(color: Color(0xFF6A1B9A)),
                ),
              )
            : _products.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(50.0),
                      child: Text('No products registered in catalog.'),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 450,
                          mainAxisExtent: isMobile ? 320 : 350,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemCount: _products.length,
                        itemBuilder: (context, index) {
                          return _buildProductCard(_products[index]);
                        },
                      );
                    },
                  ),
      ],
    );
  }

  Widget _buildProductCard(Product product) {
    bool isEnabled = product.isActive;
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.all(isMobile ? 12 : 16),
      decoration: BoxDecoration(
        color: isEnabled ? Colors.white : Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(color: Colors.grey[200]!),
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
                    width: isMobile ? 100 : 120,
                    height: double.infinity,
                    color: Colors.grey[100],
                    child: product.productImage.isNotEmpty
                        ? Image.network(
                            product.productImage,
                            fit: BoxFit.cover,
                            errorBuilder: (ctx, err, stack) => const Center(
                              child: Icon(Icons.image_not_supported_outlined, color: Colors.grey),
                            ),
                          )
                        : const Center(
                            child: Icon(Icons.image_outlined, color: Colors.grey),
                          ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF6A1B9A).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              product.categoryName.toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFF6A1B9A),
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          PopupMenuButton<String>(
                            onSelected: (val) {
                              if (val == 'edit') {
                                _showProductDialog(product: product);
                              } else if (val == 'delete') {
                                _confirmDelete(product);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'edit',
                                child: Row(
                                  children: [
                                    Icon(Icons.edit_outlined, size: 16),
                                    SizedBox(width: 8),
                                    Text('Edit', style: TextStyle(fontSize: 13)),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete_outline, size: 16, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete', style: TextStyle(fontSize: 13, color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                            icon: const Icon(Icons.more_vert, color: Colors.grey, size: 20),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.productName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(
                        product.productCode,
                        style: TextStyle(color: Colors.grey[500], fontSize: 11),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        product.subCategoryName,
                        style: TextStyle(color: Colors.grey[600], fontSize: 12),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Stitching: ₹${product.stitchingPrice}',
                        style: const TextStyle(
                          color: Color(0xFF6A1B9A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 20),
          // Product Details (Fabric & Est. Days)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Fabric: ${product.fabricDetails}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Text(
                'Est: ${product.estimatedDeliveryDays} Days',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Sizes display
          if (product.productSize.isNotEmpty) ...[
            const SizedBox(height: 4),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: product.productSize.map((size) {
                  return Container(
                    margin: const EdgeInsets.only(right: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      size.sizeCode,
                      style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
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
              Text(
                isEnabled ? 'ACTIVE' : 'DISABLED',
                style: TextStyle(
                  color: isEnabled ? Colors.green : Colors.red,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Transform.scale(
                scale: 0.7,
                child: Switch(
                  value: isEnabled,
                  onChanged: (val) => _toggleProductEnabled(product, val),
                  activeColor: const Color(0xFF6A1B9A),
                ),
              ),
            ],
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

    String? selectedCategoryId = isEditing
        ? product.categoryId
        : (_categories.isNotEmpty ? _categories.first.id : null);

    String? selectedSubCategoryId = isEditing
        ? product.subCategoryId
        : null;

    String selectedProductType = isEditing ? product.productType : 'STITCHING_SERVICE';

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
                  // Filter subcategories dynamically based on selected Category ID
                  final filteredSubCategories = _subCategories
                      .where((sc) => sc.categoryId == selectedCategoryId)
                      .toList();

                  // Auto select first subcategory in list if current selection is invalid
                  if (selectedSubCategoryId != null &&
                      !filteredSubCategories.any((sc) => sc.id == selectedSubCategoryId)) {
                    selectedSubCategoryId = null;
                  }
                  if (selectedSubCategoryId == null && filteredSubCategories.isNotEmpty) {
                    selectedSubCategoryId = filteredSubCategories.first.id;
                  }

                  return Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    constraints: const BoxConstraints(maxWidth: 800, maxHeight: 850),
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
                            color: Color(0xFF6A1B9A),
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
                                isEditing ? 'Edit Catalog Product' : 'Add Catalog Product',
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
                                              selectedSubCategoryId = null; // trigger re-select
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
                                        items: filteredSubCategories.map((scat) {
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
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _availableSizes.map((sizeData) {
                                    final isSelected = selectedSizeIds.contains(sizeData.id);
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
                                      selectedColor: const Color(0xFF6A1B9A).withOpacity(0.1),
                                      checkmarkColor: const Color(0xFF6A1B9A),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 24),
                                const Text(
                                  'Measurement Parameters Required',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: _availableMeasurements.map((meas) {
                                    final isSelected = selectedMeasurementIds.contains(meas.id);
                                    return FilterChip(
                                      label: Text(meas.measurementName),
                                      selected: isSelected,
                                      onSelected: (val) {
                                        setDialogState(() {
                                          if (val) {
                                            selectedMeasurementIds.add(meas.id);
                                          } else {
                                            selectedMeasurementIds.remove(meas.id);
                                          }
                                        });
                                      },
                                      selectedColor: const Color(0xFF6A1B9A).withOpacity(0.1),
                                      checkmarkColor: const Color(0xFF6A1B9A),
                                    );
                                  }).toList(),
                                ),
                                const SizedBox(height: 24),
                                // Image Upload Section
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Product Main Image',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          const SizedBox(height: 12),
                                          if (mainImageBytes != null)
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: Image.memory(
                                                mainImageBytes!,
                                                height: 120,
                                                width: 120,
                                                fit: BoxFit.cover,
                                              ),
                                            )
                                          else if (isEditing && product.productImage.isNotEmpty)
                                            ClipRRect(
                                              borderRadius: BorderRadius.circular(10),
                                              child: Image.network(
                                                product.productImage,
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
                                                borderRadius: BorderRadius.circular(10),
                                              ),
                                              child: const Icon(Icons.image_outlined, size: 40, color: Colors.grey),
                                            ),
                                          const SizedBox(height: 8),
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              final XFile? file = await picker.pickImage(source: ImageSource.gallery);
                                              if (file != null) {
                                                final bytes = await file.readAsBytes();
                                                setDialogState(() {
                                                  mainImageBytes = bytes;
                                                  mainImageFileName = file.name;
                                                });
                                              }
                                            },
                                            icon: const Icon(Icons.photo_library_outlined, size: 16),
                                            label: const Text('Select Main Image', style: TextStyle(fontSize: 11)),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF6A1B9A),
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 24),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          const Text(
                                            'Product Gallery Images',
                                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                                          ),
                                          const SizedBox(height: 12),
                                          if (galleryImages.isNotEmpty)
                                            Wrap(
                                              spacing: 8,
                                              runSpacing: 8,
                                              children: galleryImages.map((bytes) {
                                                return ClipRRect(
                                                  borderRadius: BorderRadius.circular(6),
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
                                              child: Text('No gallery images selected.', style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                                            ),
                                          const SizedBox(height: 8),
                                          ElevatedButton.icon(
                                            onPressed: () async {
                                              final List<XFile> files = await picker.pickMultiImage();
                                              if (files.isNotEmpty) {
                                                final List<Uint8List> allBytes = [];
                                                final List<String> allNames = [];
                                                for (var file in files) {
                                                  final bytes = await file.readAsBytes();
                                                  allBytes.add(bytes);
                                                  allNames.add(file.name);
                                                }
                                                setDialogState(() {
                                                  galleryImages = allBytes;
                                                  galleryImageFileNames = allNames;
                                                });
                                              }
                                            },
                                            icon: const Icon(Icons.collections_outlined, size: 16),
                                            label: const Text('Select Gallery', style: TextStyle(fontSize: 11)),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(0xFF6A1B9A),
                                              foregroundColor: Colors.white,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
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
                                child: Text('Cancel', style: TextStyle(color: Colors.grey[600])),
                              ),
                              const SizedBox(width: 12),
                              ElevatedButton(
                                onPressed: () async {
                                  if (nameController.text.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Please enter product name')),
                                    );
                                    return;
                                  }
                                  if (selectedSubCategoryId == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Please select sub-category')),
                                    );
                                    return;
                                  }
                                  if (!isEditing && mainImageBytes == null) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Please select a main product image')),
                                    );
                                    return;
                                  }

                                  try {
                                    // Construct sizes json array string e.g. [{"sizeId":"..."}]
                                    final List<Map<String, String>> sizesPayload = selectedSizeIds
                                        .map((id) => {'sizeId': id})
                                        .toList();
                                    final String sizesJson = jsonEncode(sizesPayload);

                                    // Construct measurements json array string e.g. [{"measurementId":"..."}]
                                    final List<Map<String, String>> measurementsPayload = selectedMeasurementIds
                                        .map((id) => {'measurementId': id})
                                        .toList();
                                    final String measurementsJson = jsonEncode(measurementsPayload);

                                     if (isEditing) {
                                       await AdminService().updateProduct(
                                         productId: product.id,
                                         categoryId: selectedCategoryId!,
                                         subCategoryId: selectedSubCategoryId!,
                                         productName: nameController.text.trim(),
                                         description: descController.text.trim(),
                                         productPrice: double.tryParse(priceController.text) ?? 0.0,
                                         stitchingPrice: double.tryParse(stitchingPriceController.text) ?? 899.0,
                                         fabricDetails: fabricController.text.trim(),
                                         estimatedDeliveryDays: int.tryParse(estDeliveryDaysController.text) ?? 6,
                                         productSizesJson: sizesJson,
                                         productMeasurementsJson: measurementsJson,
                                         productType: selectedProductType,
                                         productImageBytes: mainImageBytes,
                                         productImageFileName: mainImageFileName,
                                         galleryImagesBytes: galleryImages.isNotEmpty ? galleryImages : null,
                                         galleryImagesFileNames: galleryImageFileNames.isNotEmpty ? galleryImageFileNames : null,
                                       );
                                     } else {
                                      await AdminService().createProduct(
                                        categoryId: selectedCategoryId!,
                                        subCategoryId: selectedSubCategoryId!,
                                        productName: nameController.text.trim(),
                                        description: descController.text.trim(),
                                        productPrice: double.tryParse(priceController.text) ?? 0.0,
                                        stitchingPrice: double.tryParse(stitchingPriceController.text) ?? 899.0,
                                        fabricDetails: fabricController.text.trim(),
                                        estimatedDeliveryDays: int.tryParse(estDeliveryDaysController.text) ?? 6,
                                        productSizesJson: sizesJson,
                                        productMeasurementsJson: measurementsJson,
                                        productType: selectedProductType,
                                        productImageBytes: mainImageBytes!,
                                        productImageFileName: mainImageFileName ?? 'image.png',
                                        galleryImagesBytes: galleryImages,
                                        galleryImagesFileNames: galleryImageFileNames,
                                      );
                                    }
                                    _loadData();
                                    if (mounted) Navigator.pop(context);
                                  } catch (e) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text('Failed to save product: $e'),
                                        backgroundColor: Colors.redAccent,
                                      ),
                                    );
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6A1B9A),
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: Text(isEditing ? 'Save Changes' : 'Create Product', style: const TextStyle(fontWeight: FontWeight.bold)),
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
          value: value,
          decoration: InputDecoration(
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
    TextEditingController ctrl,
  ) {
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
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
            prefixIcon: Icon(
              icon,
              size: 18,
              color: const Color(0xFF6A1B9A).withOpacity(0.5),
            ),
            filled: true,
            fillColor: Colors.grey[50],
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
              borderSide: const BorderSide(
                color: Color(0xFF6A1B9A),
                width: 1.5,
              ),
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
                if (mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                if (mounted) {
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
