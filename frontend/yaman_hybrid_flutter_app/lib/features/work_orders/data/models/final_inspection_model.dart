import 'package:equatable/equatable.dart';

enum ServiceReviewStatus {
  pending,
  approved,
  rejected,
  needsRework;

  String get displayName {
    return switch (this) {
      ServiceReviewStatus.pending => 'قيد المراجعة',
      ServiceReviewStatus.approved => 'موافق عليه',
      ServiceReviewStatus.rejected => 'مرفوض',
      ServiceReviewStatus.needsRework => 'يحتاج إعادة عمل',
    };
  }

  static ServiceReviewStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'pending' => ServiceReviewStatus.pending,
      'approved' => ServiceReviewStatus.approved,
      'rejected' => ServiceReviewStatus.rejected,
      'needsrework' => ServiceReviewStatus.needsRework,
      _ => ServiceReviewStatus.pending,
    };
  }
}

class InspectionImage extends Equatable {
  final String id;
  final String url;
  final String fileName;
  final DateTime uploadedAt;

  const InspectionImage({
    required this.id,
    required this.url,
    required this.fileName,
    required this.uploadedAt,
  });

  factory InspectionImage.fromJson(Map<String, dynamic> json) {
    return InspectionImage(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'url': url,
        'file_name': fileName,
        'uploaded_at': uploadedAt.toIso8601String(),
      };

  @override
  List<Object?> get props => [id, url, fileName, uploadedAt];
}

class ServiceReviewItem extends Equatable {
  final String serviceId;
  final String serviceName;
  final String serviceDescription;
  final String priority;
  final int estimatedTimeMinutes;
  final int actualTimeMinutes;
  final String engineerName;
  final String engineerNotes;
  final List<InspectionImage> beforeImages;
  final List<InspectionImage> afterImages;
  final ServiceReviewStatus reviewStatus;
  final String supervisorNotes;
  final String? rejectionReason;
  final DateTime? reviewedAt;

  const ServiceReviewItem({
    required this.serviceId,
    required this.serviceName,
    required this.serviceDescription,
    required this.priority,
    required this.estimatedTimeMinutes,
    required this.actualTimeMinutes,
    required this.engineerName,
    required this.engineerNotes,
    this.beforeImages = const [],
    this.afterImages = const [],
    this.reviewStatus = ServiceReviewStatus.pending,
    this.supervisorNotes = '',
    this.rejectionReason,
    this.reviewedAt,
  });

  factory ServiceReviewItem.fromJson(Map<String, dynamic> json) {
    return ServiceReviewItem(
      serviceId: json['service_id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      serviceDescription: json['service_description'] as String? ?? '',
      priority: json['priority'] as String? ?? 'medium',
      estimatedTimeMinutes: json['estimated_time_minutes'] as int? ?? 0,
      actualTimeMinutes: json['actual_time_minutes'] as int? ?? 0,
      engineerName: json['engineer_name'] as String? ?? '',
      engineerNotes: json['engineer_notes'] as String? ?? '',
      beforeImages: (json['before_images'] as List<dynamic>?)
              ?.map((e) => InspectionImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      afterImages: (json['after_images'] as List<dynamic>?)
              ?.map((e) => InspectionImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      reviewStatus:
          ServiceReviewStatus.fromString(json['review_status'] as String? ?? 'pending'),
      supervisorNotes: json['supervisor_notes'] as String? ?? '',
      rejectionReason: json['rejection_reason'] as String?,
      reviewedAt: json['reviewed_at'] != null
          ? DateTime.parse(json['reviewed_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'service_id': serviceId,
        'service_name': serviceName,
        'service_description': serviceDescription,
        'priority': priority,
        'estimated_time_minutes': estimatedTimeMinutes,
        'actual_time_minutes': actualTimeMinutes,
        'engineer_name': engineerName,
        'engineer_notes': engineerNotes,
        'before_images': beforeImages.map((e) => e.toJson()).toList(),
        'after_images': afterImages.map((e) => e.toJson()).toList(),
        'review_status': reviewStatus.name,
        'supervisor_notes': supervisorNotes,
        'rejection_reason': rejectionReason,
        'reviewed_at': reviewedAt?.toIso8601String(),
      };

  ServiceReviewItem copyWith({
    String? serviceId,
    String? serviceName,
    String? serviceDescription,
    String? priority,
    int? estimatedTimeMinutes,
    int? actualTimeMinutes,
    String? engineerName,
    String? engineerNotes,
    List<InspectionImage>? beforeImages,
    List<InspectionImage>? afterImages,
    ServiceReviewStatus? reviewStatus,
    String? supervisorNotes,
    String? rejectionReason,
    DateTime? reviewedAt,
  }) {
    return ServiceReviewItem(
      serviceId: serviceId ?? this.serviceId,
      serviceName: serviceName ?? this.serviceName,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      priority: priority ?? this.priority,
      estimatedTimeMinutes:
          estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      actualTimeMinutes: actualTimeMinutes ?? this.actualTimeMinutes,
      engineerName: engineerName ?? this.engineerName,
      engineerNotes: engineerNotes ?? this.engineerNotes,
      beforeImages: beforeImages ?? this.beforeImages,
      afterImages: afterImages ?? this.afterImages,
      reviewStatus: reviewStatus ?? this.reviewStatus,
      supervisorNotes: supervisorNotes ?? this.supervisorNotes,
      rejectionReason: rejectionReason ?? this.rejectionReason,
      reviewedAt: reviewedAt ?? this.reviewedAt,
    );
  }

  bool get hasAfterImages => afterImages.isNotEmpty;
  bool get isApproved => reviewStatus == ServiceReviewStatus.approved;
  bool get isRejected => reviewStatus == ServiceReviewStatus.rejected;
  bool get isPending => reviewStatus == ServiceReviewStatus.pending;

  @override
  List<Object?> get props => [
        serviceId,
        serviceName,
        serviceDescription,
        priority,
        estimatedTimeMinutes,
        actualTimeMinutes,
        engineerName,
        engineerNotes,
        beforeImages,
        afterImages,
        reviewStatus,
        supervisorNotes,
        rejectionReason,
        reviewedAt,
      ];
}

class WorkOrderReview extends Equatable {
  final String workOrderId;
  final String customerName;
  final String vehicleMake;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;
  final String engineerName;
  final List<ServiceReviewItem> services;
  final String supervisorNotes;
  final bool isReadyForDelivery;
  final DateTime createdAt;

  const WorkOrderReview({
    required this.workOrderId,
    required this.customerName,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.engineerName,
    this.services = const [],
    this.supervisorNotes = '',
    this.isReadyForDelivery = false,
    required this.createdAt,
  });

  factory WorkOrderReview.fromJson(Map<String, dynamic> json) {
    return WorkOrderReview(
      workOrderId: json['work_order_id'] as String? ?? '',
      customerName: json['customer_name'] as String? ?? '',
      vehicleMake: json['vehicle_make'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      vehicleColor: json['vehicle_color'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      engineerName: json['engineer_name'] as String? ?? '',
      services: (json['services'] as List<dynamic>?)
              ?.map((e) => ServiceReviewItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      supervisorNotes: json['supervisor_notes'] as String? ?? '',
      isReadyForDelivery: json['is_ready_for_delivery'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'work_order_id': workOrderId,
        'customer_name': customerName,
        'vehicle_make': vehicleMake,
        'vehicle_model': vehicleModel,
        'vehicle_color': vehicleColor,
        'vehicle_plate': vehiclePlate,
        'engineer_name': engineerName,
        'services': services.map((e) => e.toJson()).toList(),
        'supervisor_notes': supervisorNotes,
        'is_ready_for_delivery': isReadyForDelivery,
        'created_at': createdAt.toIso8601String(),
      };

  WorkOrderReview copyWith({
    String? workOrderId,
    String? customerName,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColor,
    String? vehiclePlate,
    String? engineerName,
    List<ServiceReviewItem>? services,
    String? supervisorNotes,
    bool? isReadyForDelivery,
    DateTime? createdAt,
  }) {
    return WorkOrderReview(
      workOrderId: workOrderId ?? this.workOrderId,
      customerName: customerName ?? this.customerName,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      engineerName: engineerName ?? this.engineerName,
      services: services ?? this.services,
      supervisorNotes: supervisorNotes ?? this.supervisorNotes,
      isReadyForDelivery: isReadyForDelivery ?? this.isReadyForDelivery,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  int get totalServices => services.length;
  int get approvedServices =>
      services.where((s) => s.isApproved).length;
  int get rejectedServices =>
      services.where((s) => s.isRejected).length;
  int get pendingServices =>
      services.where((s) => s.isPending).length;

  bool get allServicesApproved =>
      services.isNotEmpty && services.every((s) => s.isApproved);
  bool get hasRejectedServices =>
      services.any((s) => s.isRejected || s.rejectionReason != null);

  @override
  List<Object?> get props => [
        workOrderId,
        customerName,
        vehicleMake,
        vehicleModel,
        vehicleColor,
        vehiclePlate,
        engineerName,
        services,
        supervisorNotes,
        isReadyForDelivery,
        createdAt,
      ];
}
