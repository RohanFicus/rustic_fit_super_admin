class MeasurementResponse {
  final bool status;
  final String message;
  final List<Measurement> data;

  MeasurementResponse({
    required this.status,
    required this.message,
    required this.data,
  });

  factory MeasurementResponse.fromJson(Map<String, dynamic> json) {
    return MeasurementResponse(
      status: json['status'] ?? false,
      message: json['message'] ?? '',
      data:
          (json['data'] as List?)
              ?.map((e) => Measurement.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class Measurement {
  final String id;
  final String measurementName;
  final String measurementUnit;
  final int displayOrder;
  final bool isActive;

  Measurement({
    required this.id,
    required this.measurementName,
    required this.measurementUnit,
    required this.displayOrder,
    required this.isActive,
  });

  factory Measurement.fromJson(Map<String, dynamic> json) {
    return Measurement(
      id: json['id'] ?? '',
      measurementName: json['measurementName'] ?? '',
      measurementUnit: json['measurementUnit'] ?? '',
      displayOrder: json['displayOrder'] ?? 0,
      isActive: json['isActive'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'measurementName': measurementName,
      'measurementUnit': measurementUnit,
      'displayOrder': displayOrder,
      'isActive': isActive,
    };
  }
}
