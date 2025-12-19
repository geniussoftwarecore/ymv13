import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dio/dio.dart';
import '../../../core/constants/app_constants.dart';

class CustomerException implements Exception {
  final String message;
  CustomerException(this.message);

  @override
  String toString() => message;
}

class VehicleInfo {
  final String make;
  final String model;
  final String licensePlate;
  final String color;
  final int mileage;

  VehicleInfo({
    required this.make,
    required this.model,
    required this.licensePlate,
    required this.color,
    required this.mileage,
  });

  factory VehicleInfo.fromJson(Map<String, dynamic> json) {
    return VehicleInfo(
      make: json['make'] as String? ?? '',
      model: json['model'] as String? ?? '',
      licensePlate: json['license_plate'] as String? ?? '',
      color: json['color'] as String? ?? '',
      mileage: json['mileage'] as int? ?? 0,
    );
  }
}

class CurrentOrderStatus {
  final int orderId;
  final String orderNumber;
  final VehicleInfo vehicleInfo;
  final String currentStage;
  final List<String> completedStages;
  final double progressPercentage;
  final DateTime createdAt;
  final DateTime? expectedCompletion;
  final String? description;

  CurrentOrderStatus({
    required this.orderId,
    required this.orderNumber,
    required this.vehicleInfo,
    required this.currentStage,
    required this.completedStages,
    required this.progressPercentage,
    required this.createdAt,
    this.expectedCompletion,
    this.description,
  });

  factory CurrentOrderStatus.fromJson(Map<String, dynamic> json) {
    return CurrentOrderStatus(
      orderId: json['id'] as int? ?? 0,
      orderNumber: json['order_number'] as String? ?? '',
      vehicleInfo: VehicleInfo.fromJson(json['vehicle'] as Map<String, dynamic>? ?? {}),
      currentStage: json['current_stage'] as String? ?? 'initial_inspection',
      completedStages: (json['completed_stages'] as List<dynamic>?)?.cast<String>() ?? [],
      progressPercentage: (json['progress_percentage'] as num?)?.toDouble() ?? 0.0,
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      expectedCompletion: json['expected_completion'] != null ? DateTime.parse(json['expected_completion'] as String) : null,
      description: json['description'] as String?,
    );
  }
}

class InvoiceInfo {
  final int invoiceId;
  final String invoiceNumber;
  final double totalAmount;
  final double paidAmount;
  final double remainingBalance;
  final double taxAmount;
  final double discountAmount;
  final String status;
  final DateTime issueDate;
  final DateTime? dueDate;
  final List<Map<String, dynamic>> lineItems;

  InvoiceInfo({
    required this.invoiceId,
    required this.invoiceNumber,
    required this.totalAmount,
    required this.paidAmount,
    required this.remainingBalance,
    required this.taxAmount,
    required this.discountAmount,
    required this.status,
    required this.issueDate,
    this.dueDate,
    required this.lineItems,
  });

  factory InvoiceInfo.fromJson(Map<String, dynamic> json) {
    return InvoiceInfo(
      invoiceId: json['id'] as int? ?? 0,
      invoiceNumber: json['invoice_number'] as String? ?? '',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      paidAmount: (json['paid_amount'] as num?)?.toDouble() ?? 0.0,
      remainingBalance: (json['remaining_balance'] as num?)?.toDouble() ?? 0.0,
      taxAmount: (json['tax_amount'] as num?)?.toDouble() ?? 0.0,
      discountAmount: (json['discount_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'unpaid',
      issueDate: json['issue_date'] != null ? DateTime.parse(json['issue_date'] as String) : DateTime.now(),
      dueDate: json['due_date'] != null ? DateTime.parse(json['due_date'] as String) : null,
      lineItems: (json['line_items'] as List<dynamic>?)?.cast<Map<String, dynamic>>() ?? [],
    );
  }
}

class ServiceImage {
  final String id;
  final String url;
  final String type;
  final DateTime uploadedAt;

  ServiceImage({
    required this.id,
    required this.url,
    required this.type,
    required this.uploadedAt,
  });

  factory ServiceImage.fromJson(Map<String, dynamic> json) {
    return ServiceImage(
      id: json['id'] as String? ?? '',
      url: json['url'] as String? ?? '',
      type: json['type'] as String? ?? 'after',
      uploadedAt: json['uploaded_at'] != null ? DateTime.parse(json['uploaded_at'] as String) : DateTime.now(),
    );
  }
}

class ServiceHistoryItem {
  final int historyId;
  final String orderNumber;
  final VehicleInfo vehicleInfo;
  final String jobType;
  final double totalAmount;
  final String status;
  final DateTime completedDate;

  ServiceHistoryItem({
    required this.historyId,
    required this.orderNumber,
    required this.vehicleInfo,
    required this.jobType,
    required this.totalAmount,
    required this.status,
    required this.completedDate,
  });

  factory ServiceHistoryItem.fromJson(Map<String, dynamic> json) {
    return ServiceHistoryItem(
      historyId: json['id'] as int? ?? 0,
      orderNumber: json['order_number'] as String? ?? '',
      vehicleInfo: VehicleInfo.fromJson(json['vehicle'] as Map<String, dynamic>? ?? {}),
      jobType: json['job_type'] as String? ?? 'General Service',
      totalAmount: (json['total_amount'] as num?)?.toDouble() ?? 0.0,
      status: json['status'] as String? ?? 'completed',
      completedDate: json['completed_date'] != null ? DateTime.parse(json['completed_date'] as String) : DateTime.now(),
    );
  }
}

class ChatMessage {
  final String messageId;
  final String senderRole;
  final String senderName;
  final String messageText;
  final DateTime sentAt;
  final bool isRead;

  ChatMessage({
    required this.messageId,
    required this.senderRole,
    required this.senderName,
    required this.messageText,
    required this.sentAt,
    required this.isRead,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      messageId: json['id'] as String? ?? '',
      senderRole: json['sender_role'] as String? ?? 'customer',
      senderName: json['sender_name'] as String? ?? 'You',
      messageText: json['message'] as String? ?? '',
      sentAt: json['sent_at'] != null ? DateTime.parse(json['sent_at'] as String) : DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'message': messageText,
      'sender_role': senderRole,
    };
  }
}

class CustomerNotification {
  final String notificationId;
  final String type;
  final String title;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  CustomerNotification({
    required this.notificationId,
    required this.type,
    required this.title,
    required this.message,
    required this.createdAt,
    required this.isRead,
  });

  factory CustomerNotification.fromJson(Map<String, dynamic> json) {
    return CustomerNotification(
      notificationId: json['id'] as String? ?? '',
      type: json['type'] as String? ?? 'info',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      createdAt: json['created_at'] != null ? DateTime.parse(json['created_at'] as String) : DateTime.now(),
      isRead: json['is_read'] as bool? ?? false,
    );
  }
}

class CustomerService {
  final Dio _dio;
  final String? _token;

  CustomerService({Dio? dio, String? token})
      : _dio = dio ??
            Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 30),
                receiveTimeout: const Duration(seconds: 30),
              ),
            ),
        _token = token;

  Map<String, dynamic> _buildHeaders() {
    return {
      'Content-Type': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Future<CurrentOrderStatus> getCurrentOrderStatus() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/current',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return CurrentOrderStatus.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      throw CustomerException('Failed to fetch order status');
    } catch (e) {
      throw CustomerException('Error fetching order status: $e');
    }
  }

  Future<InvoiceInfo> getInvoice(int orderId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/$orderId/invoice',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        return InvoiceInfo.fromJson(response.data['data'] as Map<String, dynamic>);
      }
      throw CustomerException('Failed to fetch invoice');
    } catch (e) {
      throw CustomerException('Error fetching invoice: $e');
    }
  }

  Future<List<ServiceImage>> getServiceImages(int orderId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/$orderId/images',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ServiceImage.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw CustomerException('Error fetching service images: $e');
    }
  }

  Future<List<ChatMessage>> getChatThread(int orderId) async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/chat/thread?order_id=$orderId',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ChatMessage.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw CustomerException('Error fetching chat: $e');
    }
  }

  Future<void> sendChatMessage(int orderId, String message) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/customer/chat/message',
        options: Options(headers: _buildHeaders()),
        data: {
          'order_id': orderId,
          'message': message,
        },
      );

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw CustomerException('Failed to send message');
      }
    } catch (e) {
      throw CustomerException('Error sending message: $e');
    }
  }

  Future<List<ServiceHistoryItem>> getServiceHistory() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/history',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => ServiceHistoryItem.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw CustomerException('Error fetching service history: $e');
    }
  }

  Future<void> approveQuotation(int orderId) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/$orderId/approve',
        options: Options(headers: _buildHeaders()),
        data: {
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      if (response.statusCode != 200) {
        throw CustomerException('Failed to approve quotation');
      }
    } catch (e) {
      throw CustomerException('Error approving quotation: $e');
    }
  }

  Future<void> confirmDelivery(int orderId, {String? signature}) async {
    try {
      final response = await _dio.post(
        '${AppConstants.workOrderManagementServiceUrl}/customer/orders/$orderId/confirm-delivery',
        options: Options(headers: _buildHeaders()),
        data: {
          'signature': signature,
          'timestamp': DateTime.now().toIso8601String(),
        },
      );

      if (response.statusCode != 200) {
        throw CustomerException('Failed to confirm delivery');
      }
    } catch (e) {
      throw CustomerException('Error confirming delivery: $e');
    }
  }

  Future<List<CustomerNotification>> getNotifications() async {
    try {
      final response = await _dio.get(
        '${AppConstants.workOrderManagementServiceUrl}/customer/notifications',
        options: Options(headers: _buildHeaders()),
      );

      if (response.statusCode == 200) {
        final data = response.data['data'] as List<dynamic>? ?? [];
        return data.map((e) => CustomerNotification.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      throw CustomerException('Error fetching notifications: $e');
    }
  }
}

final customerServiceProvider = FutureProvider<CustomerService>((ref) async {
  final storage = const FlutterSecureStorage();
  final token = await storage.read(key: 'auth_access_token');
  return CustomerService(token: token);
});
