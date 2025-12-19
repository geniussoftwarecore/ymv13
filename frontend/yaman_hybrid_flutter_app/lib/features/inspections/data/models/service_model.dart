import 'package:equatable/equatable.dart';

enum ServicePriority {
  high,
  medium,
  low;

  String get displayName {
    return switch (this) {
      ServicePriority.high => 'عالية',
      ServicePriority.medium => 'متوسطة',
      ServicePriority.low => 'منخفضة',
    };
  }

  static ServicePriority fromString(String value) {
    return switch (value.toLowerCase()) {
      'high' => ServicePriority.high,
      'medium' => ServicePriority.medium,
      'low' => ServicePriority.low,
      'عالية' => ServicePriority.high,
      'متوسطة' => ServicePriority.medium,
      'منخفضة' => ServicePriority.low,
      _ => ServicePriority.medium,
    };
  }
}

class ServiceCategory extends Equatable {
  final int id;
  final String name;
  final String? description;

  const ServiceCategory({
    required this.id,
    required this.name,
    this.description,
  });

  factory ServiceCategory.fromJson(Map<String, dynamic> json) {
    return ServiceCategory(
      id: json['id'] as int? ?? 0,
      name: json['name'] as String? ?? '',
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
    };
  }

  ServiceCategory copyWith({
    int? id,
    String? name,
    String? description,
  }) {
    return ServiceCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
    );
  }

  @override
  List<Object?> get props => [id, name, description];
}

class Service extends Equatable {
  final String id;
  final String name;
  final String description;
  final int estimatedTimeMinutes;
  final double estimatedPrice;
  final ServicePriority priority;
  final int? serviceCategoryId;
  final int? assignedEngineerId;
  final String? assignedEngineerName;
  final List<String> attachmentUrls;
  final String notes;
  final int displayOrder;
  final DateTime createdAt;
  final DateTime? updatedAt;

  const Service({
    required this.id,
    required this.name,
    required this.description,
    required this.estimatedTimeMinutes,
    required this.estimatedPrice,
    this.priority = ServicePriority.medium,
    this.serviceCategoryId,
    this.assignedEngineerId,
    this.assignedEngineerName,
    this.attachmentUrls = const [],
    this.notes = '',
    this.displayOrder = 0,
    required this.createdAt,
    this.updatedAt,
  });

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      estimatedTimeMinutes: json['estimated_time_minutes'] as int? ?? 0,
      estimatedPrice: (json['estimated_price'] as num?)?.toDouble() ?? 0.0,
      priority: ServicePriority.fromString(json['priority'] as String? ?? 'medium'),
      serviceCategoryId: json['service_category_id'] as int?,
      assignedEngineerId: json['assigned_engineer_id'] as int?,
      assignedEngineerName: json['assigned_engineer_name'] as String?,
      attachmentUrls: (json['attachment_urls'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      notes: json['notes'] as String? ?? '',
      displayOrder: json['display_order'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'estimated_time_minutes': estimatedTimeMinutes,
      'estimated_price': estimatedPrice,
      'priority': priority.name,
      'service_category_id': serviceCategoryId,
      'assigned_engineer_id': assignedEngineerId,
      'assigned_engineer_name': assignedEngineerName,
      'attachment_urls': attachmentUrls,
      'notes': notes,
      'display_order': displayOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Service copyWith({
    String? id,
    String? name,
    String? description,
    int? estimatedTimeMinutes,
    double? estimatedPrice,
    ServicePriority? priority,
    int? serviceCategoryId,
    int? assignedEngineerId,
    String? assignedEngineerName,
    List<String>? attachmentUrls,
    String? notes,
    int? displayOrder,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Service(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      priority: priority ?? this.priority,
      serviceCategoryId: serviceCategoryId ?? this.serviceCategoryId,
      assignedEngineerId: assignedEngineerId ?? this.assignedEngineerId,
      assignedEngineerName: assignedEngineerName ?? this.assignedEngineerName,
      attachmentUrls: attachmentUrls ?? this.attachmentUrls,
      notes: notes ?? this.notes,
      displayOrder: displayOrder ?? this.displayOrder,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        description,
        estimatedTimeMinutes,
        estimatedPrice,
        priority,
        serviceCategoryId,
        assignedEngineerId,
        assignedEngineerName,
        attachmentUrls,
        notes,
        displayOrder,
        createdAt,
        updatedAt,
      ];
}
