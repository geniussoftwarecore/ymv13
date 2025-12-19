import 'package:equatable/equatable.dart';

enum TaskStatus {
  pending,
  started,
  completed,
  needsRework,
  submitted;

  String get displayName {
    return switch (this) {
      TaskStatus.pending => 'معلق',
      TaskStatus.started => 'قيد التنفيذ',
      TaskStatus.completed => 'مكتمل',
      TaskStatus.needsRework => 'يحتاج إعادة عمل',
      TaskStatus.submitted => 'مرسل للتدقيق',
    };
  }

  static TaskStatus fromString(String value) {
    return switch (value.toLowerCase()) {
      'pending' => TaskStatus.pending,
      'started' => TaskStatus.started,
      'completed' => TaskStatus.completed,
      'needsrework' => TaskStatus.needsRework,
      'submitted' => TaskStatus.submitted,
      _ => TaskStatus.pending,
    };
  }
}

class TaskImage extends Equatable {
  final String id;
  final String filePath;
  final String fileName;
  final String fileType;
  final bool isBeforeImage;
  final DateTime uploadedAt;

  const TaskImage({
    required this.id,
    required this.filePath,
    required this.fileName,
    required this.fileType,
    required this.isBeforeImage,
    required this.uploadedAt,
  });

  factory TaskImage.fromJson(Map<String, dynamic> json) {
    return TaskImage(
      id: json['id'] as String? ?? '',
      filePath: json['file_path'] as String? ?? '',
      fileName: json['file_name'] as String? ?? '',
      fileType: json['file_type'] as String? ?? '',
      isBeforeImage: json['is_before_image'] as bool? ?? false,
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
      'is_before_image': isBeforeImage,
      'uploaded_at': uploadedAt.toIso8601String(),
    };
  }

  bool get isImage =>
      ['jpg', 'jpeg', 'png', 'gif', 'webp'].contains(fileType.toLowerCase());

  bool get isVideo =>
      ['mp4', 'mov', 'avi', 'mkv', 'webm'].contains(fileType.toLowerCase());

  @override
  List<Object?> get props =>
      [id, filePath, fileName, fileType, isBeforeImage, uploadedAt];
}

class EngineerTask extends Equatable {
  final String id;
  final String serviceName;
  final String serviceDescription;
  final String servicePriority;
  final int estimatedTimeMinutes;
  final String vehicleMake;
  final String vehicleModel;
  final String vehicleColor;
  final String vehiclePlate;
  final String problemTitle;
  final String problemDescription;
  final List<TaskImage> problemImages;
  final String assignedEngineerName;
  final int assignedEngineerId;
  final TaskStatus status;
  final String executionNotes;
  final List<TaskImage> workImages;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final String? reworkReason;
  final DateTime createdAt;

  const EngineerTask({
    required this.id,
    required this.serviceName,
    required this.serviceDescription,
    required this.servicePriority,
    required this.estimatedTimeMinutes,
    required this.vehicleMake,
    required this.vehicleModel,
    required this.vehicleColor,
    required this.vehiclePlate,
    required this.problemTitle,
    required this.problemDescription,
    this.problemImages = const [],
    required this.assignedEngineerName,
    required this.assignedEngineerId,
    this.status = TaskStatus.pending,
    this.executionNotes = '',
    this.workImages = const [],
    this.startedAt,
    this.completedAt,
    this.reworkReason,
    required this.createdAt,
  });

  factory EngineerTask.fromJson(Map<String, dynamic> json) {
    return EngineerTask(
      id: json['id'] as String? ?? '',
      serviceName: json['service_name'] as String? ?? '',
      serviceDescription: json['service_description'] as String? ?? '',
      servicePriority: json['service_priority'] as String? ?? 'medium',
      estimatedTimeMinutes: json['estimated_time_minutes'] as int? ?? 0,
      vehicleMake: json['vehicle_make'] as String? ?? '',
      vehicleModel: json['vehicle_model'] as String? ?? '',
      vehicleColor: json['vehicle_color'] as String? ?? '',
      vehiclePlate: json['vehicle_plate'] as String? ?? '',
      problemTitle: json['problem_title'] as String? ?? '',
      problemDescription: json['problem_description'] as String? ?? '',
      problemImages: (json['problem_images'] as List<dynamic>?)
              ?.map((e) => TaskImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      assignedEngineerName: json['assigned_engineer_name'] as String? ?? '',
      assignedEngineerId: json['assigned_engineer_id'] as int? ?? 0,
      status: TaskStatus.fromString(json['status'] as String? ?? 'pending'),
      executionNotes: json['execution_notes'] as String? ?? '',
      workImages: (json['work_images'] as List<dynamic>?)
              ?.map((e) => TaskImage.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      startedAt: json['started_at'] != null
          ? DateTime.parse(json['started_at'] as String)
          : null,
      completedAt: json['completed_at'] != null
          ? DateTime.parse(json['completed_at'] as String)
          : null,
      reworkReason: json['rework_reason'] as String?,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'service_name': serviceName,
        'service_description': serviceDescription,
        'service_priority': servicePriority,
        'estimated_time_minutes': estimatedTimeMinutes,
        'vehicle_make': vehicleMake,
        'vehicle_model': vehicleModel,
        'vehicle_color': vehicleColor,
        'vehicle_plate': vehiclePlate,
        'problem_title': problemTitle,
        'problem_description': problemDescription,
        'problem_images': problemImages.map((e) => e.toJson()).toList(),
        'assigned_engineer_name': assignedEngineerName,
        'assigned_engineer_id': assignedEngineerId,
        'status': status.name,
        'execution_notes': executionNotes,
        'work_images': workImages.map((e) => e.toJson()).toList(),
        'started_at': startedAt?.toIso8601String(),
        'completed_at': completedAt?.toIso8601String(),
        'rework_reason': reworkReason,
        'created_at': createdAt.toIso8601String(),
      };

  EngineerTask copyWith({
    String? id,
    String? serviceName,
    String? serviceDescription,
    String? servicePriority,
    int? estimatedTimeMinutes,
    String? vehicleMake,
    String? vehicleModel,
    String? vehicleColor,
    String? vehiclePlate,
    String? problemTitle,
    String? problemDescription,
    List<TaskImage>? problemImages,
    String? assignedEngineerName,
    int? assignedEngineerId,
    TaskStatus? status,
    String? executionNotes,
    List<TaskImage>? workImages,
    DateTime? startedAt,
    DateTime? completedAt,
    String? reworkReason,
    DateTime? createdAt,
  }) {
    return EngineerTask(
      id: id ?? this.id,
      serviceName: serviceName ?? this.serviceName,
      serviceDescription: serviceDescription ?? this.serviceDescription,
      servicePriority: servicePriority ?? this.servicePriority,
      estimatedTimeMinutes: estimatedTimeMinutes ?? this.estimatedTimeMinutes,
      vehicleMake: vehicleMake ?? this.vehicleMake,
      vehicleModel: vehicleModel ?? this.vehicleModel,
      vehicleColor: vehicleColor ?? this.vehicleColor,
      vehiclePlate: vehiclePlate ?? this.vehiclePlate,
      problemTitle: problemTitle ?? this.problemTitle,
      problemDescription: problemDescription ?? this.problemDescription,
      problemImages: problemImages ?? this.problemImages,
      assignedEngineerName:
          assignedEngineerName ?? this.assignedEngineerName,
      assignedEngineerId: assignedEngineerId ?? this.assignedEngineerId,
      status: status ?? this.status,
      executionNotes: executionNotes ?? this.executionNotes,
      workImages: workImages ?? this.workImages,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      reworkReason: reworkReason ?? this.reworkReason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Duration get elapsedTime {
    if (startedAt == null) return Duration.zero;
    final endTime = completedAt ?? DateTime.now();
    return endTime.difference(startedAt!);
  }

  int get elapsedMinutes => elapsedTime.inMinutes;

  @override
  List<Object?> get props => [
        id,
        serviceName,
        serviceDescription,
        servicePriority,
        estimatedTimeMinutes,
        vehicleMake,
        vehicleModel,
        vehicleColor,
        vehiclePlate,
        problemTitle,
        problemDescription,
        problemImages,
        assignedEngineerName,
        assignedEngineerId,
        status,
        executionNotes,
        workImages,
        startedAt,
        completedAt,
        reworkReason,
        createdAt,
      ];
}
