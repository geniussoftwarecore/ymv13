import 'package:equatable/equatable.dart';

class Attachment extends Equatable {
  final String id;
  final String filePath;
  final String fileName;
  final String fileType;
  final int fileSizeBytes;
  final bool isCompressed;
  final String? thumbnailPath;
  final DateTime uploadedAt;

  const Attachment({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileType,
    required this.fileSizeBytes,
    this.isCompressed = false,
    this.thumbnailPath,
    required this.uploadedAt,
  });

  factory Attachment.fromJson(Map<String, dynamic> json) {
    return Attachment(
      id: json['id'] as String? ?? '',
      filePath: json['file_path'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      fileType: json['file_type'] as String? ?? '',
      fileSizeBytes: json['file_size_bytes'] as int? ?? 0,
      isCompressed: json['is_compressed'] as bool? ?? false,
      thumbnailPath: json['thumbnail_path'] as String?,
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.parse(json['uploaded_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'file_path': filePath,
      'file_name': fileName,
      'file_type': fileType,
      'file_size_bytes': fileSizeBytes,
      'is_compressed': isCompressed,
      'thumbnail_path': thumbnailPath,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }

  Attachment copyWith({
    String? id,
    String? filePath,
    String? fileName,
    String? fileType,
    int? fileSizeBytes,
    bool? isCompressed,
    String? thumbnailPath,
    DateTime? uploadedAt,
  }) {
    return Attachment(
      id: id ?? this.id,
      filePath: filePath ?? this.filePath,
      fileName: fileName ?? this.fileName,
      fileType: fileType ?? this.fileType,
      fileSizeBytes: fileSizeBytes ?? this.fileSizeBytes,
      isCompressed: isCompressed ?? this.isCompressed,
      thumbnailPath: thumbnailPath ?? this.thumbnailPath,
      uploadedAt: uploadedAt ?? this.uploadedAt,
    );
  }

  bool get isImage => ['jpg', 'jpeg', 'png', 'gif', 'webp']
      .contains(fileType.toLowerCase());

  bool get isVideo =>
      ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(fileType.toLowerCase());

  @override
  List<Object?> get props => [
        id,
        filePath,
        fileName,
        fileType,
        fileSizeBytes,
        isCompressed,
        thumbnailPath,
        uploadedAt,
      ];
}

class InspectionProblem extends Equatable {
  final String id;
  final String title;
  final String description;
  final String notes;
  final List<Attachment> attachments;
  final DateTime createdAt;

  const InspectionProblem({
    required this.id,
    required this.title,
    required this.description,
    required this.notes,
    this.attachments = const [],
    required this.createdAt,
  });

  factory InspectionProblem.fromJson(Map<String, dynamic> json) {
    return InspectionProblem(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      notes: json['notes'] as String? ?? '',
      attachments: (json['attachments'] as List<dynamic>?)
              ?.map((e) => Attachment.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'notes': notes,
      'attachments': attachments.map((a) => a.toJson()).toList(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  InspectionProblem copyWith({
    String? id,
    String? title,
    String? description,
    String? notes,
    List<Attachment>? attachments,
    DateTime? createdAt,
  }) {
    return InspectionProblem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      attachments: attachments ?? this.attachments,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, description, notes, attachments, createdAt];
}

class ProposedService extends Equatable {
  final String id;
  final String serviceName;
  final String description;
  final int estimatedTimeMinutes;
  final double estimatedPrice;
  final int? assignedEngineerId;
  final String? assignedEngineerName;
  final String notes;
  final DateTime createdAt;

  const ProposedService({
    required this.id,
    required this.serviceName,
    required this.description,
    required this.estimatedTimeMinutes,
    required this.estimatedPrice,
    this.assignedEngineerId,
    this.assignedEngineerName,
    this.notes = '',
    required this.createdAt,
  });

  factory ProposedService.fromJson(Map<String, dynamic> json) {
    return ProposedService(
      id: json['id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      estimatedTimeMinutes: json['estimated_time_minutes'] as int? ?? 0,
      estimatedPrice: (json['estimated_price'] as num?)?.toDouble() ?? 0.0,
      assignedEngineerId: json['assigned_engineer_id'] as int?,
      assignedEngineerName: json['assigned_engineer_name'] as String?,
      notes: json['notes'] as String? ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'service_name': serviceName,
      'description': description,
      'estimated_time_minutes': estimatedTimeMinutes,
      'estimated_price': estimatedPrice,
      'assigned_engineer_id': assignedEngineerId,
      'assigned_engineer_name': assignedEngineerName,
      'notes': notes,
      'created_at': createdAt.toIso8601String(),
    };
  }

  ProposedService copyWith({
    String? id,
    String? serviceName,
    String? description,
    int? estimatedTimeMinutes,
    double? estimatedPrice,
    int? assignedEngineerId,
    String? assignedEngineerName,
    String? notes,
    DateTime? createdAt,
  }) {
    return ProposedService(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      description: description ?? this.description,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      estimatedPrice: estimatedPrice ?? this.estimatedPrice,
      assignedEngineerId: assignedEngineerId ?? this.assignedEngineerId,
      assignedEngineerName: assignedEngineerName ?? this.assignedEngineerName,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        serviceName,
        description,
        estimatedTimeMinutes,
        estimatedPrice,
        assignedEngineerId,
        assignedEngineerName,
        notes,
        createdAt,
      ];
}

class InspectionDraft extends Equatable {
  final int? id;
  final String draftId;
  final int? customerId;
  final String? customerName;
  final String? customerPhone;
  final String? customerSecondaryPhone;
  final String? customerEmail;
  final String? customerNotes;
  final String? vehiclePlate;
  final String? vehicleVin;
  final String? vehicleMake;
  final String? vehicleModel;
  final int? vehicleYear;
  final String? vehicleColor;
  final int? vehicleMileage;
  final List<InspectionProblem> problems;
  final List<ProposedService> services;
  final bool isSubmitted;
  final DateTime createdAt;
  final DateTime updatedAt;

  const InspectionDraft({
    this.id,
    required this.draftId,
    this.customerId,
    this.customerName,
    this.customerPhone,
    this.customerSecondaryPhone,
    this.customerEmail,
    this.customerNotes,
    this.vehiclePlate,
    this.vehicleVin,
    this.vehicleMake,
    this.vehicleModel,
    this.vehicleYear,
    this.vehicleColor,
    this.vehicleMileage,
    this.problems = const [],
    this.services = const [],
    this.isSubmitted = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory InspectionDraft.fromJson(Map<String, dynamic> json) {
    return InspectionDraft(
      id: json['id'] as int?,
      draftId: json['draft_id'] as String? ?? '',
      customerId: json['customer_id'] as int?,
      customerName: json['customer_name'] as String?,
      customerPhone: json['customer_phone'] as String?,
      customerSecondaryPhone: json['customer_secondary_phone'] as String?,
      customerEmail: json['customer_email'] as String?,
      customerNotes: json['customer_notes'] as String?,
      vehiclePlate: json['vehicle_plate'] as String?,
      vehicleVin: json['vehicle_vin'] as String?,
      vehicleMake: json['vehicle_make'] as String?,
      vehicleModel: json['vehicle_model'] as String?,
      vehicleYear: json['vehicle_year'] as int?,
      vehicleColor: json['vehicle_color'] as String?,
      vehicleMileage: json['vehicle_mileage'] as int?,
      problems: (json['problems'] as List<dynamic>?)
              ?.map((e) =>
                  InspectionProblem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      services: (json['services'] as List<dynamic>?)
              ?.map(
                  (e) => ProposedService.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      isSubmitted: json['is_submitted'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'draft_id': draftId,
      'customer_id': customerId,
      'customer_name': customerName,
      'customer_phone': customerPhone,
      'customer_secondary_phone': customerSecondaryPhone,
      'customer_email': customerEmail,
      'customer_notes': customerNotes,
      'vehicle_plate': vehiclePlate,
      'vehicle_vin': vehicleVin,
      'vehicle_make': vehicleMake,
      'vehicle_model': vehicleModel,
      'vehicle_year': vehicleYear,
      'vehicle_color': vehicleColor,
      'vehicle_mileage': vehicleMileage,
      'problems': problems.map((p) => p.toJson()).toList(),
      'services': services.map((s) => s.toJson()).toList(),
      'is_submitted': isSubmitted,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  InspectionDraft copyWith({
    int? id,
    String? draftId,
    int? customerId,
    String? customerName,
    String? customerPhone,
    String? customerSecondaryPhone,
    String? customerEmail,
    String? customerNotes,
    String? vehiclePlate,
    String? vehicleVin,
    String? vehicleMake,
    String? vehicleModel,
    int? vehicleYear,
    String? vehicleColor,
    int? vehicleMileage,
    List<InspectionProblem>? problems,
    List<ProposedService>? services,
    bool? isSubmitted,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return InspectionDraft(
      id: id ?? this.id,
      draftId: draftId ?? this.draftId,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      customerSecondaryPhone:
          customerSecondaryPhone ?? this.customerSecondaryPhone,
      customerEmail: customerEmail ?? this.customerEmail,
      customerNotes: customerNotes ?? this.customerNotes,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      vehicleVin: vehicleVin ?? this.vehicleVin,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleYear: vehicleYear ?? this.vehicleYear,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehicleMileage: vehicleMileage ?? this.vehicleMileage,
      problems: problems ?? this.problems,
      services: services ?? this.services,
      isSubmitted: isSubmitted ?? this.isSubmitted,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isCustomerInfoComplete =>
      customerId != null &&
      (customerName?.isNotEmpty ?? false) &&
      (customerPhone?.isNotEmpty ?? false);

  bool get isVehicleInfoComplete =>
      (vehiclePlate?.isNotEmpty ?? false) &&
      (vehicleMake?.isNotEmpty ?? false) &&
      (vehicleModel?.isNotEmpty ?? false) &&
      vehicleYear != null;

  bool get hasProblems => problems.isNotEmpty;

  bool get hasServices => services.isNotEmpty;

  bool get allServicesHaveEngineers =>
      services.isNotEmpty && services.every((s) => s.assignedEngineerId != null);

  bool get isReadyForSubmission =>
      isCustomerInfoComplete &&
      isVehicleInfoComplete &&
      hasProblems &&
      hasServices &&
      allServicesHaveEngineers;

  @override
  List<Object?> get props => [
        id,
        draftId,
        customerId,
        customerName,
        customerPhone,
        customerSecondaryPhone,
        customerEmail,
        customerNotes,
        vehiclePlate,
        vehicleVin,
        vehicleMake,
        vehicleModel,
        vehicleYear,
        vehicleColor,
        vehicleMileage,
        problems,
        services,
        isSubmitted,
        createdAt,
        updatedAt,
      ];
}
