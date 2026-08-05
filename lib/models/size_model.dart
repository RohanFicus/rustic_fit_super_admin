class SizeResponse {
  final bool status;
  final String message;
  final SizeData? data;

  SizeResponse({required this.status, required this.message, this.data});

  factory SizeResponse.fromJson(Map<String, dynamic> json) {
    return SizeResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: json['data'] != null ? SizeData.fromJson(json['data']) : null,
    );
  }
}

class SizesResponse {
  final bool status;
  final String message;
  final List<SizeData> data;

  SizesResponse({required this.status, required this.message, required this.data});

  factory SizesResponse.fromJson(Map<String, dynamic> json) {
    return SizesResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List?)
              ?.map((e) => SizeData.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class SizeData {
  final String id;
  final String sizeCode;
  final String sizeName;
  final bool isActive;
  final String createdAt;
  final String updatedAt;

  SizeData({
    required this.id,
    required this.sizeCode,
    required this.sizeName,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  factory SizeData.fromJson(Map<String, dynamic> json) {
    return SizeData(
      id: json['id'] ?? '',
      sizeCode: json['sizeCode'] ?? '',
      sizeName: json['sizeName'] ?? '',
      isActive: json['isActive'] ?? false,
      createdAt: json['createdAt'] ?? '',
      updatedAt: json['updatedAt'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sizeCode': sizeCode,
      'sizeName': sizeName,
      'isActive': isActive,
      'createdAt': createdAt,
      'updatedAt': updatedAt,
    };
  }
}
