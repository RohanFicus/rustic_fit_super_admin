import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/category_model.dart';
import '../models/sub_category_model.dart';
import '../services/admin_service.dart';
import '../widgets/app_network_image.dart';

class SubCategoriesScreen extends StatefulWidget {
  const SubCategoriesScreen({super.key});

  @override
  State<SubCategoriesScreen> createState() => _SubCategoriesScreenState();
}

class _SubCategoriesScreenState extends State<SubCategoriesScreen> {
  List<SubCategory> _subCategories = [];
  List<Category> _categories = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final subCats = await AdminService().getSubCategories();
      final cats = await AdminService().getCategories();
      setState(() {
        _subCategories = subCats;
        _categories = cats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to load data: $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _toggleEnabled(SubCategory subCategory, bool value) async {
    try {
      await AdminService().updateSubCategory(
        subCategoryId: subCategory.id,
        categoryId: subCategory.categoryId,
        subCategoryName: subCategory.subCategoryName,
        isActive: value,
      );
      _loadData();
    } catch (e) {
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
            const Text(
              'Sub-Category Management',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(
              width: MediaQuery.of(context).size.width < 600
                  ? double.infinity
                  : null,
              child: ElevatedButton.icon(
                onPressed: () => _showSubCategoryDialog(),
                icon: const Icon(Icons.add_rounded),
                label: const Text('Add Sub-Category'),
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
            : _subCategories.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(50.0),
                      child: Text('No sub-categories found.'),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final isMobile = constraints.maxWidth < 600;
                      return GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 400,
                          mainAxisExtent: isMobile ? 180 : 220,
                          crossAxisSpacing: 20,
                          mainAxisSpacing: 20,
                        ),
                        itemCount: _subCategories.length,
                        itemBuilder: (context, index) {
                          return _buildSubCategoryCard(_subCategories[index]);
                        },
                      );
                    },
                  ),
      ],
    );
  }

  Widget _buildSubCategoryCard(SubCategory subCategory) {
    final isEnabled = subCategory.isActive;
    final isMobile = MediaQuery.of(context).size.width < 600;
    const color = Colors.purple;
    const icon = Icons.subdirectory_arrow_right_rounded;

    return Container(
      padding: EdgeInsets.all(isMobile ? 15 : 20),
      decoration: BoxDecoration(
        color: isEnabled ? Colors.white : Colors.grey[100],
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
        border: isEnabled ? null : Border.all(color: Colors.grey[300]!),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: subCategory.subCategoryImage.isNotEmpty
                        ? AppNetworkImage(
                            imageUrl: subCategory.subCategoryImage,
                            width: 26,
                            height: 26,
                            fit: BoxFit.cover,
                            errorWidget: Icon(
                              icon,
                              color: color,
                              size: isMobile ? 22 : 26,
                            ),
                          )
                        : Icon(icon, color: color, size: isMobile ? 22 : 26),
                  ),
                  SizedBox(height: isMobile ? 10 : 15),
                  Text(
                    subCategory.subCategoryName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: isMobile ? 14 : 16,
                      color: isEnabled ? Colors.black87 : Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Category: ${subCategory.categoryName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: isMobile ? 11 : 13,
                    ),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    isEnabled ? 'Active' : 'Disabled',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: isEnabled ? Colors.green : Colors.red,
                    ),
                  ),
                  Transform.scale(
                    scale: isMobile ? 0.7 : 0.8,
                    child: Switch(
                      value: isEnabled,
                      onChanged: (value) => _toggleEnabled(subCategory, value),
                      activeColor: const Color(0xFF6A1B9A),
                    ),
                  ),
                ],
              ),
            ],
          ),
          Positioned(
            top: isMobile ? -5 : -10,
            right: isMobile ? -5 : -10,
            child: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'edit') {
                  _showSubCategoryDialog(subCategory: subCategory);
                } else if (value == 'delete') {
                  _confirmDelete(subCategory);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  height: 35,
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
                  height: 35,
                  value: 'delete',
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 16, color: Colors.red),
                      SizedBox(width: 8),
                      Text(
                        'Delete',
                        style: TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
              icon: Icon(
                Icons.more_vert,
                color: Colors.grey,
                size: isMobile ? 16 : 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSubCategoryDialog({SubCategory? subCategory}) {
    final isEditing = subCategory != null;
    final nameController = TextEditingController(
      text: isEditing ? subCategory.subCategoryName : '',
    );
    String? selectedCategoryId = isEditing ? subCategory.categoryId : null;

    // Check if the editing category ID exists in loaded categories list
    if (selectedCategoryId != null && !_categories.any((c) => c.id == selectedCategoryId)) {
      selectedCategoryId = null;
    }

    Uint8List? selectedImageBytes;
    String? selectedImageName;
    final ImagePicker picker = ImagePicker();

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        final curve = Curves.fastOutSlowIn.transform(anim1.value);
        return Transform.scale(
          scale: 0.8 + (curve * 0.2),
          child: Opacity(
            opacity: anim1.value,
            child: StatefulBuilder(
              builder: (context, setDialogState) {
                return AlertDialog(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  titlePadding: EdgeInsets.zero,
                  title: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: const BoxDecoration(
                      color: Color(0xFF6A1B9A),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isEditing
                              ? Icons.edit_calendar_rounded
                              : Icons.add_circle_outline_rounded,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          isEditing ? 'Update Sub-Category' : 'Create Sub-Category',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                  ),
                  content: Container(
                    width: MediaQuery.of(context).size.width * 0.9,
                    constraints: const BoxConstraints(maxWidth: 450),
                    child: SingleChildScrollView(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Sub-Category Details',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 15),
                          DropdownButtonFormField<String>(
                            value: selectedCategoryId,
                            hint: const Text('Select Parent Category'),
                            decoration: InputDecoration(
                              labelText: 'Parent Category',
                              prefixIcon: const Icon(
                                Icons.category_outlined,
                                color: Color(0xFF6A1B9A),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: _categories.map((Category cat) {
                              return DropdownMenuItem<String>(
                                value: cat.id,
                                child: Text(cat.categoryName),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setDialogState(() {
                                selectedCategoryId = value;
                              });
                            },
                          ),
                          const SizedBox(height: 15),
                          TextField(
                            controller: nameController,
                            decoration: InputDecoration(
                              labelText: 'Sub-Category Name',
                              hintText: 'e.g. Formal Shirt',
                              prefixIcon: const Icon(
                                Icons.subdirectory_arrow_right_rounded,
                                color: Color(0xFF6A1B9A),
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(
                                  color: Color(0xFF6A1B9A),
                                  width: 2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          const Text(
                            'Sub-Category Image',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Center(
                            child: Column(
                              children: [
                                if (selectedImageBytes != null)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Image.memory(
                                      selectedImageBytes!,
                                      height: 100,
                                      width: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else if (isEditing &&
                                    subCategory.subCategoryImage.isNotEmpty)
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: AppNetworkImage(
                                      imageUrl: subCategory.subCategoryImage,
                                      height: 100,
                                      width: 100,
                                      fit: BoxFit.cover,
                                    ),
                                  )
                                else
                                  Container(
                                    height: 100,
                                    width: 100,
                                    decoration: BoxDecoration(
                                      color: Colors.grey[200],
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Icon(
                                      Icons.image_outlined,
                                      size: 40,
                                      color: Colors.grey,
                                    ),
                                  ),
                                const SizedBox(height: 10),
                                TextButton.icon(
                                  onPressed: () async {
                                    final XFile? image = await picker.pickImage(
                                      source: ImageSource.gallery,
                                    );
                                    if (image != null) {
                                      final bytes = await image.readAsBytes();
                                      setDialogState(() {
                                        selectedImageBytes = bytes;
                                        selectedImageName = image.name;
                                      });
                                    }
                                  },
                                  icon: const Icon(
                                    Icons.photo_library_outlined,
                                  ),
                                  label: const Text('Select Image'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFF6A1B9A),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text(
                        'Discard',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () async {
                        if (nameController.text.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter sub-category name'),
                              backgroundColor: Colors.orangeAccent,
                            ),
                          );
                          return;
                        }
                        if (selectedCategoryId == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please select a parent category'),
                              backgroundColor: Colors.orangeAccent,
                            ),
                          );
                          return;
                        }

                        try {
                          if (isEditing) {
                            await AdminService().updateSubCategory(
                              subCategoryId: subCategory.id,
                              categoryId: selectedCategoryId!,
                              subCategoryName: nameController.text.trim(),
                              imageBytes: selectedImageBytes,
                              fileName: selectedImageName,
                            );
                          } else {
                            if (selectedImageBytes == null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please select an image'),
                                  backgroundColor: Colors.orangeAccent,
                                ),
                              );
                              return;
                            }
                            await AdminService().createSubCategory(
                              categoryId: selectedCategoryId!,
                              subCategoryName: nameController.text.trim(),
                              imageBytes: selectedImageBytes!,
                              fileName: selectedImageName ?? 'image.png',
                            );
                          }
                          _loadData();
                          if (mounted) {
                            Navigator.pop(context);
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error saving sub-category: $e'),
                                backgroundColor: Colors.redAccent,
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6A1B9A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 25,
                          vertical: 15,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        isEditing ? 'Update Changes' : 'Create Sub-Category',
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _confirmDelete(SubCategory subCategory) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Sub-Category?'),
        content: Text(
          'Are you sure you want to delete "${subCategory.subCategoryName}"? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await AdminService().deleteSubCategory(subCategory.id);
                _loadData();
                if (mounted) {
                  Navigator.pop(context);
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Failed to delete: $e'),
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
