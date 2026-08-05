class SubCategoryResponse {
  final bool status;
  final String message;
  final List<SubCategory> data;

  SubCategoryResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory SubCategoryResponse.fromJson(Map<String, dynamic> json) {
    return SubCategoryResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => SubCategory.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class SubCategory {
  final String id;
  final String categoryId;
  final String categoryName;
  final String subCategoryName;
  final String subCategoryImage;
  final int displayOrder;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  SubCategory({
    required this.id,
    required this.categoryId,
    required this.categoryName,
    required this.subCategoryName,
    required this.subCategoryImage,
    required this.displayOrder,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SubCategory.fromJson(Map<String, dynamic> json) {
    return SubCategory(
      id: json['id'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      subCategoryName: json['subCategoryName'] ?? '',
      subCategoryImage: json['subCategoryImage'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'subCategoryName': subCategoryName,
      'subCategoryImage': subCategoryImage,
      'displayOrder': displayOrder,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
